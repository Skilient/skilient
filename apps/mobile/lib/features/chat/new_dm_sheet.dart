import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/openings_models.dart';
import '../../core/network/skilient_exception.dart';
import '../../core/providers.dart';
import '../../core/theme/skilient_theme.dart';
import '../../core/widgets/widgets.dart';
import 'chat_inbox_controller.dart';
import 'chat_repository.dart';

/// Bottom sheet to start or open a 1-on-1 Direct Message with a classmate or friend.
/// Strictly 1-on-1 DMs only (Skilient never allows ad-hoc group chat creation).
class NewDmSheet extends ConsumerStatefulWidget {
  const NewDmSheet({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const NewDmSheet(),
    );
  }

  @override
  ConsumerState<NewDmSheet> createState() => _NewDmSheetState();
}

class _NewDmSheetState extends ConsumerState<NewDmSheet> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<PersonCard> _friends = const [];
  List<PersonCard> _classmates = const [];
  List<PersonCard> _searchResults = const [];
  bool _loadingInitial = true;
  bool _searching = false;
  String? _openingUsername;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_loadInitialPeople());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialPeople() async {
    setState(() {
      _loadingInitial = true;
      _error = null;
    });
    final repo = ref.read(chatRepositoryProvider);
    try {
      final results = await Future.wait([
        repo.listFriends().catchError((_) => const <PersonCard>[]),
        repo.listClassmates(limit: 20).catchError((_) => const <PersonCard>[]),
      ]);
      if (!mounted) return;
      setState(() {
        _friends = results[0];
        _classmates = results[1];
        _loadingInitial = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingInitial = false;
      });
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      setState(() {
        _searchResults = const [];
        _searching = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _searching = true;
      _error = null;
    });

    _debounce = Timer(const Duration(milliseconds: 250), () async {
      try {
        final hits = await ref.read(chatRepositoryProvider).searchPeople(trimmed);
        if (!mounted) return;
        setState(() {
          _searchResults = hits;
          _searching = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _searchResults = const [];
          _searching = false;
        });
      }
    });
  }

  Future<void> _openDm(String username) async {
    final clean = username.trim().toLowerCase().replaceFirst(RegExp(r'^@'), '');
    if (clean.length < 3) {
      setState(() => _error = 'Enter a valid username (at least 3 characters).');
      return;
    }
    setState(() {
      _openingUsername = clean;
      _error = null;
    });

    try {
      final threadId =
          await ref.read(chatInboxProvider.notifier).openOrCreateDm(clean);
      if (!mounted) return;
      if (threadId == null || threadId.isEmpty) {
        setState(() {
          _openingUsername = null;
          _error = 'Could not open a direct message with @$clean.';
        });
        return;
      }
      Navigator.of(context).pop(threadId);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _openingUsername = null;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _openingUsername = null;
        _error = 'Could not open direct message. Try again.';
      });
    }
  }

  List<PersonCard> _combinedPeople() {
    final query =
        _searchController.text.trim().toLowerCase().replaceFirst(RegExp(r'^@'), '');
    final seen = <String>{};
    final out = <PersonCard>[];

    void addAll(List<PersonCard> source, {bool filter = false}) {
      for (final p in source) {
        if (p.username.isEmpty || seen.contains(p.username)) continue;
        if (filter && query.isNotEmpty) {
          final matches = p.fullName.toLowerCase().contains(query) ||
              p.username.toLowerCase().contains(query) ||
              p.department.toLowerCase().contains(query);
          if (!matches) continue;
        }
        seen.add(p.username);
        out.add(p);
      }
    }

    if (query.length >= 2) {
      addAll(_searchResults);
      addAll(_friends, filter: true);
      addAll(_classmates, filter: true);
    } else {
      addAll(_friends, filter: true);
      addAll(_classmates, filter: true);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final apiConfig = ref.watch(apiConfigProvider);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final people = _combinedPeople();
    final rawQuery = _searchController.text.trim();
    final directUsername =
        rawQuery.toLowerCase().replaceFirst(RegExp(r'^@'), '');
    final canOpenDirectHandle =
        RegExp(r'^[a-z0-9_]{3,30}$').hasMatch(directUsername) &&
            !people.any((p) => p.username.toLowerCase() == directUsername);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'New direct message',
                    style: context.sklText.headlineSmall,
                  ),
                ),
                IconButton(
                  icon: const Icon(SkilientIcons.close),
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Text(
              'Pick a friend or classmate, or enter a @username to message.',
              style: context.sklText.bodySmall?.copyWith(color: c.muted),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('new_dm_search_input'),
              controller: _searchController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              onSubmitted: (_) {
                if (canOpenDirectHandle) {
                  unawaited(_openDm(directUsername));
                }
              },
              decoration: InputDecoration(
                hintText: 'Search classmates or enter @username',
                prefixIcon: const Icon(SkilientIcons.search, size: 20),
                suffixIcon: rawQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(SkilientIcons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _onQueryChanged('');
                        },
                      )
                    : null,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              RefusalBanner(
                message: _error!,
                onDismiss: () => setState(() => _error = null),
              ),
            ],
            if (canOpenDirectHandle) ...[
              const SizedBox(height: 10),
              SkilientCard(
                variant: SkilientCardVariant.subtle,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                radius: SkilientRadii.well,
                onTap: _openingUsername == null
                    ? () => _openDm(directUsername)
                    : null,
                child: Row(
                  children: [
                    Icon(SkilientIcons.chat, size: 18, color: c.accentFill),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Message @$directUsername',
                        style: context.sklText.titleSmall?.copyWith(
                          color: c.accentFill,
                        ),
                      ),
                    ),
                    if (_openingUsername == directUsername)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (_loadingInitial || _searching)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  ),
                ),
              )
            else if (people.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  rawQuery.isEmpty
                      ? 'No classmates loaded yet. Type a @username above to start a chat.'
                      : 'No people matched "$rawQuery".',
                  textAlign: TextAlign.center,
                  style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: people.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    color: c.hairline,
                  ),
                  itemBuilder: (context, index) {
                    final person = people[index];
                    final busy = _openingUsername == person.username;
                    final avatarUrl = apiConfig.resolveMediaUrl(
                      person.avatarPath,
                      bucket: 'avatars',
                    );
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      leading: SkilientAvatar(
                        name: person.fullName,
                        imageUrl: avatarUrl,
                        tier: SkilientTier.tryParse(person.tier),
                        size: 40,
                      ),
                      title: Text(
                        person.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.sklText.titleSmall,
                      ),
                      subtitle: Text(
                        person.department.isNotEmpty
                            ? '@${person.username} · ${person.department}'
                            : '@${person.username}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.sklText.bodySmall?.copyWith(
                          color: c.muted,
                        ),
                      ),
                      trailing: busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              'Message',
                              style: SkilientTypography.ui(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: c.accentFill,
                              ),
                            ),
                      onTap: _openingUsername == null
                          ? () => _openDm(person.username)
                          : null,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
