import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/push/push_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/gen/skilient/notify/v1/notify.pb.dart';
import 'package:skilient/providers.dart';

/// Whether this phone shows pushes. Asked again when the person comes back from Android's own settings.
final phonePushProvider = FutureProvider.autoDispose<PushPermission>((ref) => ref.watch(pushClientProvider).permission());

final emailSettingsProvider = FutureProvider.autoDispose<List<MySettingsResponse_Category>>((ref) async {
  final config = ref.watch(appConfigProvider);
  final categories = (await ref.watch(apiClientProvider).notify.mySettings(MySettingsRequest())).categories;
  return [
    for (final c in categories)
      if (_shown(c.category, config)) c,
  ];
});

final pushSettingsProvider = FutureProvider.autoDispose<List<MyPushSettingsResponse_Category>>((ref) async {
  final config = ref.watch(appConfigProvider);
  final categories = (await ref.watch(apiClientProvider).notify.myPushSettings(MyPushSettingsRequest())).categories;
  return [
    for (final c in categories)
      if (_shown(c.category, config)) c,
  ];
});

/// A category that belongs to a portal waits for it to open (web's `isNotificationCategoryVisible`).
bool _shown(String category, AppConfig? config) => switch (category) {
  'contact_requests' || 'job_updates' || 'recruiting' => config?.recruiterPortal ?? false,
  'university' => config?.universityPortal ?? false,
  _ => true,
};

/// /settings/notifications: this phone, what is pushed, and what also goes to the inbox.
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends ConsumerState<NotificationSettingsScreen> {
  late final _lifecycle = AppLifecycleListener(onResume: () => ref.invalidate(phonePushProvider));

  @override
  void initState() {
    super.initState();
    // Made here rather than on first use, which never comes.
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Notifications',
    onRefresh: () {
      ref
        ..invalidate(phonePushProvider)
        ..invalidate(pushSettingsProvider)
        ..invalidate(emailSettingsProvider);
      return settled(ref.read(emailSettingsProvider.future));
    },
    children: [
      const Heading('This phone', top: 0),
      const _Phone(),
      const Heading('What this phone is told about'),
      SkAsync(
        value: ref.watch(pushSettingsProvider),
        onRetry: () => ref.invalidate(pushSettingsProvider),
        loading: (_) => const BlocksLoading([180]),
        builder: (context, categories) => RowsCard(children: [for (final c in categories) _Push(c, key: ValueKey(c.category))]),
      ),
      const Heading('Email'),
      Text("Everything always shows under the bell. Pick what also goes to your inbox: straight away, a daily email when you're away, or off.", style: context.skText.bodySm),
      const SizedBox(height: 10),
      SkAsync(
        value: ref.watch(emailSettingsProvider),
        onRetry: () => ref.invalidate(emailSettingsProvider),
        loading: (_) => const BlocksLoading([110, 110, 110]),
        builder: (context, categories) => RowsCard(children: [for (final c in categories) _Email(c, key: ValueKey(c.category))]),
      ),
    ],
  );
}

class _Phone extends ConsumerWidget {
  const _Phone();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final push = ref.read(pushClientProvider);
    return SkAsync(
      value: ref.watch(phonePushProvider),
      onRetry: () => ref.invalidate(phonePushProvider),
      loading: (_) => const BlocksLoading([76]),
      builder: (context, permission) => switch (permission) {
        PushPermission.unavailable => const Notice("This phone can't receive Skilient's notifications. They still show under the bell, and in your email.", icon: Ph.bellSlash),
        PushPermission.denied => const Notice(
          "Notifications are blocked for Skilient on this phone. Allow them in Android's settings, under Apps, Skilient, Notifications, then come back.",
          icon: Ph.bellSlash,
        ),
        PushPermission.granted || PushPermission.notAsked => SkCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: SavedSwitch(
            title: 'Notifications on this phone',
            subtitle: "For things that can't wait: messages, event reminders and requests",
            value: permission == PushPermission.granted,
            save: (on, _) async {
              if (on) {
                await push.enable();
              } else {
                await push.disable();
              }
              ref.invalidate(phonePushProvider);
              await settled(ref.read(phonePushProvider.future));
            },
          ),
        ),
      },
    );
  }
}

class _Push extends ConsumerWidget {
  const _Push(this.category, {super.key});

  final MyPushSettingsResponse_Category category;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SavedSwitch(
    title: category.label,
    value: category.push,
    save: (on, action) async {
      await ref
          .read(apiClientProvider)
          .notify
          .setPushPref(
            SetPushPrefRequest(category: category.category, on: on),
            headers: action.headers,
          );
      ref.invalidate(pushSettingsProvider);
    },
  );
}

/// How one kind of notice reaches the inbox.
class _Email extends ConsumerWidget {
  const _Email(this.category, {super.key});

  final MySettingsResponse_Category category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = category;
    final text = context.skText;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(c.label, style: text.h4.copyWith(fontSize: 16)),
          Text(c.description, style: text.bodySm),
          // Billing notices are always sent: there is nothing to choose.
          if (c.category != 'billing')
            _EmailChoice(
              category: c,
              save: (channel, action) async {
                await ref
                    .read(apiClientProvider)
                    .notify
                    .setPref(
                      SetPrefRequest(category: c.category, channel: channel),
                      headers: action.headers,
                    );
                ref.invalidate(emailSettingsProvider);
              },
            ),
        ],
      ),
    );
  }
}

class _EmailChoice extends StatelessWidget {
  const _EmailChoice({required this.category, required this.save});

  final MySettingsResponse_Category category;
  final Future<void> Function(EmailChannel channel, UserAction action) save;

  @override
  Widget build(BuildContext context) => SavedPills<EmailChannel>(
    name: category.label,
    value: category.channel == EmailChannel.EMAIL_CHANNEL_UNSPECIFIED ? EmailChannel.EMAIL_CHANNEL_DIGEST : category.channel,
    options: {
      if (category.allowInstant) EmailChannel.EMAIL_CHANNEL_INSTANT_EMAIL: 'Instant email',
      EmailChannel.EMAIL_CHANNEL_DIGEST: 'Daily digest',
      EmailChannel.EMAIL_CHANNEL_OFF: 'Off',
    },
    save: save,
  );
}
