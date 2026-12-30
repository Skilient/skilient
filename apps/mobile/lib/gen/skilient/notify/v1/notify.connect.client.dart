//
//  Generated code. Do not modify.
//  source: skilient/notify/v1/notify.proto
//

import "package:connectrpc/connect.dart" as connect;
import "notify.pb.dart" as skilientnotifyv1notify;
import "notify.connect.spec.dart" as specs;

/// notify: in-app notifications (the bell and its nav badge), email preferences per category, push preferences and
/// push subscriptions, the daily digest, instant email through Brevo (60 notification emails a UTC day; ops alerts
/// go past the cap), web push (VAPID, aes128gcm) and the one-off emails (university launch, Record claims)
/// (docs/azure/prd.md, service catalogue; docs/azure/notify-function-bins.md maps every ported SQL function and the
/// notify-worker's logic to a method, a consumer or a job here).
/// Notifications are written only by notify, from other services' events. Refusals carry a short snake_case reason
/// in the x-refusal metadata (services/notify/src/refusals.ts lists each with today's wording). Times are RFC 3339
/// strings; an empty string means none. A notification's `data_json` is the snapshot its wording reads (titles and
/// excerpts as they were when it was made), as the stack stored it.
/// ---- The bell (the caller's own) ----
extension type NotifyServiceClient (connect.Transport _transport) {
  /// MyNotifications: newest first, 50 a page, the actor's name (and username and photo where the reader may see
  /// the profile); notices from someone blocked either way are left out. One database trip.
  Future<skilientnotifyv1notify.MyNotificationsResponse> myNotifications(
    skilientnotifyv1notify.MyNotificationsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.myNotifications,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UnreadCount: the nav badge. One database trip.
  Future<skilientnotifyv1notify.UnreadCountResponse> unreadCount(
    skilientnotifyv1notify.UnreadCountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.unreadCount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientnotifyv1notify.MarkReadResponse> markRead(
    skilientnotifyv1notify.MarkReadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.markRead,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientnotifyv1notify.MarkAllReadResponse> markAllRead(
    skilientnotifyv1notify.MarkAllReadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.markAllRead,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// TouchActivity: the signed-in layout's heartbeat (at most one write an hour); the digest skips active people.
  Future<skilientnotifyv1notify.TouchActivityResponse> touchActivity(
    skilientnotifyv1notify.TouchActivityRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.touchActivity,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MySettings: every category with the caller's channel and whether it may be instant. One database trip.
  Future<skilientnotifyv1notify.MySettingsResponse> mySettings(
    skilientnotifyv1notify.MySettingsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.mySettings,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientnotifyv1notify.SetPrefResponse> setPref(
    skilientnotifyv1notify.SetPrefRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.setPref,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PushPublicKey: the VAPID public key the browser subscribes with (anyone). No database trip.
  Future<skilientnotifyv1notify.PushPublicKeyResponse> pushPublicKey(
    skilientnotifyv1notify.PushPublicKeyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.pushPublicKey,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyPushSettings: subscribed devices and each pushed category's choice. One database trip.
  Future<skilientnotifyv1notify.MyPushSettingsResponse> myPushSettings(
    skilientnotifyv1notify.MyPushSettingsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.myPushSettings,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientnotifyv1notify.SetPushPrefResponse> setPushPref(
    skilientnotifyv1notify.SetPushPrefRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.setPushPref,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SavePushSubscription: only the browsers' push services; at most 10 devices; a shared device moves to whoever
  /// subscribed last. The reply is not kept for retries (the endpoint is personal data).
  Future<skilientnotifyv1notify.SavePushSubscriptionResponse> savePushSubscription(
    skilientnotifyv1notify.SavePushSubscriptionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.savePushSubscription,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeletePushSubscription: one device (endpoint) or all of the caller's (empty endpoint).
  Future<skilientnotifyv1notify.DeletePushSubscriptionResponse> deletePushSubscription(
    skilientnotifyv1notify.DeletePushSubscriptionRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.deletePushSubscription,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SaveAppDevice: the caller's phone for app pushes (Firebase Cloud Messaging); at most 10 devices; a shared device
  /// moves to whoever signed in last. The payload is encrypted to the device's key, so Google can't read it. The reply
  /// is not kept for retries (the token is personal data).
  Future<skilientnotifyv1notify.SaveAppDeviceResponse> saveAppDevice(
    skilientnotifyv1notify.SaveAppDeviceRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.saveAppDevice,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeleteAppDevice: one phone (fcm_token) or all of the caller's (empty fcm_token).
  Future<skilientnotifyv1notify.DeleteAppDeviceResponse> deleteAppDevice(
    skilientnotifyv1notify.DeleteAppDeviceRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.deleteAppDevice,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// QueueOpsAlert: an operational alert to the given addresses (trust's watchdog, W10). Never held by the cap.
  Future<skilientnotifyv1notify.QueueOpsAlertResponse> queueOpsAlert(
    skilientnotifyv1notify.QueueOpsAlertRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.queueOpsAlert,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SendTransactional: queues one of web's transactional emails (university_request, org_invite,
  /// uni_admin_invite, fair_invite) through notify's Azure Communication Services drain (W13 Q2). Never held by the cap.
  Future<skilientnotifyv1notify.SendTransactionalResponse> sendTransactional(
    skilientnotifyv1notify.SendTransactionalRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.sendTransactional,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// LastActive: when each account was last active (TouchActivity), for the talent index and university stats.
  Future<skilientnotifyv1notify.LastActiveResponse> lastActive(
    skilientnotifyv1notify.LastActiveRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.NotifyService.lastActive,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
