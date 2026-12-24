import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';
import '../controllers/societies_controller.dart';

/// Officer management sheet for reviewing join requests, reviewing induction
/// applications, managing members, and updating membership mode.
class SocietyManageSheet extends ConsumerStatefulWidget {
  const SocietyManageSheet({
    super.key,
    required this.societySlug,
    required this.rounds,
  });

  final String societySlug;
  final List<InductionRoundSummary> rounds;

  @override
  ConsumerState<SocietyManageSheet> createState() => _SocietyManageSheetState();
}

class _SocietyManageSheetState extends ConsumerState<SocietyManageSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  String? _selectedRoundId;
  InductionRoundDetail? _roundDetail;
  bool _loadingRound = false;
  String? _feedback;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref
          .read(societyDetailProvider(widget.societySlug).notifier)
          .loadManageData();
      if (widget.rounds.isNotEmpty) {
        _selectedRoundId = widget.rounds.first.id;
        await _loadRoundApplications(widget.rounds.first.id);
      }
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadRoundApplications(String roundId) async {
    setState(() {
      _selectedRoundId = roundId;
      _loadingRound = true;
    });
    try {
      final round = await ref
          .read(societyDetailProvider(widget.societySlug).notifier)
          .loadInductionRound(roundId);
      if (mounted) {
        setState(() {
          _roundDetail = round;
          _loadingRound = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingRound = false;
          _feedback = formatEventsError(e);
          _isError = true;
        });
      }
    }
  }

  Future<void> _decideJoin(String userId, bool accept) async {
    final err = await ref
        .read(societyDetailProvider(widget.societySlug).notifier)
        .decideJoinRequest(userId: userId, accept: accept);
    if (!mounted) return;
    setState(() {
      _feedback = err ?? (accept ? 'Member approved.' : 'Request declined.');
      _isError = err != null;
    });
  }

  Future<void> _decideApplication(String applicationId, String action) async {
    final err = await ref
        .read(societyDetailProvider(widget.societySlug).notifier)
        .decideInductionApplication(applicationId: applicationId, action: action);
    if (!mounted) return;
    setState(() {
      _feedback = err ?? 'Application updated ($action).';
      _isError = err != null;
    });
    if (err == null && _selectedRoundId != null) {
      await _loadRoundApplications(_selectedRoundId!);
    }
  }

  Future<void> _setMode(String mode) async {
    final err = await ref
        .read(societyDetailProvider(widget.societySlug).notifier)
        .setMembershipMode(mode);
    if (!mounted) return;
    setState(() {
      _feedback = err ?? 'Membership mode set to $mode.';
      _isError = err != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final state = ref.watch(societyDetailProvider(widget.societySlug));
    final manage = state.manageData;

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Manage society',
                      style: context.sklText.headlineSmall,
                    ),
                  ),
                  IconButton(
                    icon: Icon(SkilientIcons.close, color: c.muted),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            if (_feedback != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: _isError
                    ? RefusalBanner(
                        message: _feedback!,
                        onDismiss: () => setState(() => _feedback = null),
                      )
                    : Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: c.selectedBg,
                          borderRadius: SkilientRadii.wellBorder,
                          border: Border.all(color: c.selectedBorder),
                        ),
                        child: Text(
                          _feedback!,
                          style: SkilientTypography.ui(
                            fontSize: 13,
                            color: c.ink,
                          ),
                        ),
                      ),
              ),
            TabBar(
              controller: _tabs,
              labelColor: c.accentFill,
              unselectedLabelColor: c.muted,
              indicatorColor: c.accentFill,
              tabs: [
                Tab(
                  text:
                      'Requests (${manage?.joinRequests.length ?? 0})',
                ),
                const Tab(text: 'Inductions'),
                Tab(text: 'Members (${manage?.members.length ?? 0})'),
              ],
            ),
            Expanded(
              child: state.loadingManage && manage == null
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          SkeletonLoader(height: 54),
                          SizedBox(height: 12),
                          SkeletonLoader(height: 54),
                        ],
                      ),
                    )
                  : TabBarView(
                      controller: _tabs,
                      children: [
                        _buildRequestsTab(manage),
                        _buildInductionsTab(),
                        _buildMembersTab(manage),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestsTab(SocietyManageData? manage) {
    final requests = manage?.joinRequests ?? const [];
    if (requests.isEmpty) {
      return const EmptyStateView(
        icon: SkilientIcons.people,
        title: 'No pending join requests',
        body: 'New requests from students appear here for officer review.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final req = requests[index];
        return SkilientCard(
          variant: SkilientCardVariant.glass,
          child: Row(
            children: [
              SkilientAvatar(name: req.name, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(req.name, style: context.sklText.titleSmall),
                    if (req.username.isNotEmpty)
                      Text(
                        '@${req.username}',
                        style: SkilientTypography.mono(
                          fontSize: 11.5,
                          color: context.skl.muted,
                        ),
                      ),
                  ],
                ),
              ),
              SkilientButton(
                label: 'Decline',
                size: SkilientButtonSize.compact,
                variant: SkilientButtonVariant.secondary,
                onPressed: () => _decideJoin(req.userId, false),
              ),
              const SizedBox(width: 8),
              SkilientButton(
                label: 'Accept',
                size: SkilientButtonSize.compact,
                onPressed: () => _decideJoin(req.userId, true),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInductionsTab() {
    if (widget.rounds.isEmpty) {
      return const EmptyStateView(
        icon: SkilientIcons.badge,
        title: 'No induction rounds',
        body: 'Published induction rounds and their applications show up here.',
      );
    }

    final apps = _roundDetail?.applications ?? const [];
    final roleNames = {
      for (final r in (_roundDetail?.roles ?? const <InductionRoleItem>[]))
        r.id: r.title,
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.rounds.map((r) {
            return SkilientPill(
              label: r.title,
              selected: _selectedRoundId == r.id,
              onTap: () => _loadRoundApplications(r.id),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        if (_loadingRound) ...[
          const SkeletonLoader(height: 76),
          const SizedBox(height: 10),
          const SkeletonLoader(height: 76),
        ] else if (apps.isEmpty) ...[
          const EmptyStateView(
            icon: SkilientIcons.badge,
            title: 'No applications yet',
            body: 'Student applications for this round will appear here.',
          ),
        ] else ...[
          for (final app in apps) ...[
            SkilientCard(
              variant: SkilientCardVariant.glass,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          app.name,
                          style: context.sklText.titleSmall,
                        ),
                      ),
                      SkilientPill(label: formatCategoryLabel(app.status)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Role: ${roleNames[app.roleId] ?? 'Applicant'}',
                    style: context.sklText.bodySmall?.copyWith(
                      color: context.skl.muted,
                    ),
                  ),
                  if (app.answers.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    for (final ans in app.answers)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          ans,
                          style: context.sklText.bodySmall,
                        ),
                      ),
                  ],
                  if (app.status == 'pending' ||
                      app.status == 'shortlisted') ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (app.status == 'pending')
                          SkilientButton(
                            label: 'Shortlist',
                            size: SkilientButtonSize.compact,
                            variant: SkilientButtonVariant.secondary,
                            onPressed: () =>
                                _decideApplication(app.id, 'shortlist'),
                          ),
                        SkilientButton(
                          label: 'Accept',
                          size: SkilientButtonSize.compact,
                          onPressed: () =>
                              _decideApplication(app.id, 'accept'),
                        ),
                        SkilientButton(
                          label: 'Decline',
                          size: SkilientButtonSize.compact,
                          variant: SkilientButtonVariant.signal,
                          onPressed: () =>
                              _decideApplication(app.id, 'decline'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }

  Widget _buildMembersTab(SocietyManageData? manage) {
    final members = manage?.members ?? const [];
    final mode = manage?.membershipMode ?? 'open';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Membership mode', style: context.sklText.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const ['open', 'request', 'inductions'].map((m) {
            return m;
          }).map((m) {
            return SkilientPill(
              label: formatCategoryLabel(m),
              selected: mode == m,
              onTap: () => _setMode(m),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text('Roster', style: context.sklText.titleSmall),
        const SizedBox(height: 8),
        for (final member in members) ...[
          SkilientCard(
            variant: SkilientCardVariant.glass,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                SkilientAvatar(
                  name: member.name,
                  tier: SkilientTier.tryParse(member.tier),
                  size: 38,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.name, style: context.sklText.titleSmall),
                      Text(
                        [
                          formatCategoryLabel(
                            member.title.isNotEmpty ? member.title : member.role,
                          ),
                          if (member.teamTitle.isNotEmpty) member.teamTitle,
                        ].join(' · '),
                        style: context.sklText.bodySmall?.copyWith(
                          color: context.skl.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (manage?.isPresident == true && member.role == 'officer')
                  SkilientButton(
                    label: 'Remove',
                    size: SkilientButtonSize.compact,
                    variant: SkilientButtonVariant.ghost,
                    onPressed: () async {
                      final err = await ref
                          .read(
                            societyDetailProvider(widget.societySlug).notifier,
                          )
                          .removeOfficer(member.userId);
                      if (mounted) {
                        setState(() {
                          _feedback = err ?? 'Officer removed.';
                          _isError = err != null;
                        });
                      }
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
