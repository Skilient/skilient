import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/profile_controllers.dart';
import '../data/profile_models.dart';
import '../data/profile_repository.dart';

/// University-gated student profile screen at `/u/:username`.
class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key, required this.username});

  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(studentProfileControllerProvider(username));
    final controller =
        ref.read(studentProfileControllerProvider(username).notifier);
    final repo = ref.watch(profileRepositoryProvider);
    final data = state.data;

    return Scaffold(
      appBar: AppBar(
        title: Text('@$username'),
        actions: [
          if (data != null &&
              data.accessState != ProfileAccessState.notFound &&
              !data.isOwner)
            PopupMenuButton<String>(
              onSelected: (choice) =>
                  _handleMoreMenu(context, ref, controller, data, choice),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'mute', child: Text('Mute user')),
                PopupMenuItem(value: 'block', child: Text('Block user')),
                PopupMenuItem(value: 'report', child: Text('Report profile')),
              ],
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: _buildBody(context, ref, state, controller, repo),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    StudentProfileState state,
    StudentProfileController controller,
    ProfileRepository repo,
  ) {
    if (state.loading && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SkeletonLoader(height: 140, radius: SkilientRadii.card),
          SizedBox(height: 16),
          SkeletonLoader(height: 90, radius: SkilientRadii.card),
          SizedBox(height: 16),
          SkeletonLoader(height: 120, radius: SkilientRadii.card),
        ],
      );
    }

    if (state.error != null && state.data == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RefusalBanner(
            message: state.error!,
            onRetry: controller.load,
          ),
        ],
      );
    }

    final data = state.data;
    if (data == null || data.accessState == ProfileAccessState.notFound) {
      return const EmptyStateView(
        icon: SkilientIcons.profile,
        title: 'Profile unavailable',
        body: 'This student profile could not be found or is not accessible.',
      );
    }

    if (data.accessState == ProfileAccessState.restrictedCard) {
      return _RestrictedProfileCard(
        data: data,
        busy: state.busy,
        error: state.error,
        onSendFriend: controller.sendFriendRequest,
        onAcceptFriend: () => controller.respondFriendRequest(accept: true),
        onCancelFriend: controller.cancelFriendRequest,
      );
    }

    final c = context.skl;
    final tier = SkilientTier.tryParse(data.tier);
    final avatarUrl = repo.resolveAvatarUrl(data.avatarPath);
    final metaParts = <String>[
      if (data.universityName.isNotEmpty) data.universityName,
      if (data.department.isNotEmpty) data.department,
      if (data.programme.isNotEmpty) data.programme,
      if (data.graduationYear > 0) 'Class of ${data.graduationYear}',
      if (data.campus.isNotEmpty) data.campus,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (state.error != null) ...[
          RefusalBanner(message: state.error!),
          const SizedBox(height: 12),
        ],

        // Header card
        SkilientCard(
          variant: SkilientCardVariant.elevated,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkilientAvatar(
                    name: data.fullName,
                    imageUrl: avatarUrl,
                    tier: tier,
                    size: 68,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                data.fullName,
                                style: context.sklText.headlineSmall,
                              ),
                            ),
                            if (tier != null) ...[
                              const SizedBox(width: 8),
                              TierBadge(tier: tier, compact: true),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${data.username}',
                          style: SkilientTypography.mono(
                            fontSize: 12.5,
                            color: c.muted,
                          ),
                        ),
                        if (metaParts.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            metaParts.join(' · '),
                            style: context.sklText.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (data.bio.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(data.bio, style: context.sklText.bodyMedium),
              ],
              if (data.githubLogin.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(SkilientIcons.link, size: 15, color: c.muted),
                    const SizedBox(width: 6),
                    Text(
                      'github.com/${data.githubLogin}',
                      style: SkilientTypography.mono(
                        fontSize: 12,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
              ],
              if (data.lookingFor.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final item in data.lookingFor)
                      SkilientPill(label: item.replaceAll('_', ' ')),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              _ProfileActionBar(
                data: data,
                busy: state.busy,
                onEditProfile: () => _openEditProfileSheet(
                  context,
                  controller,
                  data,
                ),
                onSendFriend: controller.sendFriendRequest,
                onAcceptFriend: () =>
                    controller.respondFriendRequest(accept: true),
                onDeclineFriend: () =>
                    controller.respondFriendRequest(accept: false),
                onCancelFriend: controller.cancelFriendRequest,
                onUnfriend: controller.unfriend,
                onMessage: () async {
                  final threadId = await controller.openDm();
                  if (threadId != null && context.mounted) {
                    context.push('/chat/$threadId');
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Verified Skills
        if (data.skills.isNotEmpty) ...[
          _ProfileSectionCard(
            title: 'Verified Skills',
            trailing: data.isOwner
                ? TextButton(
                    onPressed: () => context.push('/skills'),
                    child: const Text('Manage'),
                  )
                : null,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final skill in data.skills)
                  SkillChip(
                    label: skill.label,
                    level: skill.level,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Pinned Record Highlights
        if (data.highlights.isNotEmpty) ...[
          _ProfileSectionCard(
            title: 'The Record Highlights',
            trailing: data.isOwner
                ? TextButton(
                    onPressed: () => context.push('/record'),
                    child: const Text('View all'),
                  )
                : null,
            child: Column(
              children: [
                for (int i = 0; i < data.highlights.length; i++) ...[
                  if (i > 0) Divider(height: 20, color: c.hairline),
                  _RecordHighlightRow(
                    entry: data.highlights[i],
                    onVerify: data.highlights[i].code.isNotEmpty
                        ? () => context.push('/verify/${data.highlights[i].code}')
                        : null,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Ventures
        if (data.ventures.isNotEmpty) ...[
          _ProfileSectionCard(
            title: 'Ventures',
            child: Column(
              children: [
                for (int i = 0; i < data.ventures.length; i++) ...[
                  if (i > 0) Divider(height: 18, color: c.hairline),
                  InkWell(
                    onTap: () => context.push('/ventures/${data.ventures[i].id}'),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data.ventures[i].title,
                                style: context.sklText.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${data.ventures[i].teamRole} · ${data.ventures[i].status.replaceAll('_', ' ')}',
                                style: context.sklText.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: c.muted),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Signed Event Certificates & Approved Credentials
        if (data.certificates.isNotEmpty || data.credentials.isNotEmpty) ...[
          _ProfileSectionCard(
            title: 'Credentials & Certificates',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final cert in data.certificates) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cert.title, style: context.sklText.titleMedium),
                            Text(
                              '${cert.issuerName} · ${formatCompactDate(cert.occurredOn)}',
                              style: context.sklText.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: cert.code.isNotEmpty
                            ? () => context.push('/verify/${cert.code}')
                            : null,
                        child: const VerifiedChip(label: 'Sealed', compact: true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                for (final cred in data.credentials) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cred.title, style: context.sklText.titleMedium),
                            Text(
                              cred.issuer,
                              style: context.sklText.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (cred.isApproved)
                        const VerifiedChip(label: 'Verified', compact: true),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Teammate Endorsements
        if (data.endorsements.isNotEmpty) ...[
          _ProfileSectionCard(
            title: 'Peer Endorsements',
            child: Column(
              children: [
                for (int i = 0; i < data.endorsements.length; i++) ...[
                  if (i > 0) Divider(height: 18, color: c.hairline),
                  _EndorsementRow(item: data.endorsements[i]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _handleMoreMenu(
    BuildContext context,
    WidgetRef ref,
    StudentProfileController controller,
    ProfileViewData data,
    String choice,
  ) async {
    if (choice == 'mute') {
      final ok = await controller.muteUser();
      if (ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Muted @${data.username}.')),
        );
      }
    } else if (choice == 'block') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Block user'),
          content: Text(
            'Block @${data.username}? Any friendship or pending request will end.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            SkilientButton(
              label: 'Block',
              variant: SkilientButtonVariant.signal,
              size: SkilientButtonSize.compact,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        final ok = await controller.blockUser();
        if (ok && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Blocked @${data.username}.')),
          );
        }
      }
    } else if (choice == 'report') {
      final reported = await ReportSheet.show(
        context,
        targetType: 'profile',
        targetId: data.userId,
      );
      if (reported == true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report submitted.')),
        );
      }
    }
  }

  Future<void> _openEditProfileSheet(
    BuildContext context,
    StudentProfileController controller,
    ProfileViewData data,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _EditProfileSheet(
        data: data,
        onSave: controller.saveProfileEdits,
        onUploadAvatar: controller.updateAvatar,
      ),
    );
  }
}

class _RestrictedProfileCard extends StatelessWidget {
  const _RestrictedProfileCard({
    required this.data,
    required this.busy,
    this.error,
    required this.onSendFriend,
    required this.onAcceptFriend,
    required this.onCancelFriend,
  });

  final ProfileViewData data;
  final bool busy;
  final String? error;
  final VoidCallback onSendFriend;
  final VoidCallback onAcceptFriend;
  final VoidCallback onCancelFriend;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final tier = SkilientTier.tryParse(data.tier);
    final reasonText = data.visibility == 'friends'
        ? 'This profile is visible to friends only.'
        : 'This profile is visible to students at the same university.';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (error != null) ...[
          RefusalBanner(message: error!),
          const SizedBox(height: 12),
        ],
        SkilientCard(
          variant: SkilientCardVariant.elevated,
          child: Column(
            children: [
              SkilientAvatar(
                name: data.fullName,
                tier: tier,
                size: 64,
              ),
              const SizedBox(height: 12),
              Text(data.fullName, style: context.sklText.headlineSmall),
              const SizedBox(height: 4),
              Text(
                '@${data.username}',
                style: SkilientTypography.mono(fontSize: 12.5, color: c.muted),
              ),
              if (data.department.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  data.graduationYear > 0
                      ? '${data.department} · Class of ${data.graduationYear}'
                      : data.department,
                  style: context.sklText.bodySmall,
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.surfaceSunk,
                  borderRadius: SkilientRadii.wellBorder,
                ),
                child: Row(
                  children: [
                    Icon(SkilientIcons.lock, size: 18, color: c.muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(reasonText, style: context.sklText.bodySmall),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (data.friendshipState == 'none')
                SkilientButton(
                  label: 'Add friend',
                  loading: busy,
                  expand: true,
                  onPressed: onSendFriend,
                )
              else if (data.friendshipState == 'sent')
                SkilientButton(
                  label: 'Cancel request',
                  variant: SkilientButtonVariant.secondary,
                  loading: busy,
                  expand: true,
                  onPressed: onCancelFriend,
                )
              else if (data.friendshipState == 'received')
                SkilientButton(
                  label: 'Accept friend request',
                  loading: busy,
                  expand: true,
                  onPressed: onAcceptFriend,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileActionBar extends StatelessWidget {
  const _ProfileActionBar({
    required this.data,
    required this.busy,
    required this.onEditProfile,
    required this.onSendFriend,
    required this.onAcceptFriend,
    required this.onDeclineFriend,
    required this.onCancelFriend,
    required this.onUnfriend,
    required this.onMessage,
  });

  final ProfileViewData data;
  final bool busy;
  final VoidCallback onEditProfile;
  final VoidCallback onSendFriend;
  final VoidCallback onAcceptFriend;
  final VoidCallback onDeclineFriend;
  final VoidCallback onCancelFriend;
  final VoidCallback onUnfriend;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    if (data.isOwner) {
      return SkilientButton(
        label: 'Edit profile',
        variant: SkilientButtonVariant.secondary,
        icon: Icons.edit_outlined,
        expand: true,
        onPressed: onEditProfile,
      );
    }

    switch (data.friendshipState) {
      case 'friends':
        return Row(
          children: [
            Expanded(
              child: SkilientButton(
                label: 'Message',
                icon: SkilientIcons.chat,
                loading: busy,
                onPressed: onMessage,
              ),
            ),
            const SizedBox(width: 10),
            SkilientButton(
              label: 'Unfriend',
              variant: SkilientButtonVariant.secondary,
              onPressed: busy ? null : onUnfriend,
            ),
          ],
        );
      case 'sent':
        return Row(
          children: [
            Expanded(
              child: SkilientButton(
                label: 'Cancel request',
                variant: SkilientButtonVariant.secondary,
                loading: busy,
                onPressed: onCancelFriend,
              ),
            ),
            const SizedBox(width: 10),
            SkilientButton(
              label: 'Message',
              icon: SkilientIcons.chat,
              onPressed: busy ? null : onMessage,
            ),
          ],
        );
      case 'received':
        return Row(
          children: [
            Expanded(
              child: SkilientButton(
                label: 'Accept',
                loading: busy,
                onPressed: onAcceptFriend,
              ),
            ),
            const SizedBox(width: 10),
            SkilientButton(
              label: 'Decline',
              variant: SkilientButtonVariant.secondary,
              onPressed: busy ? null : onDeclineFriend,
            ),
          ],
        );
      default:
        return Row(
          children: [
            Expanded(
              child: SkilientButton(
                label: 'Add friend',
                icon: SkilientIcons.add,
                loading: busy,
                onPressed: onSendFriend,
              ),
            ),
            const SizedBox(width: 10),
            SkilientButton(
              label: 'Message',
              variant: SkilientButtonVariant.secondary,
              icon: SkilientIcons.chat,
              onPressed: busy ? null : onMessage,
            ),
          ],
        );
    }
  }
}

class _ProfileSectionCard extends StatelessWidget {
  const _ProfileSectionCard({
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SkilientCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: context.sklText.titleMedium),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _RecordHighlightRow extends StatelessWidget {
  const _RecordHighlightRow({required this.entry, this.onVerify});
  final ProofRecordEntry entry;
  final VoidCallback? onVerify;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onVerify,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, style: context.sklText.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${entry.issuerName} · ${formatCompactDate(entry.occurredOn)}',
                  style: context.sklText.bodySmall,
                ),
                if (entry.line.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(entry.line, style: context.sklText.bodySmall),
                ],
              ],
            ),
          ),
          if (entry.code.isNotEmpty) ...[
            const SizedBox(width: 8),
            VerifiedChip(label: entry.code, compact: true),
          ],
        ],
      ),
    );
  }
}

class _EndorsementRow extends StatelessWidget {
  const _EndorsementRow({required this.item});
  final ProfileEndorsementItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.skillName.isNotEmpty ? item.skillName : item.skillId,
                style: context.sklText.titleMedium,
              ),
            ),
            if (item.hasEvidence)
              const VerifiedChip(label: 'With proof', compact: true),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          'From ${item.endorserName.isNotEmpty ? item.endorserName : 'a teammate'}'
          '${item.ventureTitle.isNotEmpty ? ' · ${item.ventureTitle}' : ''}',
          style: context.sklText.bodySmall,
        ),
        if (item.note.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(item.note, style: context.sklText.bodyMedium),
        ],
      ],
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.data,
    required this.onSave,
    required this.onUploadAvatar,
  });

  final ProfileViewData data;
  final Future<bool> Function({
    String? fullName,
    String? bio,
    String? department,
    String? programme,
    String? campus,
    int? graduationYear,
    List<String>? lookingFor,
  }) onSave;
  final Future<bool> Function(Uint8List bytes) onUploadAvatar;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameCtrl =
      TextEditingController(text: widget.data.fullName);
  late final TextEditingController _bioCtrl =
      TextEditingController(text: widget.data.bio);
  late final TextEditingController _deptCtrl =
      TextEditingController(text: widget.data.department);
  late final TextEditingController _progCtrl =
      TextEditingController(text: widget.data.programme);
  late final TextEditingController _campusCtrl =
      TextEditingController(text: widget.data.campus);
  late final TextEditingController _yearCtrl = TextEditingController(
    text: widget.data.graduationYear > 0
        ? '${widget.data.graduationYear}'
        : '',
  );

  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    _deptCtrl.dispose();
    _progCtrl.dispose();
    _campusCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() => _saving = true);
    await widget.onUploadAvatar(bytes);
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final ok = await widget.onSave(
      fullName: _nameCtrl.text.trim(),
      bio: _bioCtrl.text.trim(),
      department: _deptCtrl.text.trim(),
      programme: _progCtrl.text.trim(),
      campus: _campusCtrl.text.trim(),
      graduationYear: int.tryParse(_yearCtrl.text.trim()),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + inset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Edit profile', style: context.sklText.headlineSmall),
          const SizedBox(height: 14),
          SkilientButton(
            label: 'Change profile photo',
            variant: SkilientButtonVariant.secondary,
            icon: Icons.photo_camera_outlined,
            onPressed: _saving ? null : _pickPhoto,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bioCtrl,
            maxLines: 3,
            maxLength: 300,
            decoration: const InputDecoration(labelText: 'Bio'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _deptCtrl,
            decoration: const InputDecoration(labelText: 'Department'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _progCtrl,
            decoration: const InputDecoration(labelText: 'Programme'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _campusCtrl,
                  decoration: const InputDecoration(labelText: 'Campus'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _yearCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Graduation year'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SkilientButton(
            label: 'Save profile',
            loading: _saving,
            expand: true,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
