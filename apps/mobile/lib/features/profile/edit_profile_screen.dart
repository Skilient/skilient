import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/media/media_uploader.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/onboarding/onboarding_options.dart';
import 'package:skilient/features/onboarding/profile_step.dart' show ImageChoice, UsernameField;
import 'package:skilient/features/post/retry.dart';
import 'package:skilient/features/profile/profile_options.dart';
import 'package:skilient/features/profile/profile_state.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/people_cards.dart';

typedef _Mine = ({GetMyProfileResponse profile, List<String> departments});

/// Your profile as it is saved, with your university's own departments when it has a list.
final myProfileProvider = FutureProvider.autoDispose<_Mine>((ref) async {
  final people = ref.watch(apiClientProvider).people;
  Future<List<String>> own() async {
    try {
      final options = await people.departmentOptions(DepartmentOptionsRequest());
      return options.ownList ? [for (final d in options.departments) d.name] : const [];
    } on Object {
      return const [];
    }
  }

  final options = own();
  return (profile: await people.getMyProfile(GetMyProfileRequest()), departments: await options);
});

/// Edit profile (apps/web/app/(app)/settings/profile): the photos save on their own, everything else together.
class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myProfileProvider);
    if (mine.value case final mine?) return _Form(mine: mine);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: mine.hasError
          ? SkError(error: mine.error!, onRetry: () => ref.invalidate(myProfileProvider))
          : Semantics(
              label: 'Loading',
              liveRegion: true,
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkSkeleton(width: 80, height: 80, radius: 40),
                    SizedBox(height: 24),
                    SkSkeleton(height: 110, radius: SkRadii.md),
                    SizedBox(height: 24),
                    SkSkeleton(height: 52, radius: SkRadii.md),
                    SizedBox(height: 24),
                    SkSkeleton(height: 52, radius: SkRadii.md),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.mine});

  final _Mine mine;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> with Submits {
  /// What the form was filled with: later reads don't write over what is being typed.
  late final GetMyProfileResponse _saved = widget.mine.profile;
  late final _name = TextEditingController(text: _saved.fullName);
  late final _username = TextEditingController(text: _saved.username);
  late final _bio = TextEditingController(text: _saved.bio);
  late final _programme = TextEditingController(text: _saved.programme);
  late final _campus = TextEditingController(text: _saved.campus);
  late String _department = _saved.department, _visibility = _saved.visibility;
  late int _year = _saved.graduationYear;
  late final Set<String> _lookingFor = {..._saved.lookingFor};
  late bool _recruiters = _saved.recruiterVisible;
  late String _avatar = _saved.avatarPath, _cover = _saved.coverPath;
  final _retry = RetryKey();
  Map<String, String> _errors = const {};
  bool _dirty = false;

  @override
  void dispose() {
    for (final field in [_name, _username, _bio, _programme, _campus]) {
      field.dispose();
    }
    super.dispose();
  }

  void _changed([VoidCallback? change]) => setState(() {
    change?.call();
    _dirty = true;
  });

  Map<String, String> _check() {
    final name = _name.text.trim();
    return {
      if (name.length < fullNameMin) 'name': 'Enter your name (2 to 60 characters).',
      'username': ?usernameError(_username.text.trim()),
      if (_department.trim().length < 2) 'department': 'Choose your department.',
      if (_year == 0) 'batch': 'Choose your batch.',
    };
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _errors = _check());
    if (_errors.isNotEmpty) return;
    final request = UpdateProfileRequest(
      fullName: _name.text.trim(),
      username: _username.text.trim(),
      bio: _bio.text.trim(),
      department: _department,
      programme: _programme.text.trim(),
      graduationYear: _year,
      campus: _campus.text.trim(),
      visibility: _visibility,
      recruiterVisible: _recruiters,
      // In the options' order, whatever order they were ticked in.
      lookingFor: lookingForOptions.keys.where(_lookingFor.contains),
      lookingForSet: true,
    );
    final people = ref.read(apiClientProvider).people;
    if (await submit(() => people.updateProfile(request, headers: _retry.of(request.writeToJson()).headers))) {
      _retry.done();
      _shownElsewhere();
      if (!mounted) return;
      setState(() => _dirty = false);
      showSkToast(context, 'Saved.');
      return;
    }
    if (!mounted || problem == null) return;
    final error = switch (ApiFailure.from(problem!).reason) {
      'username_taken' => {'username': 'That username is taken. Try another.'},
      'department_not_listed' => {'department': "Choose one of your university's departments."},
      _ => null,
    };
    if (error != null) {
      setState(() {
        _errors = error;
        problem = null;
      });
    }
  }

  /// Every card and profile page that shows this person reads them again.
  void _shownElsewhere() {
    final me = ref.read(viewerIdProvider);
    if (me != null) ref.read(peopleCardsProvider).forget(me);
    ref.invalidate(profileProvider);
  }

  Future<void> _leave() async {
    final router = GoRouter.of(context);
    final leave = await confirmSk(context, title: 'Leave without saving?', message: 'Your changes to your profile will be lost.', confirmLabel: 'Leave', destructive: true);
    if (!leave || !mounted) return;
    setState(() => _dirty = false);
    WidgetsBinding.instance.addPostFrameCallback((_) => router.canPop() ? router.pop() : router.go('/me'));
  }

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    final p = _saved;
    const gap = SizedBox(height: 20);
    Widget heading(String title, [String? note]) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: text.h3)),
          if (note != null) Text(note, style: text.bodySm),
        ],
      ),
    );
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _leave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Edit profile')),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Your photo shows next to your name everywhere. Images are re-processed and location data is removed.', style: text.bodySm),
                    const SizedBox(height: 14),
                    ImageChoice(kind: UploadKind.avatar, name: p.fullName, path: _avatar, onChanged: (path) => _image(() => _avatar = path)),
                    gap,
                    ImageChoice(kind: UploadKind.cover, name: p.fullName, path: _cover, onChanged: (path) => _image(() => _cover = path)),
                    heading('Basics'),
                    SkField(
                      label: 'Full name',
                      controller: _name,
                      error: _errors['name'],
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [LengthLimitingTextInputFormatter(fullNameMax)],
                      onChanged: (_) => _changed(),
                    ),
                    gap,
                    UsernameField(
                      controller: _username,
                      saved: p.username,
                      error: _errors['username'],
                      onChanged: (_) => _changed(() => _errors = {..._errors}..remove('username')),
                    ),
                    gap,
                    SkField(
                      label: 'Intro',
                      controller: _bio,
                      help: 'Up to 280 characters.',
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: [LengthLimitingTextInputFormatter(bioMax)],
                      onChanged: (_) => _changed(),
                    ),
                    heading('Studies', p.universityName.isEmpty ? null : 'At ${p.universityName}. Your university comes from your university email.'),
                    PickField<String>(
                      label: 'Department',
                      placeholder: 'Choose your department',
                      searchHint: 'Search departments',
                      noMatch: 'No matching departments.',
                      options: widget.mine.departments.isEmpty ? departments : widget.mine.departments,
                      optionLabel: (d) => d,
                      value: _department.isEmpty ? null : _department,
                      error: _errors['department'],
                      onChanged: (d) => _changed(() => _department = d),
                    ),
                    gap,
                    SkField(
                      label: 'Programme',
                      controller: _programme,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [LengthLimitingTextInputFormatter(programmeMax)],
                      onChanged: (_) => _changed(),
                    ),
                    gap,
                    PickField<int>(
                      label: 'Batch (graduation year)',
                      placeholder: 'Choose your batch',
                      options: graduationYears(DateTime.now()),
                      optionLabel: (y) => 'Batch of $y',
                      value: _year == 0 ? null : _year,
                      error: _errors['batch'],
                      onChanged: (y) => _changed(() => _year = y),
                    ),
                    gap,
                    SkField(
                      label: 'Campus (optional)',
                      controller: _campus,
                      textCapitalization: TextCapitalization.words,
                      inputFormatters: [LengthLimitingTextInputFormatter(campusMax)],
                      onChanged: (_) => _changed(),
                    ),
                    heading('Who can see my full profile'),
                    RadioGroup<String>(
                      groupValue: _visibility,
                      onChanged: (value) => _changed(() => _visibility = value!),
                      child: Column(
                        children: [
                          for (final MapEntry(key: value, value: option) in visibilityOptions.entries)
                            RadioListTile<String>(
                              value: value,
                              title: Text(option.label, style: text.body.copyWith(fontWeight: FontWeight.w600)),
                              subtitle: Text(option.description, style: text.bodySm),
                              contentPadding: EdgeInsets.zero,
                              activeColor: context.sk.accentFill,
                            ),
                        ],
                      ),
                    ),
                    Text('Everyone signed in still sees your name, department and batch.', style: text.bodySm),
                    heading("I'm looking for"),
                    for (final MapEntry(key: value, value: label) in lookingForOptions.entries)
                      TickRow(label: label, value: _lookingFor.contains(value), onChanged: (on) => _changed(() => on ? _lookingFor.add(value) : _lookingFor.remove(value))),
                    // Hidden while the recruiter portal is closed; the saved choice goes along unchanged.
                    if (ref.watch(appConfigProvider)?.recruiterPortal ?? false) ...[
                      const SizedBox(height: 12),
                      SkCard(
                        padding: EdgeInsets.zero,
                        child: SkSwitchRow(
                          title: 'Let recruiters find me',
                          subtitle: 'Verified recruiters can see your verified skills and contact you with a reason. You can turn this off any time.',
                          value: _recruiters,
                          onChanged: (on) => _changed(() => _recruiters = on),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.sk.bgElevated,
                border: Border(top: BorderSide(color: context.sk.borderDefault)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            problem != null
                                ? ApiFailure.from(problem!).message
                                : _errors.isNotEmpty
                                ? 'Check the highlighted fields.'
                                : _dirty
                                ? 'Unsaved changes'
                                : '',
                            style: text.bodySm.copyWith(color: problem != null || _errors.isNotEmpty ? context.sk.textError : null),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SkButton(label: 'Save changes', loading: busy, onPressed: _dirty ? _save : null),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The photo is saved already; only the pages that show it need to know.
  void _image(VoidCallback change) {
    setState(change);
    _shownElsewhere();
  }
}
