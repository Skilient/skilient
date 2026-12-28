import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/features/post/posts.dart';
import 'package:skilient/features/post/retry.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/linked_text.dart';
import 'package:skilient/shared/time.dart';

/// Why something on a card didn't work, under it.
class InlineProblem extends StatelessWidget {
  const InlineProblem(this.error, {super.key});

  final Object? error;

  @override
  Widget build(BuildContext context) => error == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Semantics(
            liveRegion: true,
            child: Text(ApiFailure.from(error!).message, style: context.skText.bodySm.copyWith(color: context.sk.textError)),
          ),
        );
}

/// The quiet panel an event, a venture or a link sits in.
class PostPanel extends StatelessWidget {
  const PostPanel({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(14)});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Material(
    color: context.sk.bgSubtle,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SkRadii.md),
      side: BorderSide(color: context.sk.borderDefault),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// A post's photos: one at its own shape, or up to four in a grid. Each opens the viewer.
class PostImages extends ConsumerWidget {
  const PostImages({super.key, required this.images, required this.onOpen});

  final List<Media> images;

  /// Called with the photo's place, counted from 1.
  final ValueChanged<int>? onOpen;

  static const _gap = 4.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    Widget photo(int i, {double? ratio}) => SkPhoto(
      url: config?.imageUrl('post-media', images[i].path) ?? '',
      label: images.length == 1 ? 'Photo' : 'Photo ${i + 1} of ${images.length}',
      aspectRatio: ratio,
      radius: 0,
      onTap: onOpen == null ? null : () => onOpen!(i + 1),
    );
    Widget row(int first) => Row(
      children: [
        Expanded(child: photo(first, ratio: 1)),
        const SizedBox(width: _gap),
        Expanded(child: photo(first + 1, ratio: 1)),
      ],
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(SkRadii.md),
      child: switch (images.length) {
        // A tall screenshot is cut so that the post still fits the screen; the viewer shows all of it.
        1 => photo(0, ratio: images[0].width > 0 && images[0].height > 0 ? (images[0].width / images[0].height).clamp(0.75, 2.4) : 4 / 3),
        2 => row(0),
        // One large and two small, all filled: each is told the shape of its place.
        3 => LayoutBuilder(
          builder: (context, box) {
            final height = box.maxWidth / 1.5, column = (box.maxWidth - _gap) / 3, half = (height - _gap) / 2;
            return Row(
              children: [
                SizedBox(
                  width: column * 2,
                  child: photo(0, ratio: column * 2 / height),
                ),
                const SizedBox(width: _gap),
                SizedBox(
                  width: column,
                  child: Column(
                    children: [
                      photo(1, ratio: column / half),
                      const SizedBox(height: _gap),
                      photo(2, ratio: column / half),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        _ => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row(0),
            const SizedBox(height: _gap),
            row(2),
          ],
        ),
      },
    );
  }
}

/// When and where, then Going and Interested. Pressing your choice again clears it.
class EventBlock extends ConsumerStatefulWidget {
  const EventBlock({super.key, required this.postId, required this.event});

  final String postId;
  final PostCard_Event event;

  @override
  ConsumerState<EventBlock> createState() => _EventBlockState();
}

class _EventBlockState extends ConsumerState<EventBlock> {
  bool _busy = false;
  Object? _problem;

  Future<void> _choose(String status) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await ref.read(postsProvider.notifier).rsvp(widget.postId, widget.event.mine == status ? '' : status);
    } catch (error) {
      if (mounted) setState(() => _problem = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final text = context.skText;
    final starts = parseTime(event.startsAt);
    final url = Uri.tryParse(event.url);
    Widget line(IconData icon, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: MediaQuery.textScalerOf(context).scale(2)),
            child: Icon(icon, size: 18, color: context.sk.textSecondary),
          ),
          const SizedBox(width: 8),
          Expanded(child: child),
        ],
      ),
    );
    return PostPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (starts != null) line(Ph.calendarBlank, Text(eventTime(starts), style: text.label.copyWith(fontSize: 14, height: 1.5))),
          if (event.place.isNotEmpty) line(Ph.mapPin, Text(event.place, style: text.bodySm.copyWith(color: context.sk.textPrimary))),
          if (event.url.isNotEmpty && url != null) line(Ph.linkSimple, LinkedText(event.url, maxLines: 1, style: text.bodySm)),
          if (eventIsPast(event, ref.watch(nowProvider)()))
            Text('This event has happened.', style: text.bodySm)
          else
            Wrap(
              spacing: 8,
              children: [
                SkChoice(label: 'Going', icon: event.mine == 'going' ? Ph.check : null, selected: event.mine == 'going', onChanged: _busy ? null : (_) => _choose('going')),
                SkChoice(
                  label: 'Interested',
                  icon: event.mine == 'interested' ? Ph.check : null,
                  selected: event.mine == 'interested',
                  onChanged: _busy ? null : (_) => _choose('interested'),
                ),
              ],
            ),
          const SizedBox(height: 4),
          Text('${event.going} going · ${event.interested} interested', style: text.caption),
          InlineProblem(_problem),
        ],
      ),
    );
  }
}

/// One vote each. The results show once you have voted, when it closes, or to the author.
class PollBlock extends ConsumerStatefulWidget {
  const PollBlock({super.key, required this.postId, required this.poll, required this.isMine});

  final String postId;
  final PostCard_Poll poll;
  final bool isMine;

  @override
  ConsumerState<PollBlock> createState() => _PollBlockState();
}

class _PollBlockState extends ConsumerState<PollBlock> {
  final _key = RetryKey();
  bool _busy = false;
  Object? _problem;

  Future<void> _vote(int position) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await ref.read(postsProvider.notifier).vote(widget.postId, position, action: _key.of(position));
      _key.done();
    } catch (error) {
      if (mounted) setState(() => _problem = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final poll = widget.poll;
    final voted = poll.myVote > 0;
    final results = voted || poll.closed || widget.isMine;
    final closes = parseTime(poll.closesAt);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in poll.options) Padding(padding: const EdgeInsets.only(bottom: 8), child: results ? _result(context, option) : _choice(context, option)),
        Text(
          [
            '${poll.total} ${poll.total == 1 ? 'vote' : 'votes'}',
            if (poll.closed) 'Closed' else if (closes != null) 'Closes ${dayAndTime(closes)}',
            if (!results) 'results after you vote',
          ].join(' · '),
          style: context.skText.caption,
        ),
        InlineProblem(_problem),
      ],
    );
  }

  Widget _frame(BuildContext context, {required Widget child, bool mine = false}) => Material(
    color: context.sk.surfaceHi,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SkRadii.md),
      side: BorderSide(color: mine ? context.sk.selectedBorder : context.sk.borderStrong),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );

  Widget _choice(BuildContext context, PostCard_PollOption option) => Semantics(
    button: true,
    child: _frame(
      context,
      child: InkWell(
        onTap: _busy ? null : () => _vote(option.position),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              heightFactor: 1,
              child: Text(option.label, style: context.skText.body),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _result(BuildContext context, PostCard_PollOption option) {
    final mine = widget.poll.myVote == option.position;
    // Content hides a count (-1) until the vote has gone through.
    final share = option.votes < 0 ? null : (widget.poll.total == 0 ? 0.0 : option.votes / widget.poll.total);
    final body = context.skText.body;
    return MergeSemantics(
      child: _frame(
        context,
        mine: mine,
        child: Stack(
          children: [
            if (share != null)
              Positioned.fill(
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: share.clamp(0, 1),
                  child: ColoredBox(color: context.sk.selectedBg),
                ),
              ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: option.label,
                          children: [
                            if (mine)
                              TextSpan(
                                text: ' (your vote)',
                                style: TextStyle(color: context.sk.textSecondary, fontWeight: FontWeight.w400),
                              ),
                          ],
                        ),
                        style: mine ? body.copyWith(fontWeight: FontWeight.w600) : body,
                      ),
                    ),
                    if (share != null) ...[
                      const SizedBox(width: 12),
                      Text('${(share * 100).round()}%', style: context.skText.mono.copyWith(fontSize: 14, color: context.sk.textPrimary)),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The venture an invite is for, or the one that shipped. Its page is the website's.
class VentureBlock extends StatelessWidget {
  const VentureBlock({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final v = post.venture;
    final text = context.skText;
    if (v == null) return PostPanel(child: Text('This venture is no longer available.', style: text.bodySm));
    void open() => openPath(context, '/ventures/${v.id}');
    if (post.card.type == 'shipped') {
      return PostPanel(
        onTap: open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(v.title, style: text.h4),
            if (v.team.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Built by ${_names([for (final m in v.team) m.name])}', style: text.bodySm),
            ],
          ],
        ),
      );
    }
    final state = v.isMember
        ? "You're on the team"
        : switch (v.application) {
            'pending' => 'Requested',
            'accepted' => 'Accepted',
            _ => null,
          };
    final places = v.openPlaces;
    return PostPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(v.title, style: text.h4),
          const SizedBox(height: 2),
          Text(
            [v.startup ? 'Startup' : 'Project', '${v.members} of ${v.teamSize} members', if (places > 0) '$places open ${places == 1 ? 'role' : 'roles'}'].join(' · '),
            style: text.bodySm,
          ),
          if (v.roles.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final role in v.roles) SkTag(role.title, color: context.sk.textPrimary)]),
          ],
          const SizedBox(height: 12),
          if (state != null)
            Align(
              alignment: Alignment.centerLeft,
              child: SkTag(state, icon: state == 'Requested' ? null : Ph.checkCircle, color: context.sk.textPrimary),
            )
          else if (v.takesApplications)
            Align(
              alignment: Alignment.centerLeft,
              child: SkButton(label: 'Apply', onPressed: open),
            )
          else
            Text('Not taking applications.', style: text.bodySm),
        ],
      ),
    );
  }

  static String _names(List<String> names) => names.length < 2 ? names.join() : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
}

/// What a link leads to, without its picture: loading that would tell the other site who is reading (decisions
/// 2026-09-29).
class LinkPreview extends ConsumerWidget {
  const LinkPreview({super.key, required this.link});

  final PostCard_Link link;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    final url = Uri.tryParse(link.url);
    return MergeSemantics(
      child: Semantics(
        link: true,
        child: PostPanel(
          onTap: url == null ? null : () => openAddress(context, ref, url),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (link.siteName.isNotEmpty) Text(link.siteName, style: text.caption),
              Text(link.title.isEmpty ? link.url : link.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.label.copyWith(fontSize: 14)),
              if (link.description.isNotEmpty) Text(link.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.caption),
            ],
          ),
        ),
      ),
    );
  }
}
