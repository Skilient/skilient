import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/settings/privacy.dart' show myProfileProvider;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show SetChatPrefsRequest, SetReadReceiptsRequest;
import 'package:skilient/providers.dart';

/// /settings/chat: who can message me, active status and read receipts.
class ChatSettingsScreen extends ConsumerWidget {
  const ChatSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.read(apiClientProvider).people;
    final realtime = ref.read(realtimeClientProvider);
    return ListPage(
      title: 'Chat',
      onRefresh: () {
        ref.invalidate(myProfileProvider);
        return settled(ref.read(myProfileProvider.future));
      },
      children: [
        SkAsync(
          value: ref.watch(myProfileProvider),
          onRetry: () => ref.invalidate(myProfileProvider),
          loading: (_) => const BlocksLoading([280, 170]),
          builder: (context, me) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Heading('Who can message me', top: 0),
              Text(
                "People outside your friends land in Message requests: they can send one text message, no images, and can't see if you read it until you accept.",
                style: context.skText.bodySm,
              ),
              const SizedBox(height: 10),
              SkCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SavedChoice<String>(
                  value: const {'everyone', 'friends'}.contains(me.dmPolicy) ? me.dmPolicy : 'university',
                  options: const [
                    (value: 'everyone', title: 'Everyone on Skilient', subtitle: 'Any student on Skilient can send you a message request.'),
                    (
                      value: 'university',
                      title: 'My university',
                      subtitle: 'Students at your university can send a message request. Friends and shared ventures, events and societies can always message you.',
                    ),
                    (value: 'friends', title: 'Friends only', subtitle: 'Only friends and people in a shared venture, event or society can message you.'),
                  ],
                  save: (policy, action) async {
                    await people.setChatPrefs(SetChatPrefsRequest(dmPolicy: policy), headers: action.headers);
                    ref.invalidate(myProfileProvider);
                  },
                ),
              ),
              const SizedBox(height: 20),
              SkCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    SavedSwitch(
                      title: "Show when I'm active",
                      subtitle: "Lets people in your chats see when you're online or recently active. Turn off to stay invisible.",
                      value: me.showActive,
                      save: (on, action) async {
                        await people.setChatPrefs(SetChatPrefsRequest(showActive: on), headers: action.headers);
                        // The open connection was told the old answer.
                        realtime.setPresenceHidden(!on);
                        ref.invalidate(myProfileProvider);
                      },
                    ),
                    const Divider(),
                    SavedSwitch(
                      title: 'Read receipts',
                      subtitle: "In direct messages, show \"Seen\" when someone has read your message. If you turn this off, you won't send them or see anyone else's.",
                      value: me.readReceipts,
                      save: (on, action) async {
                        await people.setReadReceipts(SetReadReceiptsRequest(on: on), headers: action.headers);
                        ref.invalidate(myProfileProvider);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
