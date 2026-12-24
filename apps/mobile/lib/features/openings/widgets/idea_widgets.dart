import 'package:flutter/material.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/openings_dto.dart';

/// Up/down vote stepper strictly for Project Ideas (the sole voting exception
/// on Skilient; never affects rank, feed, or billing).
class IdeaVoteControl extends StatelessWidget {
  const IdeaVoteControl({
    super.key,
    required this.score,
    required this.myVote,
    required this.isOwn,
    this.pending = false,
    required this.onVote,
  });

  final int score;
  final int myVote;
  final bool isOwn;
  final bool pending;
  final void Function(int direction) onVote;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final disabled = isOwn || pending;
    final upActive = myVote == 1;
    final downActive = myVote == -1;

    return Semantics(
      label: 'Vote on this idea. Current score $score.',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: c.surfaceSunk,
          borderRadius: SkilientRadii.wellBorder,
          border: Border.all(color: c.glassBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _VoteButton(
              icon: SkilientIcons.arrowUp,
              tooltip: isOwn ? 'You cannot vote on your own idea' : 'Upvote idea',
              active: upActive,
              activeColor: c.accentFill,
              disabled: disabled,
              onPressed: () => onVote(1),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                '$score',
                style: SkilientTypography.mono(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: upActive
                      ? c.accentFill
                      : downActive
                          ? c.errorInk
                          : c.ink,
                ),
              ),
            ),
            _VoteButton(
              icon: SkilientIcons.arrowDown,
              tooltip:
                  isOwn ? 'You cannot vote on your own idea' : 'Downvote idea',
              active: downActive,
              activeColor: c.errorInk,
              disabled: disabled,
              onPressed: () => onVote(-1),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.activeColor,
    required this.disabled,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool active;
  final Color activeColor;
  final bool disabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final fg = disabled
        ? c.faint
        : active
            ? activeColor
            : c.muted;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? activeColor.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: disabled ? null : onPressed,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 34,
            height: 32,
            child: Icon(icon, size: 18, color: fg),
          ),
        ),
      ),
    );
  }
}

/// Liquid Glass card displaying a Project Idea in `/ideas` and `/explore`.
class IdeaListCard extends StatelessWidget {
  const IdeaListCard({
    super.key,
    required this.idea,
    required this.isOwn,
    this.voting = false,
    required this.onTap,
    required this.onVote,
    this.onSkillTap,
  });

  final IdeaSummaryItem idea;
  final bool isOwn;
  final bool voting;
  final VoidCallback onTap;
  final void Function(int direction) onVote;
  final void Function(IdeaSkillTag skill)? onSkillTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final age = formatRelativeAge(idea.createdAt);
    final metaParts = <String>[
      idea.authorName,
      if (idea.universityName.isNotEmpty) idea.universityName,
      if (age.isNotEmpty) age,
    ];

    return SkilientCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IdeaVoteControl(
            score: idea.score,
            myVote: idea.myVote,
            isOwn: isOwn,
            pending: voting,
            onVote: onVote,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _StatusBadge(isOpen: idea.isOpen),
                    const SizedBox(width: 6),
                    Text(
                      'Team of ${idea.teamSize}',
                      style: SkilientTypography.mono(
                        fontSize: 11,
                        color: c.muted,
                      ),
                    ),
                    if (idea.teamsCount > 0) ...[
                      const SizedBox(width: 8),
                      Text(
                        '${idea.teamsCount} ${idea.teamsCount == 1 ? 'team' : 'teams'}',
                        style: SkilientTypography.mono(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: c.accentFill,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  idea.title,
                  style: context.sklText.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (idea.problem.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    idea.problem,
                    style: context.sklText.bodyMedium?.copyWith(color: c.muted),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (idea.skills.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final skill in idea.skills.take(4))
                        SkillChip(
                          label: skill.name,
                          onTap: onSkillTap != null
                              ? () => onSkillTap!(skill)
                              : null,
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        metaParts.join(' · '),
                        style: context.sklText.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(SkilientIcons.comment, size: 14, color: c.muted),
                    const SizedBox(width: 4),
                    Text(
                      '${idea.commentsCount}',
                      style: SkilientTypography.mono(
                        fontSize: 11.5,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isOpen});

  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final fg = isOpen ? c.successInk : c.muted;
    final bg = isOpen
        ? c.successInk.withValues(alpha: c.isDark ? 0.16 : 0.10)
        : c.surfaceSunk;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: SkilientRadii.tagBorder,
        border: Border.all(color: fg.withValues(alpha: 0.32)),
      ),
      child: Text(
        isOpen ? 'Open' : 'Closed',
        style: SkilientTypography.mono(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

/// Bento card for one of the 4 Openings categories on `OpeningsTabScreen`.
class OpeningsCategoryBentoCard extends StatelessWidget {
  const OpeningsCategoryBentoCard({
    super.key,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.count,
    required this.subtitle,
    this.latestTitle,
    this.isNew = false,
    this.selected = false,
    required this.onTap,
    this.secondaryLabel,
    this.onSecondaryTap,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final int count;
  final String subtitle;
  final String? latestTitle;
  final bool isNew;
  final bool selected;
  final VoidCallback onTap;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return SkilientCard(
      onTap: onTap,
      radius: SkilientRadii.tile,
      variant: selected
          ? SkilientCardVariant.elevated
          : SkilientCardVariant.glass,
      borderColor: selected ? c.selectedBorder : null,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: c.isDark ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(icon, size: 19, color: accentColor),
              ),
              const Spacer(),
              if (isNew)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: c.signalWash,
                    borderRadius: SkilientRadii.pillBorder,
                    border: Border.all(
                      color: c.signal.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    'NEW',
                    style: SkilientTypography.mono(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: c.signalInk,
                    ),
                  ),
                )
              else
                Text(
                  '$count',
                  style: SkilientTypography.mono(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: context.sklText.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            latestTitle != null && latestTitle!.isNotEmpty
                ? latestTitle!
                : subtitle,
            style: context.sklText.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '$count open',
                style: SkilientTypography.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: c.muted,
                ),
              ),
              const Spacer(),
              if (secondaryLabel != null && onSecondaryTap != null)
                GestureDetector(
                  onTap: onSecondaryTap,
                  child: Text(
                    secondaryLabel!,
                    style: SkilientTypography.ui(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.accentFill,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet displaying the "This Week" campus pulse digest.
class ThisWeekSheet extends StatelessWidget {
  const ThisWeekSheet({
    super.key,
    required this.digest,
    required this.university,
    required this.onNavigate,
  });

  final ThisWeekDigest digest;
  final String university;
  final void Function(String route) onNavigate;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.hairlineStrong,
                    borderRadius: SkilientRadii.pillBorder,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('This week at $university',
                  style: context.sklText.headlineSmall),
              const SizedBox(height: 4),
              Text(
                'Upcoming campus events, new inductions, and newly started ventures.',
                style: context.sklText.bodyMedium?.copyWith(color: c.muted),
              ),
              const SizedBox(height: 18),
              _DigestSection(
                title: 'Upcoming events',
                icon: SkilientIcons.calendar,
                emptyText: 'No society events scheduled in the next 7 days.',
                entries: digest.events,
                onTap: (e) {
                  Navigator.of(context).pop();
                  onNavigate(
                    mapOpeningHrefToMobileRoute(
                      e.href,
                      category: OpeningCategoryKey.events,
                      id: e.id,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _DigestSection(
                title: 'New inductions',
                icon: SkilientIcons.people,
                emptyText: 'No society opened inductions this week.',
                entries: digest.inductions,
                onTap: (e) {
                  Navigator.of(context).pop();
                  onNavigate(
                    mapOpeningHrefToMobileRoute(
                      e.href,
                      category: OpeningCategoryKey.inductions,
                      id: e.id,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _DigestSection(
                title: 'Newly started ventures',
                icon: SkilientIcons.ventures,
                emptyText: 'No new ventures launched this week.',
                entries: digest.ventures,
                onTap: (e) {
                  Navigator.of(context).pop();
                  onNavigate(
                    mapOpeningHrefToMobileRoute(
                      e.href,
                      category: OpeningCategoryKey.ventureRoles,
                      id: e.id,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DigestSection extends StatelessWidget {
  const _DigestSection({
    required this.title,
    required this.icon,
    required this.emptyText,
    required this.entries,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final String emptyText;
  final List<ThisWeekEntry> entries;
  final void Function(ThisWeekEntry entry) onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 17, color: c.signal),
            const SizedBox(width: 8),
            Text(title, style: context.sklText.titleMedium),
          ],
        ),
        const SizedBox(height: 8),
        if (entries.isEmpty)
          Text(emptyText, style: context.sklText.bodySmall)
        else
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SkilientCard(
                radius: SkilientRadii.well,
                variant: SkilientCardVariant.subtle,
                padding: const EdgeInsets.all(12),
                onTap: () => onTap(entry),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.title, style: context.sklText.titleSmall),
                    if (entry.host.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(entry.host, style: context.sklText.bodySmall),
                    ],
                    if (entry.when.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        formatShortDate(entry.when),
                        style: SkilientTypography.mono(
                          fontSize: 11,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
