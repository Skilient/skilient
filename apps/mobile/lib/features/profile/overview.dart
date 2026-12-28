import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/onboarding/onboarding_options.dart' show lookingForOptions;
import 'package:skilient/features/post/links.dart';
import 'package:skilient/features/post/widgets/face.dart';
import 'package:skilient/features/post/widgets/post_menu.dart' show firstName;
import 'package:skilient/features/profile/profile_options.dart';
import 'package:skilient/features/profile/profile_state.dart';
import 'package:skilient/features/profile/skills.dart';
import 'package:skilient/features/profile/widgets.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart' show SetRecordDisplayRequest;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show GetProfileResponse_Full;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' show HideEndorsementRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/linked_text.dart';
import 'package:skilient/shared/time.dart';

/// The Overview tab (apps/web/app/(app)/profile/[username]/page.tsx): who they are, their strongest skills, and what
/// others say and sign for them.
class OverviewTab extends ConsumerWidget {
  const OverviewTab({super.key, required this.profile});

  final GetProfileResponse_Full profile;

  static const _topSkills = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = profile;
    final of = (userId: p.userId, isOwner: p.isOwner);
    final skills = ref.watch(profileSkillsProvider(of));
    final endorsements = ref.watch(endorsementsProvider(p.userId));
    final credentials = ref.watch(profileCredentialsProvider(p.userId));
    final highlights = ref.watch(recordHighlightsProvider(p.userId)).value ?? const <RecordHighlight>[];
    final parts = [skills, endorsements, credentials];
    final text = context.skText;

    if (parts.where((v) => v.hasError && !v.hasValue).firstOrNull case final failed?) {
      return SkError(
        error: failed.error!,
        onRetry: () => ref
          ..invalidate(profileSkillsProvider(of))
          ..invalidate(endorsementsProvider(p.userId))
          ..invalidate(profileCredentialsProvider(p.userId)),
      );
    }
    final bio = p.bio.isEmpty ? null : ProfileSection(title: 'About', child: LinkedText(p.bio));
    if (parts.any((v) => !v.hasValue)) {
      return Column(
        children: [
          ?bio,
          Semantics(
            label: 'Loading',
            liveRegion: true,
            child: Column(
              children: [
                for (final height in const [130.0, 180.0])
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: SkSkeleton(height: height, radius: SkRadii.card),
                  ),
              ],
            ),
          ),
        ],
      );
    }

    final allSkills = skills.requireValue.skills;
    final groups = endorsements.requireValue, certificates = credentials.requireValue;
    final openTo = [
      for (final MapEntry(key: value, value: label) in lookingForOptions.entries)
        if (p.lookingFor.contains(value)) label,
    ];
    final studies = {if (p.programme.isNotEmpty) 'Programme': p.programme, if (p.campus.isNotEmpty) 'Campus': p.campus};
    if (bio == null && studies.isEmpty && openTo.isEmpty && allSkills.isEmpty && groups.isEmpty && certificates.isEmpty && highlights.isEmpty) {
      return SkEmpty(
        icon: Ph.user,
        title: p.isOwner ? 'Tell people about yourself' : 'Nothing here yet',
        description: p.isOwner ? 'Add a one-line intro and your programme from Edit profile.' : "${p.fullName} hasn't added an intro yet.",
        actionLabel: p.isOwner ? 'Edit profile' : null,
        onAction: p.isOwner ? () => openPath(context, '/settings/profile') : null,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?bio,
        if (allSkills.isNotEmpty)
          ProfileSection(
            title: 'Top skills',
            child: SkillChips(skills: allSkills.take(_topSkills).toList(), isOwner: p.isOwner, ownerName: firstName(p.fullName)),
          ),
        if (highlights.isNotEmpty)
          ProfileSection(
            title: 'From the Record',
            serif: true,
            child: Column(children: [for (final (i, h) in highlights.indexed) _Highlight(h, first: i == 0)]),
          ),
        if (groups.isNotEmpty)
          ProfileSection(
            title: 'Endorsements',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final group in groups) _EndorsedSkill(group, profile: p)],
            ),
          )
        else if (p.isOwner && allSkills.isNotEmpty)
          ProfileSection(
            title: 'Endorsements',
            child: Text(
              "None yet. Teammates endorse you from a venture's Team tab once it's in progress; two different teammates on a skill make it peer-verified.",
              style: text.bodySm,
            ),
          ),
        if (certificates.isNotEmpty || p.isOwner)
          ProfileSection(
            title: 'Credentials',
            action: p.isOwner ? (certificates.isEmpty ? 'Add a credential' : 'Manage') : null,
            onAction: () => openPath(context, '/me/credentials'),
            child: certificates.isEmpty
                ? Text(
                    'None yet. Signed event certificates from verified hosts appear here automatically, alongside certificates you upload and Skilient approves.',
                    style: text.bodySm,
                  )
                : Column(
                    children: [for (final (i, c) in certificates.indexed) _Credential(c, profile: p, first: i == 0)],
                  ),
          ),
        if (studies.isNotEmpty)
          ProfileSection(
            title: 'Programme and campus',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final MapEntry(key: label, :value) in studies.entries)
                  MergeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: text.caption),
                          Text(value, style: text.body),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (openTo.isNotEmpty)
          ProfileSection(
            title: 'Open to',
            child: Text(openTo.join(', '), style: text.body),
          ),
        if (p.isOwner && visibilityOptions[p.visibility] != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Visible to: ${visibilityOptions[p.visibility]!.label.toLowerCase()}.', style: text.bodySm),
          ),
      ],
    );
  }
}

/// One line of the Record: who signed it, what happened, and the code anyone can check on the website.
class _Highlight extends StatelessWidget {
  const _Highlight(this.entry, {required this.first});

  final RecordHighlight entry;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!first) const Divider(),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Ph.sealCheckFill, size: 24, color: context.sk.verified, semanticLabel: 'Sealed'),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.issuer, style: text.caption),
                  Text(entry.title, style: text.body.copyWith(fontWeight: FontWeight.w600)),
                  if (entry.line.isNotEmpty) Text(entry.line, style: text.bodySm),
                  if (entry.date case final date?) Text(dayLabel(date), style: text.mono),
                  _Verify(code: entry.code, title: entry.title),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Verify extends StatelessWidget {
  const _Verify({required this.code, required this.title});

  final String code, title;

  @override
  Widget build(BuildContext context) =>
      LinkRow(icon: Ph.arrowSquareOut, label: recordCode(code), semanticsLabel: '${recordCode(code)}: verify $title', onTap: () => openPath(context, '/verify/$code'));
}

class _EndorsedSkill extends StatelessWidget {
  const _EndorsedSkill(this.group, {required this.profile});

  final SkillEndorsements group;
  final GetProfileResponse_Full profile;

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        const SizedBox(height: 10),
        MergeSemantics(
          child: Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(group.skill, style: text.body.copyWith(fontWeight: FontWeight.w600)),
              Text('${group.endorsers} ${group.endorsers == 1 ? 'teammate' : 'teammates'}', style: text.bodySm),
              if (group.peerVerified) SkTag('Peer-verified', icon: Ph.sealCheckFill, color: context.sk.textPrimary),
            ],
          ),
        ),
        for (final item in group.items) _EndorsementRow(item, profile: profile),
      ],
    );
  }
}

class _EndorsementRow extends ConsumerStatefulWidget {
  const _EndorsementRow(this.item, {required this.profile});

  final Endorsement item;
  final GetProfileResponse_Full profile;

  @override
  ConsumerState<_EndorsementRow> createState() => _EndorsementRowState();
}

class _EndorsementRowState extends ConsumerState<_EndorsementRow> {
  bool _busy = false;

  /// A hidden endorsement stops counting, and others stop seeing it.
  Future<void> _hide(bool hidden) async {
    setState(() => _busy = true);
    try {
      await ref
          .read(apiClientProvider)
          .work
          .hideEndorsement(
            HideEndorsementRequest(endorsementId: widget.item.row.id, hidden: hidden),
            headers: UserAction().headers,
          );
      ref.invalidate(endorsementsProvider(widget.profile.userId));
    } catch (error) {
      if (mounted) showSkFailure(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.item;
    final text = context.skText;
    final when = parseTime(e.row.createdAt);
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: MergeSemantics(
              child: InkWell(
                onTap: e.username.isEmpty ? null : () => openPath(context, '/profile/${e.username}'),
                borderRadius: BorderRadius.circular(SkRadii.sm),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Face(name: e.name, url: e.avatarUrl, size: 32),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.name, style: text.label.copyWith(fontSize: 14)),
                            Text([if (e.row.ventureTitle.isNotEmpty) 'on ${e.row.ventureTitle}', if (when != null) dayLabel(when)].join(' · '), style: text.caption),
                            if (e.row.note.isNotEmpty) Text(e.row.note, style: text.bodySm.copyWith(color: context.sk.textPrimary)),
                            if (e.row.hasEvidence) Text('Tied to a contribution', style: text.caption),
                            if (e.row.hidden) Text('Hidden from others', style: text.caption),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (widget.profile.isOwner)
            TextButton(
              onPressed: _busy ? null : () => _hide(!e.row.hidden),
              child: Text(e.row.hidden ? 'Show' : 'Hide', semanticsLabel: "${e.row.hidden ? 'Show' : 'Hide'} ${e.name}'s endorsement"),
            ),
        ],
      ),
    );
  }
}

class _Credential extends ConsumerStatefulWidget {
  const _Credential(this.credential, {required this.profile, required this.first});

  final ProfileCredential credential;
  final GetProfileResponse_Full profile;
  final bool first;

  @override
  ConsumerState<_Credential> createState() => _CredentialState();
}

class _CredentialState extends ConsumerState<_Credential> {
  bool _busy = false;

  /// Off the profile only: it stays on the Record.
  Future<void> _hide() async {
    setState(() => _busy = true);
    try {
      await ref.read(apiClientProvider).credentials.setRecordDisplay(SetRecordDisplayRequest(entryId: widget.credential.entryId, hidden: true), headers: UserAction().headers);
      ref.invalidate(profileCredentialsProvider(widget.profile.userId));
    } catch (error) {
      if (mounted) showSkFailure(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.credential;
    final text = context.skText;
    final url = Uri.tryParse(c.verifyUrl);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.first) const Divider(),
        const SizedBox(height: 8),
        Text(c.title, style: text.body.copyWith(fontWeight: FontWeight.w600)),
        Text([c.issuer, if (c.issued != null) 'issued ${dayLabel(c.issued!)}', if (c.expires != null) 'valid until ${dayLabel(c.expires!)}'].join(' · '), style: text.bodySm),
        if (c.line.isNotEmpty) Text(c.line, style: text.caption),
        if (c.signed || c.recognised)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SkTag(c.signed ? 'Verified' : 'Recognised issuer', icon: Ph.sealCheckFill, color: context.sk.textPrimary),
            ),
          ),
        if (c.signed)
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _Verify(code: c.code, title: c.title),
              if (widget.profile.isOwner && c.entryId.isNotEmpty)
                TextButton(
                  onPressed: _busy ? null : _hide,
                  child: Text('Hide from profile', semanticsLabel: 'Hide ${c.title} from profile'),
                ),
            ],
          )
        else if (c.verifyUrl.isNotEmpty && url != null)
          LinkRow(icon: Ph.arrowSquareOut, label: "Issuer's verification page", onTap: () => openAddress(context, ref, url))
        else
          const SizedBox(height: 8),
      ],
    );
  }
}
