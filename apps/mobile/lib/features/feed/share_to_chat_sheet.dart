import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/chat_models.dart';
import '../../core/network/skilient_exception.dart';
import '../../core/providers.dart';
import '../../core/theme/skilient_theme.dart';
import '../../core/widgets/widgets.dart';
import 'feed_repository.dart';

/// Bottom sheet allowing a student to share a post into up to 5 chat threads
/// via `messaging/ShareTargets` and `messaging/SharePost`.
class ShareToChatSheet extends ConsumerStatefulWidget {
  const ShareToChatSheet({
    super.key,
    required this.postId,
  });

  final String postId;

  static Future<bool?> show(
    BuildContext context, {
    required String postId,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ShareToChatSheet(postId: postId),
    );
  }

  @override
  ConsumerState<ShareToChatSheet> createState() => _ShareToChatSheetState();
}

class _ShareToChatSheetState extends ConsumerState<ShareToChatSheet> {
  final _searchController = TextEditingController();
  final _noteController = TextEditingController();
  final Set<String> _selectedIds = <String>{};

  List<ShareTarget> _targets = const [];
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTargets();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadTargets([String query = '']) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final targets = await ref
          .read(feedRepositoryProvider)
          .fetchShareTargets(query: query.trim());
      if (!mounted) return;
      setState(() {
        _targets = targets;
        _loading = false;
      });
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load your chats. Try again.';
      });
    }
  }

  void _toggleSelection(String threadId) {
    setState(() {
      if (_selectedIds.contains(threadId)) {
        _selectedIds.remove(threadId);
      } else if (_selectedIds.length < 5) {
        _selectedIds.add(threadId);
      } else {
        _error = 'You can share to up to 5 chats at once.';
      }
    });
  }

  Future<void> _submit() async {
    if (_selectedIds.isEmpty) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(feedRepositoryProvider).sharePost(
            postId: widget.postId,
            threadIds: _selectedIds.toList(),
            note: _noteController.text.trim(),
          );
      if (mounted) Navigator.of(context).pop(true);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Could not share this post. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final apiConfig = ref.watch(apiConfigProvider);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Share to chat', style: context.sklText.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Choose up to 5 chats to send this post to.',
            style: context.sklText.bodyMedium?.copyWith(color: c.muted),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: _loadTargets,
            decoration: InputDecoration(
              hintText: 'Search people or venture chats',
              prefixIcon: Icon(SkilientIcons.search, size: 18, color: c.muted),
            ),
          ),
          const SizedBox(height: 12),
          if (_error != null) ...[
            RefusalBanner(
              message: _error!,
              onRetry: _targets.isEmpty ? () => _loadTargets(_searchController.text) : null,
            ),
            const SizedBox(height: 12),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: _loading
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SkeletonLoader(height: 48),
                      SizedBox(height: 8),
                      SkeletonLoader(height: 48),
                      SizedBox(height: 8),
                      SkeletonLoader(height: 48),
                    ],
                  )
                : _targets.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            'No chats available to share with yet.',
                            style: context.sklText.bodyMedium
                                ?.copyWith(color: c.muted),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: _targets.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: c.hairline),
                        itemBuilder: (_, index) {
                          final target = _targets[index];
                          final selected = _selectedIds.contains(target.id);
                          return ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            leading: SkilientAvatar(
                              name: target.title,
                              imageUrl: apiConfig.resolveMediaUrl(
                                target.avatarPath,
                                bucket: 'avatars',
                              ),
                              size: 36,
                            ),
                            title: Text(
                              target.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.sklText.titleSmall,
                            ),
                            subtitle: target.username.isNotEmpty
                                ? Text(
                                    '@${target.username}',
                                    style: context.sklText.bodySmall,
                                  )
                                : Text(
                                    target.type == 'group'
                                        ? 'Group chat'
                                        : 'Direct message',
                                    style: context.sklText.bodySmall,
                                  ),
                            trailing: Icon(
                              selected
                                  ? SkilientIcons.check
                                  : SkilientIcons.add,
                              size: 18,
                              color: selected ? c.accentFill : c.muted,
                            ),
                            onTap: () => _toggleSelection(target.id),
                          );
                        },
                      ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLength: 300,
            decoration: const InputDecoration(
              hintText: 'Add a short note (optional)',
            ),
          ),
          const SizedBox(height: 12),
          SkilientButton(
            label: _selectedIds.isEmpty
                ? 'Send'
                : 'Send to ${_selectedIds.length} ${_selectedIds.length == 1 ? 'chat' : 'chats'}',
            icon: SkilientIcons.share,
            loading: _submitting,
            expand: true,
            onPressed: _selectedIds.isEmpty ? null : _submit,
          ),
        ],
      ),
    );
  }
}
