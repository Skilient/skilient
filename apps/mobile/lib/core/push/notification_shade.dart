import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:skilient/core/push/push_notice.dart';
import 'package:skilient/core/theme/tokens.g.dart';

/// The phone's notification shade.
abstract interface class NotificationShade {
  /// [onOpen] gets the path of each notification tapped while the app runs.
  Future<void> start({void Function(String path)? onOpen});

  /// Replaces the one with the same tag.
  Future<void> show(PushNotice notice);
  Future<void> clear(String tag);
  Future<void> clearAll();

  /// The path of the notification that started the app.
  Future<String?> launchPath();
}

class LocalNotificationShade implements NotificationShade {
  LocalNotificationShade([FlutterLocalNotificationsPlugin? plugin]) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// The white mark, in android/app/src/main/res/drawable.
  static const _icon = 'ic_notification';

  final FlutterLocalNotificationsPlugin _plugin;

  @override
  Future<void> start({void Function(String path)? onOpen}) async {
    Future<void> init(String icon) => _plugin.initialize(
      settings: InitializationSettings(android: AndroidInitializationSettings(icon)),
      onDidReceiveNotificationResponse: (response) {
        final path = response.payload;
        if (path != null && path.isNotEmpty) onOpen?.call(path);
      },
    );
    try {
      await init(_icon);
    } on PlatformException {
      await init('@mipmap/ic_launcher');
    }
  }

  @override
  Future<void> show(PushNotice notice) => _plugin.show(
    // The tag tells notifications apart.
    id: 0,
    title: notice.title,
    body: notice.body,
    payload: notice.path,
    notificationDetails: NotificationDetails(android: detailsFor(notice)),
  );

  static AndroidNotificationDetails detailsFor(PushNotice notice) {
    final message = notice.threadId != null;
    return AndroidNotificationDetails(
      message ? 'messages' : 'other',
      message ? 'Messages' : 'Everything else',
      importance: message ? Importance.high : Importance.defaultImportance,
      priority: message ? Priority.high : Priority.defaultPriority,
      category: message ? AndroidNotificationCategory.message : null,
      styleInformation: BigTextStyleInformation(notice.body),
      color: SkTokens.lightTheme.accentFill,
      tag: notice.tag,
    );
  }

  @override
  Future<void> clear(String tag) => _plugin.cancel(id: 0, tag: tag);
  @override
  Future<void> clearAll() => _plugin.cancelAll();

  @override
  Future<String?> launchPath() async {
    final launch = await _plugin.getNotificationAppLaunchDetails();
    return launch != null && launch.didNotificationLaunchApp ? launch.notificationResponse?.payload : null;
  }
}
