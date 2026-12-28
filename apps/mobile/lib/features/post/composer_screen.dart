import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/feed/feed_state.dart';
import 'package:skilient/features/post/composer.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/providers.dart';

/// Writing a post or a poll (apps/web/components/posts/composer.tsx). Everything else that can be posted has more to
/// it than fits here, and opens the website.
class ComposerScreen extends ConsumerStatefulWidget {
  const ComposerScreen({super.key});

  @override
  ConsumerState<ComposerScreen> createState() => _ComposerScreenState();
}

class _ComposerScreenState extends ConsumerState<ComposerScreen> {
  final _body = TextEditingController();
  final _options = [for (var i = 0; i < pollOptionsMax; i++) TextEditingController()];
  late final ComposerController _composer;
  late final AppLifecycleListener _lifecycle;
  bool _filled = false;

  @override
  void initState() {
    super.initState();
    _composer = ref.read(composerProvider.notifier);
    _lifecycle = AppLifecycleListener(onHide: () => unawaited(_composer.save()));
  }

  @override
  void dispose() {
    unawaited(_composer.save());
    _lifecycle.dispose();
    _body.dispose();
    for (final option in _options) {
      option.dispose();
    }
    super.dispose();
  }

  void _fill(ComposerState draft) {
    if (_filled) return;
    _filled = true;
    _body.text = draft.body;
    _fillOptions(draft.options);
  }

  void _fillOptions(List<String> options) {
    for (final (i, option) in options.indexed) {
      if (_options[i].text != option) _options[i].text = option;
    }
  }

  Future<void> _post() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final scope = ref.read(composerProvider).requireValue.global ? FeedScope.global : FeedScope.university;
    final posts = ref.read(postsProvider.notifier);
    final feed = ref.read(feedProvider((scope: scope, filter: FeedFilter.all)).notifier);
    final id = await _composer.post();
    if (id == null || !mounted) return;
    // In the feed at once, where its author looks for it.
    unawaited(() async {
      try {
        if ((await posts.load([id])).isNotEmpty) feed.prepend(id);
      } on Object {
        // The next refresh has it.
      }
    }());
    showSkToast(context, 'Posted.');
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/feed');
    }
  }

  void _website(String path) => unawaited(ref.read(webOpenerProvider).open(path));

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(composerProvider);
    final draft = state.value;
    if (draft != null) _fill(draft);
    final canPost = draft != null && draft.hint == null && !draft.sendingImages;
    return Scaffold(
      appBar: AppBar(
        leading: SkIconButton(icon: Ph.x, label: 'Close', onPressed: () => context.canPop() ? context.pop() : context.go('/feed')),
        title: const Text('New post'),
        actions: [
          SkButton(label: 'Post', loading: draft?.posting ?? false, onPressed: canPost ? _post : null),
          const SizedBox(width: 12),
        ],
      ),
      body: draft == null ? const SizedBox.shrink() : SafeArea(child: _form(context, draft)),
    );
  }

  Widget _form(BuildContext context, ComposerState draft) {
    final text = context.skText;
    final graduate = ref.watch(isGraduateProvider);
    const gap = SizedBox(height: 16);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        Wrap(
          spacing: 8,
          children: [
            SkChoice(label: 'Post', icon: Ph.textT, selected: !draft.poll, onChanged: (_) => _composer.edit((d) => d.copyWith(poll: false))),
            SkChoice(label: 'Poll', icon: Ph.chartBarHorizontal, selected: draft.poll, onChanged: (_) => _composer.edit((d) => d.copyWith(poll: true))),
          ],
        ),
        const SizedBox(height: 8),
        if (draft.failure != null) ...[_Failure(draft.failure!), gap],
        SkField(
          label: draft.poll ? 'Question' : "What's on your mind?",
          controller: _body,
          hint: draft.poll ? 'Ask a question' : "What's cooking today? Share an update, or add a photo",
          autofocus: true,
          enabled: !draft.posting,
          minLines: draft.poll ? 2 : 5,
          maxLines: 14,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [LengthLimitingTextInputFormatter(postMax)],
          onChanged: (body) => _composer.edit((d) => d.copyWith(body: body)),
        ),
        const SizedBox(height: 4),
        Text(
          '${_grouped(draft.body.length)}/2,000',
          textAlign: TextAlign.end,
          semanticsLabel: '${draft.body.length} of 2,000 characters',
          style: text.mono.copyWith(color: postMax - draft.body.length <= 100 ? context.sk.textError : null),
        ),
        if (draft.poll) ..._pollFields(context, draft) else ..._photos(context, draft),
        gap,
        Semantics(header: true, child: Text('Who sees it', style: text.label)),
        Wrap(
          spacing: 8,
          children: [
            for (final global in const [false, true])
              SkChoice(
                label: global ? 'Global' : 'University',
                icon: global ? Ph.globe : Ph.usersThree,
                selected: draft.global == global,
                onChanged: graduate || draft.posting ? null : (_) => _composer.edit((d) => d.copyWith(global: global)),
              ),
          ],
        ),
        Text(
          graduate
              ? 'Graduates post to the Global Feed, which students across all universities see.'
              : draft.global
              ? 'Visible to students across all universities on Skilient.'
              : 'Visible only to students at your university.',
          style: text.bodySm,
        ),
        if (draft.hint case final hint?) ...[const SizedBox(height: 12), Text(hint, style: text.bodySm)],
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 16),
        Text('Something else? These open skilient.com.', style: text.bodySm),
        const SizedBox(height: 4),
        Wrap(
          spacing: 4,
          children: [
            TextButton.icon(onPressed: () => _website('/events/new'), icon: const Icon(Ph.calendarPlus, size: 20), label: const Text('Host an event')),
            TextButton.icon(onPressed: () => _website('/feed'), icon: const Icon(Ph.usersThree, size: 20), label: const Text('Post as a society')),
          ],
        ),
      ],
    );
  }

  static String _grouped(int n) => n < 1000 ? '$n' : '${n ~/ 1000},${'${n % 1000}'.padLeft(3, '0')}';

  List<Widget> _pollFields(BuildContext context, ComposerState draft) => [
    const SizedBox(height: 8),
    for (var i = 0; i < draft.options.length; i++)
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SkField(
          label: 'Option ${i + 1}',
          controller: _options[i],
          enabled: !draft.posting,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: i < draft.options.length - 1 ? TextInputAction.next : TextInputAction.done,
          inputFormatters: [LengthLimitingTextInputFormatter(pollOptionMax)],
          onChanged: (value) => _composer.edit((d) => d.copyWith(options: [for (final (j, o) in d.options.indexed) j == i ? value : o])),
          suffix: draft.options.length <= 2
              ? null
              : SkIconButton(
                  icon: Ph.x,
                  label: 'Remove option ${i + 1}',
                  onPressed: () {
                    final left = [...draft.options]..removeAt(i);
                    _fillOptions(left);
                    _composer.edit((d) => d.copyWith(options: left));
                  },
                ),
        ),
      ),
    if (draft.options.length < pollOptionsMax)
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () {
            _options[draft.options.length].clear();
            _composer.edit((d) => d.copyWith(options: [...d.options, '']));
          },
          icon: const Icon(Ph.plus, size: 20),
          label: const Text('Add an option'),
        ),
      ),
    const SizedBox(height: 8),
    Semantics(header: true, child: Text('Closes after', style: context.skText.label)),
    Wrap(
      spacing: 8,
      children: [
        for (var days = 1; days <= pollDaysMax; days++)
          SkChoice(
            label: '$days ${days == 1 ? 'day' : 'days'}',
            selected: draft.days == days,
            onChanged: (_) => _composer.edit((d) => d.copyWith(days: days)),
          ),
      ],
    ),
  ];

  List<Widget> _photos(BuildContext context, ComposerState draft) => [
    if (draft.images.isNotEmpty) ...[
      const SizedBox(height: 8),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [for (final (i, image) in draft.images.indexed) _Tile(key: ValueKey(image.id), image: image, place: i + 1, locked: draft.posting)],
      ),
    ],
    const SizedBox(height: 8),
    Align(
      alignment: Alignment.centerLeft,
      child: SkButton(
        label: switch (draft.images.length) {
          0 => 'Add photos',
          postImagesMax => 'Max $postImagesMax photos',
          final n => 'Add photos ($n/$postImagesMax)',
        },
        icon: Ph.image,
        variant: SkButtonVariant.secondary,
        onPressed: draft.images.length >= postImagesMax || draft.posting ? null : () => unawaited(_composer.addImages()),
      ),
    ),
  ];
}

class _Failure extends StatelessWidget {
  const _Failure(this.error);

  final Object error;

  @override
  Widget build(BuildContext context) {
    final failure = ApiFailure.from(error);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.sk.bgSubtle,
          borderRadius: BorderRadius.circular(SkRadii.md),
          border: Border.all(color: context.sk.error),
        ),
        child: Text(failure.canRetry ? '${failure.message} Your draft is still here.' : failure.message, style: context.skText.bodySm.copyWith(color: context.sk.textError)),
      ),
    );
  }
}

/// A photo that is on its way, has arrived, or can be sent again.
class _Tile extends ConsumerWidget {
  const _Tile({super.key, required this.image, required this.place, required this.locked});

  final DraftImage image;
  final int place;
  final bool locked;

  static const _side = 104.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final composer = ref.read(composerProvider.notifier);
    final failure = image.failure;
    return SizedBox(
      width: _side,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox.square(
            dimension: _side,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(SkRadii.md),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image(
                    image: ResizeImage(MemoryImage(image.bytes), width: 312),
                    fit: BoxFit.cover,
                    semanticLabel: 'Photo $place',
                    errorBuilder: (context, _, _) => ColoredBox(color: context.sk.bgMuted, child: const Icon(Ph.imageBroken)),
                  ),
                  if (image.uploaded == null) ColoredBox(color: context.sk.scrim),
                  if (image.sending)
                    Center(
                      child: CircularProgressIndicator(
                        value: image.progress == 0 ? null : image.progress,
                        color: Colors.white,
                        strokeWidth: 3,
                        semanticsLabel: 'Uploading photo $place',
                      ),
                    ),
                  if (failure != null)
                    IconButton(
                      onPressed: () => composer.retryImage(image),
                      tooltip: 'Upload photo $place again',
                      icon: const Icon(Ph.arrowClockwise, color: Colors.white, size: 28),
                    ),
                  if (!locked)
                    Align(
                      alignment: Alignment.topRight,
                      child: SizedBox.square(
                        dimension: 48,
                        child: IconButton(
                          onPressed: () => composer.removeImage(image),
                          tooltip: 'Remove photo $place',
                          padding: EdgeInsets.zero,
                          icon: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                            child: const Icon(Ph.x, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (failure != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Semantics(
                liveRegion: true,
                child: Text(ApiFailure.from(failure).message, style: context.skText.caption.copyWith(fontSize: 12, color: context.sk.textError)),
              ),
            ),
        ],
      ),
    );
  }
}
