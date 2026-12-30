import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/me/score_data.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/me/shared/phone_data.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show GetShellRequest, GetShellResponse_Me;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/badges.dart';
import 'package:skilient/shared/top_bar.dart';

/// The person's own name, photo and university.
final meProvider = FutureProvider.autoDispose<GetShellResponse_Me>((ref) async => (await ref.watch(apiClientProvider).people.getShell(GetShellRequest())).me);

/// The Me tab (web's /me): who you are here, and the way to everything of yours. The rows are there with no
/// connection too, because tickets are.
class MeScreen extends ConsumerStatefulWidget {
  const MeScreen({super.key});

  @override
  ConsumerState<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends ConsumerState<MeScreen> {
  @override
  void initState() {
    super.initState();
    // So that what is kept on the phone goes when the session ends, whichever way it does.
    ref.read(personalDataProvider);
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(meProvider);
    final username = me.value?.username ?? '';
    return Scaffold(
      appBar: const TabBarTop(title: 'Me'),
      body: PullList(
        onRefresh: () {
          ref
            ..invalidate(meProvider)
            ..invalidate(scoreProvider);
          return settled(ref.read(meProvider.future));
        },
        children: [
          SkAsync(value: me, onRetry: () => ref.invalidate(meProvider), loading: (_) => const BlocksLoading([190]), builder: (context, me) => _Card(me)),
          const SizedBox(height: 16),
          RowsCard(
            children: [
              if (username.isNotEmpty) OpenRow(icon: Ph.identificationCard, title: 'Profile', subtitle: 'How others see you', onTap: () => context.push('/profile/$username')),
              OpenRow(icon: Ph.sparkle, title: 'Skills', subtitle: 'Your levels and the evidence behind them', onTap: () => context.push('/me/skills')),
              OpenRow(icon: Ph.seal, title: 'Record', subtitle: 'What societies and Skilient signed for you', onTap: () => context.push('/me/record')),
              OpenRow(icon: Ph.chartLineUp, title: 'Score', subtitle: 'Where your points come from', onTap: () => context.push('/me/score')),
              OpenRow(icon: Ph.fileText, title: 'Verified CV', subtitle: 'Your signed CV and its share links', onTap: () => context.push('/me/cv')),
            ],
          ),
          const SizedBox(height: 16),
          RowsCard(
            children: [
              OpenRow(icon: Ph.ticket, title: 'Tickets', subtitle: 'Also without a connection', onTap: () => context.push('/me/tickets')),
              OpenRow(
                icon: Ph.usersThree,
                title: 'Friends',
                subtitle: 'Friends, requests and blocks',
                badge: ref.watch(navBadgesProvider.select((b) => b.friends)),
                onTap: () => context.push('/friends'),
              ),
              OpenRow(icon: Ph.trophy, title: 'Leaderboard', onTap: () => context.push('/leaderboard')),
              OpenRow(icon: Ph.gearSix, title: 'Settings', subtitle: 'Account, privacy and notifications', onTap: () => context.push('/settings')),
            ],
          ),
          const Heading('On skilient.com'),
          const RowsCard(
            children: [
              OpenRow(icon: Ph.rocketLaunch, title: 'Ventures', web: '/ventures'),
              OpenRow(icon: Ph.briefcase, title: 'Openings', web: '/openings'),
              OpenRow(icon: Ph.buildings, title: 'Societies', web: '/societies'),
              OpenRow(icon: Ph.lightbulb, title: 'Project ideas', web: '/ideas'),
              OpenRow(icon: Ph.githubLogo, title: 'GitHub', web: '/settings/github'),
              OpenRow(icon: Ph.certificate, title: 'Credentials', web: '/me/credentials'),
              OpenRow(icon: Ph.chatCircleText, title: 'Feedback', web: '/feedback?from=/me'),
            ],
          ),
          const SizedBox(height: 20),
          const SignOutButton(),
        ],
      ),
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card(this.me);

  final GetShellResponse_Me me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    // The card is worth showing without the score.
    final score = ref.watch(scoreProvider).value;
    return SkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SkAvatar(name: me.fullName, imageUrl: ref.watch(appConfigProvider)?.imageUrl('avatars', me.avatarPath), size: 64, decorative: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(header: true, child: Text(me.fullName, style: text.h2)),
                    Text([if (me.username.isNotEmpty) '@${me.username}', if (me.universityName.isNotEmpty) me.universityName].join(' · '), style: text.bodySm),
                    if (score?.tier case final tier?) Padding(padding: const EdgeInsets.only(top: 6), child: TierBadge(tier)),
                  ],
                ),
              ),
            ],
          ),
          if (score != null && score.scored) ...[
            const SizedBox(height: 14),
            TilePair(
              StatTile(
                label: 'Score',
                value: grouped(score.total),
                hint: score.heldTotal != null ? 'under review' : (score.updatedLabel.isEmpty ? null : 'updated ${score.updatedLabel}'),
              ),
              StatTile(
                label: 'Next tier',
                value: score.nextTier == null ? 'Top' : tierLabel(score.nextTier),
                hint: score.nextTier == null ? 'nothing left to climb' : '${score.needs.length} to go',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Signs out of this phone. Tickets and searches kept on it go first, so that they are gone even if the rest is cut
/// short.
class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ActButton(
    label: 'Sign out',
    icon: Ph.signOut,
    expand: true,
    run: (_) async {
      final auth = ref.read(authRepositoryProvider);
      await ref.read(personalDataProvider).forget();
      await auth.signOut();
    },
  );
}
