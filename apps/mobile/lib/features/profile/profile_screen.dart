import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/post_list.dart';
import 'package:skilient/features/post/widgets/tier_badge.dart';
import 'package:skilient/features/profile/actions.dart';
import 'package:skilient/features/profile/overview.dart';
import 'package:skilient/features/profile/profile_options.dart';
import 'package:skilient/features/profile/profile_state.dart';
import 'package:skilient/features/profile/skills.dart';
import 'package:skilient/features/profile/widgets.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/linked_text.dart';

/// The parts of a profile; all but the first are pages of their own on the web.
enum ProfileTab {
  overview('Overview'),
  ventures('Ventures'),
  skills('Skills'),
  activity('Activity');

  const ProfileTab(this.label);

  final String label;
}

/// Someone's profile, or your own. People decides what a reader sees of it.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, required this.username, this.tab = ProfileTab.overview});

  final String username;
  final ProfileTab tab;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late ProfileTab _tab = widget.tab;

  Future<void> _refresh(ProfileLookup? shown) async {
    if (shown is FullProfile) {
      final id = shown.profile.userId;
      ref
        ..invalidate(profileSkillsProvider((userId: id, isOwner: shown.profile.isOwner)))
        ..invalidate(endorsementsProvider(id))
        ..invalidate(profileCredentialsProvider(id))
        ..invalidate(recordHighlightsProvider(id))
        ..invalidate(profileVenturesProvider(id))
        ..invalidate(activityProvider(id));
    }
    ref
      ..invalidate(relationProvider(widget.username))
      ..invalidate(profileProvider(widget.username));
    try {
      await ref.read(profileProvider(widget.username).future);
    } catch (error) {
      if (mounted) showSkFailure(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lookup = ref.watch(profileProvider(widget.username));
    final shown = lookup.value;
    return Scaffold(
      appBar: AppBar(title: Text('@${widget.username.toLowerCase()}', overflow: TextOverflow.ellipsis)),
      body: SkAsync(
        value: lookup,
        onRetry: () => ref.invalidate(profileProvider(widget.username)),
        loading: (_) => const _Loading(),
        builder: (context, lookup) => switch (lookup) {
          FullProfile() || RestrictedProfile() => RefreshIndicator(
            onRefresh: () => _refresh(shown),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: lookup is FullProfile ? _full(context, lookup) : _restricted(context, lookup as RestrictedProfile),
            ),
          ),
          TooManyProfiles() => const SkEmpty(
            icon: Ph.shieldCheck,
            title: "That's a lot of profiles for one day",
            description: 'To protect students from scraping, you can open 300 profiles a day. Try again tomorrow.',
          ),
          MissingProfile() => SkEmpty(
            icon: Ph.userCircle,
            title: "We couldn't find that page",
            description: "The link may be wrong, or the page (or profile) isn't available to you.",
            actionLabel: 'Go to Home',
            onAction: () => context.go('/feed'),
          ),
        },
      ),
    );
  }

  List<Widget> _restricted(BuildContext context, RestrictedProfile lookup) {
    final card = lookup.card;
    return [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(name: card.fullName, username: card.username, department: card.department, graduationYear: card.graduationYear, tier: lookup.tier),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
              child: RelationActions(userId: card.userId, username: card.username, fullName: card.fullName),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: context.sk.bgSubtle, borderRadius: BorderRadius.circular(SkRadii.md)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Ph.lockSimple, size: 20, color: context.sk.textSecondary),
                    const SizedBox(width: 10),
                    Expanded(child: Text(restrictedNote(card.fullName, card.visibility), style: context.skText.bodySm)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _full(BuildContext context, FullProfile lookup) {
    final p = lookup.profile;
    final activity = _tab == ProfileTab.activity ? ref.watch(activityProvider(p.userId)) : null;
    return [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              name: p.fullName,
              username: p.username,
              university: p.universityName,
              department: p.department,
              graduationYear: p.graduationYear,
              avatarPath: p.avatarPath,
              coverPath: p.coverPath,
              githubLogin: lookup.githubLogin,
              tier: lookup.tier,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: p.isOwner
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: SkButton(label: 'Edit profile', icon: Ph.pencilSimple, variant: SkButtonVariant.secondary, onPressed: () => openPath(context, '/settings/profile')),
                    )
                  : RelationActions(userId: p.userId, username: p.username, fullName: p.fullName),
            ),
          ],
        ),
      ),
      PinnedHeaderSliver(
        child: ColoredBox(
          color: context.sk.bgPage,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                for (final tab in ProfileTab.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: SkChoice(label: tab.label, selected: tab == _tab, onChanged: (_) => setState(() => _tab = tab)),
                  ),
              ],
            ),
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
      switch (_tab) {
        ProfileTab.overview => SliverToBoxAdapter(child: OverviewTab(profile: p)),
        ProfileTab.ventures => SliverToBoxAdapter(child: _Ventures(profile: p)),
        ProfileTab.skills => SliverToBoxAdapter(
          child: SkillsTab(of: (userId: p.userId, isOwner: p.isOwner), fullName: p.fullName),
        ),
        ProfileTab.activity => PostListSliver(
          list: activity!,
          onMore: ref.read(activityProvider(p.userId).notifier).more,
          onRetry: ref.read(activityProvider(p.userId).notifier).refresh,
          empty: SkEmpty(
            icon: Ph.clockCounterClockwise,
            title: 'No posts yet',
            description: p.isOwner ? 'Your posts will show here.' : "${p.fullName}'s posts will show here.",
          ),
        ),
      },
      const SliverToBoxAdapter(child: SafeArea(top: false, child: SizedBox(height: 24))),
    ];
  }
}

/// The cover and who this is.
class _Header extends ConsumerWidget {
  const _Header({
    required this.name,
    required this.username,
    required this.department,
    required this.graduationYear,
    this.university = '',
    this.avatarPath = '',
    this.coverPath = '',
    this.githubLogin = '',
    this.tier = '',
  });

  final String name, username, department, university, avatarPath, coverPath, githubLogin, tier;
  final int graduationYear;

  static const _avatar = 84.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final text = context.skText;
    final t = context.sk;
    final cover = config?.imageUrl('covers', coverPath);
    final study = [if (department.isNotEmpty) department, if (graduationYear > 0) 'Batch of $graduationYear'].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, _avatar / 2),
              child: AspectRatio(
                aspectRatio: 3,
                child: cover == null
                    ? DecoratedBox(
                        decoration: BoxDecoration(color: t.bgSubtle, borderRadius: BorderRadius.circular(SkRadii.lg)),
                      )
                    : SkPhoto(url: cover, label: "$name's cover image", radius: SkRadii.lg),
              ),
            ),
            Positioned(
              left: 24,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: t.bgPage, shape: BoxShape.circle),
                child: SkAvatar(name: name, imageUrl: config?.imageUrl('avatars', avatarPath), size: _avatar),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(header: true, child: Text(name, style: text.h2)),
                  if (tier.isNotEmpty) TierBadge(tier),
                ],
              ),
              Text('@$username', style: text.bodySm),
              if (university.isNotEmpty) ...[const SizedBox(height: 6), Text(university, style: text.body.copyWith(fontWeight: FontWeight.w600))],
              if (study.isNotEmpty) Text(study, style: text.bodySm),
              if (githubLogin.isNotEmpty)
                LinkRow(
                  icon: Ph.githubLogo,
                  label: githubLogin,
                  semanticsLabel: '$githubLogin on GitHub, opens GitHub',
                  onTap: () => openAddress(context, ref, Uri.https('github.com', '/$githubLogin')),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The ventures someone is on, with their part in each; a venture's page is the website's.
class _Ventures extends ConsumerStatefulWidget {
  const _Ventures({required this.profile});

  final GetProfileResponse_Full profile;

  @override
  ConsumerState<_Ventures> createState() => _VenturesState();
}

class _VenturesState extends ConsumerState<_Ventures> {
  static const _statuses = {'recruiting': 'Recruiting', 'in_progress': 'In progress', 'completed': 'Completed', 'abandoned': 'Abandoned'};

  bool _abandoned = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final text = context.skText;
    return SkAsync(
      value: ref.watch(profileVenturesProvider(p.userId)),
      onRetry: () => ref.invalidate(profileVenturesProvider(p.userId)),
      loading: (_) => const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: SkSkeleton(height: 180, radius: SkRadii.card)),
      builder: (context, all) {
        final hidden = all.where((v) => v.status == 'abandoned').length;
        final shown = _abandoned ? all : all.where((v) => v.status != 'abandoned').toList();
        if (shown.isEmpty && hidden > 0) {
          return SkEmpty(
            icon: Ph.rocket,
            title: 'No active or completed ventures',
            description: '$hidden abandoned ${hidden == 1 ? 'venture is' : 'ventures are'} hidden by default.',
            actionLabel: 'Show abandoned ($hidden)',
            onAction: () => setState(() => _abandoned = true),
          );
        }
        if (shown.isEmpty) {
          return SkEmpty(
            icon: Ph.rocket,
            title: 'No ventures yet',
            description: p.isOwner
                ? 'Projects you build with others show here with your role. Finished ventures count most toward your rank.'
                : 'Ventures ${p.fullName} builds with others will show here.',
            actionLabel: p.isOwner ? 'Find a venture' : null,
            onAction: p.isOwner ? () => openPath(context, '/ventures') : null,
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, v) in shown.indexed) ...[
                      if (i > 0) const Divider(),
                      MergeSemantics(
                        child: Semantics(
                          button: true,
                          child: InkWell(
                            onTap: () => openPath(context, '/ventures/${v.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(v.title, style: text.h4.copyWith(fontSize: 16)),
                                        Text(v.detail, style: text.bodySm),
                                      ],
                                    ),
                                  ),
                                  if (_statuses[v.status] case final status?) ...[const SizedBox(width: 10), SkTag(status)],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (hidden > 0) TextButton(onPressed: () => setState(() => _abandoned = !_abandoned), child: Text(_abandoned ? 'Hide abandoned' : 'Show abandoned ($hidden)')),
            ],
          ),
        );
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const SingleChildScrollView(
    physics: NeverScrollableScrollPhysics(),
    padding: EdgeInsets.symmetric(horizontal: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 3,
          child: SkSkeleton(height: double.infinity, radius: SkRadii.lg),
        ),
        SizedBox(height: 16),
        SkSkeleton(width: 84, height: 84, radius: 42),
        SizedBox(height: 16),
        SkSkeleton(width: 190, height: 24),
        SizedBox(height: 8),
        SkSkeleton(width: 120),
        SizedBox(height: 24),
        SkSkeleton(height: 48, radius: 24),
        SizedBox(height: 16),
        SkSkeleton(height: 160, radius: SkRadii.card),
      ],
    ),
  );
}
