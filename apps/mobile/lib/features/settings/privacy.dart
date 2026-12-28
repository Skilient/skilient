import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/friends/friends_data.dart';
import 'package:skilient/features/friends/friends_screen.dart' show HiddenPeopleRows;
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show GetMyProfileRequest, GetMyProfileResponse, SetLeaderboardOptOutRequest, UpdateProfileRequest;
import 'package:skilient/providers.dart';

/// The person's own profile: where the privacy and chat settings are kept.
final myProfileProvider = FutureProvider.autoDispose<GetMyProfileResponse>((ref) => ref.watch(apiClientProvider).people.getMyProfile(GetMyProfileRequest()));

/// /settings/privacy: who sees this person, leaderboards, and who is blocked or muted.
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.read(apiClientProvider).people;
    final recruiters = ref.watch(appConfigProvider)?.recruiterPortal ?? false;
    return ListPage(
      title: 'Privacy',
      onRefresh: () {
        ref
          ..invalidate(myProfileProvider)
          ..invalidate(hiddenPeopleProvider);
        return settled(ref.read(myProfileProvider.future));
      },
      children: [
        SkAsync(
          value: ref.watch(myProfileProvider),
          onRetry: () => ref.invalidate(myProfileProvider),
          loading: (_) => const BlocksLoading([260, 140]),
          builder: (context, me) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Heading('Who sees your profile', top: 0),
              SkCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SavedChoice<String>(
                  value: const {'global', 'friends'}.contains(me.visibility) ? me.visibility : 'university',
                  options: const [
                    (value: 'university', title: 'My university', subtitle: 'Signed-in students and staff at your university, and your friends anywhere, see your full profile.'),
                    (value: 'global', title: 'Everyone on Skilient', subtitle: 'Every signed-in Skilient user sees your full profile. Never public on the web.'),
                    (value: 'friends', title: 'Friends only', subtitle: 'Only your friends see your full profile.'),
                  ],
                  save: (visibility, action) async {
                    await people.updateProfile(UpdateProfileRequest(visibility: visibility), headers: action.headers);
                    ref.invalidate(myProfileProvider);
                  },
                ),
              ),
              const Heading('Leaderboards'),
              SkCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SavedSwitch(
                  title: 'Show me on leaderboards',
                  subtitle:
                      'Boards show your rank, tier and weekly change, never your points. If you turn this off you leave every board; your tier still shows on your profile, and your score keeps counting.',
                  value: !me.leaderboardOptOut,
                  save: (on, action) async {
                    await people.setLeaderboardOptOut(SetLeaderboardOptOutRequest(out: !on), headers: action.headers);
                    ref.invalidate(myProfileProvider);
                  },
                ),
              ),
            ],
          ),
        ),
        const Heading('Blocked people'),
        SkAsync(
          value: ref.watch(hiddenPeopleProvider),
          onRetry: () => ref.invalidate(hiddenPeopleProvider),
          loading: (_) => const BlocksLoading([64]),
          builder: (context, hidden) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hidden.blocked.isEmpty) Text("You haven't blocked anyone. Blocking someone hides you from each other everywhere.", style: context.skText.bodySm),
              HiddenPeopleRows(hidden),
            ],
          ),
        ),
        const Heading('Your CV and Record'),
        RowsCard(
          children: [
            OpenRow(icon: Ph.fileText, title: 'CV share links', onTap: () => context.push('/me/cv')),
            OpenRow(icon: Ph.seal, title: 'What your Record shows', onTap: () => context.push('/me/record')),
            if (recruiters) const OpenRow(icon: Ph.briefcase, title: 'What recruiters see', web: '/settings/privacy'),
            const OpenRow(icon: Ph.scales, title: 'Account standing and appeals', web: '/appeals'),
          ],
        ),
      ],
    );
  }
}
