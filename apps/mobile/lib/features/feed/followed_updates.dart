import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/feed/feed_state.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/widgets/post_parts.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart' as content show Media;
import 'package:skilient/shared/linked_text.dart';

/// Updates from ventures someone follows, unranked, once they reach the end of the feed. A venture's page is the
/// website's.
class FollowedUpdates extends ConsumerWidget {
  const FollowedUpdates({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // An extra at the very end: nothing is said while it loads or when it can't.
    final updates = ref.watch(followedUpdatesProvider).value ?? const <FollowedUpdate>[];
    if (updates.isEmpty) return const SizedBox.shrink();
    final text = context.skText;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
            child: Semantics(header: true, child: Text('From ventures you follow', style: text.h4)),
          ),
          for (final (:update, :author) in updates)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SkCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MergeSemantics(
                      child: Semantics(
                        button: true,
                        child: InkWell(
                          onTap: () => openPath(context, '/ventures/${update.ventureId}/updates'),
                          borderRadius: BorderRadius.circular(SkRadii.sm),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(update.ventureTitle, style: text.h4.copyWith(fontSize: 16)),
                                Text(author.isEmpty ? 'Update' : 'Update by $author', style: text.caption),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (update.body.isNotEmpty) ...[const SizedBox(height: 6), LinkedText(update.body)],
                    if (update.media.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      PostImages(
                        images: [for (final m in update.media.take(4)) content.Media(path: m.path, width: m.width, height: m.height)],
                        onOpen: null,
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
