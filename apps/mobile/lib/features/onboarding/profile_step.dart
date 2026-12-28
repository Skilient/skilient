import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/media/media_uploader.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/features/onboarding/onboarding_options.dart';
import 'package:skilient/features/onboarding/onboarding_state.dart';
import 'package:skilient/features/onboarding/pickers.dart';
import 'package:skilient/features/onboarding/widgets/wizard_frame.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show SaveProfileStepRequest, SetProfileImageRequest, UsernameAvailableRequest;
import 'package:skilient/providers.dart';

/// Step 2: a photo and a cover (each saved on its own), the username and a one-line intro.
class ProfileStep extends ConsumerStatefulWidget {
  const ProfileStep({super.key, required this.data});

  final OnboardingData data;

  @override
  ConsumerState<ProfileStep> createState() => _ProfileStepState();
}

class _ProfileStepState extends ConsumerState<ProfileStep> with Submits, SavesStep {
  late final _username = TextEditingController(text: widget.data.form.username);
  late final _bio = TextEditingController(text: widget.data.form.bio);

  /// What the server said about the username when saving.
  String? _taken;

  @override
  void dispose() {
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final username = widget.data.form.username;
    setState(() => _taken = usernameError(username));
    if (_taken != null) return;
    final people = ref.read(apiClientProvider).people;
    final action = UserAction();
    final onboarding = ref.read(onboardingProvider.notifier);
    await saveStep(
      2,
      () async {
        await people.saveProfileStep(
          SaveProfileStepRequest(username: username, bio: widget.data.form.bio.trim()),
          headers: action.headers,
        );
        onboarding.edit((f) => f, savedUsername: username);
      },
      explain: (failure) {
        if (failure.reason != 'username_taken') return false;
        setState(() => _taken = 'That username is taken. Try another.');
        return true;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.read(onboardingProvider.notifier);
    return WizardFrame(
      step: 2,
      title: 'Get recognised by classmates',
      why: 'Your handle and photo are how classmates and teammates find you.',
      problem: problem,
      busy: busy,
      actions: [SkButton(label: 'Continue', expand: true, loading: busy, onPressed: _save)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ImageChoice(
            kind: UploadKind.avatar,
            name: widget.data.fullName,
            path: widget.data.form.avatarPath,
            onChanged: (path) => onboarding.edit((f) => f.copyWith(avatarPath: path)),
          ),
          const SizedBox(height: 20),
          ImageChoice(
            kind: UploadKind.cover,
            name: widget.data.fullName,
            path: widget.data.form.coverPath,
            onChanged: (path) => onboarding.edit((f) => f.copyWith(coverPath: path)),
          ),
          const SizedBox(height: 24),
          UsernameField(
            controller: _username,
            saved: widget.data.savedUsername,
            error: _taken,
            onChanged: (name) {
              onboarding.edit((f) => f.copyWith(username: name));
              if (_taken != null) setState(() => _taken = null);
            },
          ),
          const SizedBox(height: 20),
          SkField(
            label: 'One-line intro (optional)',
            controller: _bio,
            hint: 'Final-year CS student building a campus ride-share app',
            help: 'What you build, study or want to work on.',
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(bioMax)],
            onChanged: (bio) => onboarding.edit((f) => f.copyWith(bio: bio)),
          ),
        ],
      ),
    );
  }
}

/// A username, checked while it is typed. Saving checks again.
class UsernameField extends ConsumerStatefulWidget {
  const UsernameField({super.key, required this.controller, required this.saved, required this.onChanged, this.error});

  final TextEditingController controller;

  /// The one this account holds already.
  final String saved;
  final ValueChanged<String> onChanged;
  final String? error;

  @override
  ConsumerState<UsernameField> createState() => _UsernameFieldState();
}

enum _Check { idle, checking, available }

class _UsernameFieldState extends ConsumerState<UsernameField> {
  Timer? _pause;
  _Check _check = _Check.idle;
  String? _problem;
  List<String> _suggestions = const [];

  @override
  void dispose() {
    _pause?.cancel();
    super.dispose();
  }

  void _typed(String name) {
    _pause?.cancel();
    setState(() {
      _check = _Check.idle;
      _problem = null;
      _suggestions = const [];
    });
    widget.onChanged(name);
    if (name.isEmpty || name == widget.saved || usernameError(name) != null) return;
    _pause = Timer(const Duration(milliseconds: 400), () => _ask(name));
  }

  Future<void> _ask(String name) async {
    final people = ref.read(apiClientProvider).people;
    Future<bool> free(String candidate) async => (await people.usernameAvailable(UsernameAvailableRequest(username: candidate))).available;
    // Someone who went on typing has moved past this answer.
    bool stale() => !mounted || widget.controller.text != name;
    setState(() => _check = _Check.checking);
    try {
      if (await free(name)) {
        if (!stale()) setState(() => _check = _Check.available);
        return;
      }
      if (stale()) return;
      setState(() {
        _check = _Check.idle;
        _problem = 'That username is taken. Try another.';
      });
      final open = <String>[];
      for (final candidate in usernameVariants(name, DateTime.now())) {
        if (open.length == 2 || stale()) break;
        if (await free(candidate)) open.add(candidate);
      }
      if (!stale()) setState(() => _suggestions = open);
    } catch (error) {
      if (stale()) return;
      setState(() {
        _check = _Check.idle;
        // Not being able to check is no reason to stop: saving decides.
        _problem ??= ApiFailure.from(error).reason == 'username_rate_limited' ? 'Too many checks. Wait a minute.' : "Couldn't check right now.";
      });
    }
  }

  void _use(String name) {
    widget.controller.text = name;
    _pause?.cancel();
    setState(() {
      _check = _Check.available;
      _problem = null;
      _suggestions = const [];
    });
    widget.onChanged(name);
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.controller.text;
    final text = context.skText;
    final error = widget.error ?? (name.isEmpty ? null : usernameError(name)) ?? _problem;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkField(
          label: 'Username',
          controller: widget.controller,
          error: error,
          help: switch (_check) {
            _Check.checking => 'Checking...',
            _Check.available => null,
            _Check.idle => '$usernameHint This is your profile link.',
          },
          prefix: Padding(
            padding: const EdgeInsets.only(left: 16, right: 4),
            child: Text('@', style: text.body.copyWith(color: context.sk.textSecondary)),
          ),
          keyboardType: TextInputType.visiblePassword,
          textInputAction: TextInputAction.next,
          inputFormatters: [_LowerCase(), LengthLimitingTextInputFormatter(usernameMax)],
          onChanged: _typed,
        ),
        if (error == null && _check == _Check.available)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Icon(Ph.checkCircle, size: 18, color: context.sk.success),
                  const SizedBox(width: 6),
                  Text('Available', style: text.bodySm.copyWith(color: context.sk.textPrimary)),
                ],
              ),
            ),
          ),
        if (_suggestions.isNotEmpty)
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Available:', style: text.bodySm),
              for (final s in _suggestions) SkChoice(label: '@$s', selected: false, onChanged: (_) => _use(s)),
            ],
          ),
      ],
    );
  }
}

class _LowerCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) => newValue.copyWith(text: newValue.text.toLowerCase());
}

/// The photo or the cover: chosen from the gallery, sent through the gateway and saved at once.
class ImageChoice extends ConsumerStatefulWidget {
  const ImageChoice({super.key, required this.kind, required this.name, required this.path, required this.onChanged});

  final UploadKind kind;
  final String name;

  /// The stored path; empty when there is none.
  final String path;
  final ValueChanged<String> onChanged;

  @override
  ConsumerState<ImageChoice> createState() => _ImageChoiceState();
}

class _ImageChoiceState extends ConsumerState<ImageChoice> with Submits {
  /// The picture just chosen: shown from here, without fetching it back, and kept so a failed upload can be retried.
  Uint8List? _chosen;
  double _progress = 0;

  bool get _cover => widget.kind == UploadKind.cover;
  String get _what => _cover ? 'cover image' : 'photo';

  Future<void> _pick() async {
    final Uint8List? bytes;
    try {
      bytes = await ref.read(pickImageProvider)(widget.kind);
    } on PlatformException {
      if (mounted) setState(() => problem = const ApiFailure(kind: FailureKind.refused, message: "Couldn't open that picture. Try another one."));
      return;
    }
    if (bytes == null || !mounted) return;
    setState(() => _chosen = bytes);
    await _send();
  }

  Future<void> _send() async {
    final bytes = _chosen;
    if (bytes == null) return;
    final people = ref.read(apiClientProvider).people;
    final uploader = ref.read(mediaUploaderProvider);
    setState(() => _progress = 0);
    await submit(() async {
      final image = await uploader.upload(
        bytes,
        kind: widget.kind,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      await people.setProfileImage(
        SetProfileImageRequest(kind: widget.kind.name, path: image.path),
        headers: UserAction().headers,
      );
      widget.onChanged(image.path);
    });
  }

  Future<void> _remove() async {
    final people = ref.read(apiClientProvider).people;
    final done = await submit(() async {
      await people.setProfileImage(SetProfileImageRequest(kind: widget.kind.name), headers: UserAction().headers);
      widget.onChanged('');
    });
    if (done) setState(() => _chosen = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final url = ref.watch(appConfigProvider)?.imageUrl(_cover ? 'covers' : 'avatars', widget.path);
    final chosen = _chosen == null ? null : MemoryImage(_chosen!);
    final has = widget.path.isNotEmpty;
    final buttons = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        SkButton(label: has ? 'Change $_what' : 'Add a $_what', icon: Ph.camera, variant: SkButtonVariant.secondary, loading: busy, onPressed: _pick),
        if (has && !busy) SkButton(label: 'Remove $_what', variant: SkButtonVariant.ghost, onPressed: _remove),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_cover ? 'Cover (optional)' : 'Photo (optional)', style: context.skText.label),
        const SizedBox(height: 8),
        if (_cover) ...[
          AspectRatio(
            aspectRatio: 3,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: t.bgMuted,
                borderRadius: BorderRadius.circular(SkRadii.md),
                border: Border.all(color: t.borderDefault),
              ),
              child: chosen == null && url == null
                  ? Icon(Ph.image, size: 28, color: t.textSubtle)
                  : Image(
                      image: chosen ?? NetworkImage(url!),
                      fit: BoxFit.cover,
                      semanticLabel: 'Your cover image',
                      errorBuilder: (_, _, _) => Icon(Ph.image, size: 28, color: t.textSubtle),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          buttons,
        ] else
          Row(
            children: [
              SkAvatar(name: widget.name, imageUrl: url, image: chosen, size: 80),
              const SizedBox(width: 16),
              Expanded(child: buttons),
            ],
          ),
        if (busy && _progress > 0) ...[
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: _progress,
            minHeight: 4,
            color: t.accentFill,
            backgroundColor: t.borderDefault,
            borderRadius: BorderRadius.circular(2),
            semanticsLabel: 'Uploading your $_what',
          ),
        ],
        if (problem != null) ...[const SizedBox(height: 10), AuthAlert.failure(ApiFailure.from(problem!), actionLabel: _chosen == null ? null : 'Try again', onAction: _send)],
      ],
    );
  }
}
