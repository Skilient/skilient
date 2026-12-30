//
//  Generated code. Do not modify.
//  source: skilient/notify/v1/notify.proto
//

import "package:connectrpc/connect.dart" as connect;
import "notify.pb.dart" as skilientnotifyv1notify;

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
abstract final class NotifyService {
  /// Fully-qualified name of the NotifyService service.
  static const name = 'skilient.notify.v1.NotifyService';

  /// MyNotifications: newest first, 50 a page, the actor's name (and username and photo where the reader may see
  /// the profile); notices from someone blocked either way are left out. One database trip.
  static const myNotifications = connect.Spec(
    '/$name/MyNotifications',
    connect.StreamType.unary,
    skilientnotifyv1notify.MyNotificationsRequest.new,
    skilientnotifyv1notify.MyNotificationsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// UnreadCount: the nav badge. One database trip.
  static const unreadCount = connect.Spec(
    '/$name/UnreadCount',
    connect.StreamType.unary,
    skilientnotifyv1notify.UnreadCountRequest.new,
    skilientnotifyv1notify.UnreadCountResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const markRead = connect.Spec(
    '/$name/MarkRead',
    connect.StreamType.unary,
    skilientnotifyv1notify.MarkReadRequest.new,
    skilientnotifyv1notify.MarkReadResponse.new,
  );

  static const markAllRead = connect.Spec(
    '/$name/MarkAllRead',
    connect.StreamType.unary,
    skilientnotifyv1notify.MarkAllReadRequest.new,
    skilientnotifyv1notify.MarkAllReadResponse.new,
  );

  /// TouchActivity: the signed-in layout's heartbeat (at most one write an hour); the digest skips active people.
  static const touchActivity = connect.Spec(
    '/$name/TouchActivity',
    connect.StreamType.unary,
    skilientnotifyv1notify.TouchActivityRequest.new,
    skilientnotifyv1notify.TouchActivityResponse.new,
  );

  /// MySettings: every category with the caller's channel and whether it may be instant. One database trip.
  static const mySettings = connect.Spec(
    '/$name/MySettings',
    connect.StreamType.unary,
    skilientnotifyv1notify.MySettingsRequest.new,
    skilientnotifyv1notify.MySettingsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const setPref = connect.Spec(
    '/$name/SetPref',
    connect.StreamType.unary,
    skilientnotifyv1notify.SetPrefRequest.new,
    skilientnotifyv1notify.SetPrefResponse.new,
  );

  /// PushPublicKey: the VAPID public key the browser subscribes with (anyone). No database trip.
  static const pushPublicKey = connect.Spec(
    '/$name/PushPublicKey',
    connect.StreamType.unary,
    skilientnotifyv1notify.PushPublicKeyRequest.new,
    skilientnotifyv1notify.PushPublicKeyResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// MyPushSettings: subscribed devices and each pushed category's choice. One database trip.
  static const myPushSettings = connect.Spec(
    '/$name/MyPushSettings',
    connect.StreamType.unary,
    skilientnotifyv1notify.MyPushSettingsRequest.new,
    skilientnotifyv1notify.MyPushSettingsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  static const setPushPref = connect.Spec(
    '/$name/SetPushPref',
    connect.StreamType.unary,
    skilientnotifyv1notify.SetPushPrefRequest.new,
    skilientnotifyv1notify.SetPushPrefResponse.new,
  );

  /// SavePushSubscription: only the browsers' push services; at most 10 devices; a shared device moves to whoever
  /// subscribed last. The reply is not kept for retries (the endpoint is personal data).
  static const savePushSubscription = connect.Spec(
    '/$name/SavePushSubscription',
    connect.StreamType.unary,
    skilientnotifyv1notify.SavePushSubscriptionRequest.new,
    skilientnotifyv1notify.SavePushSubscriptionResponse.new,
  );

  /// DeletePushSubscription: one device (endpoint) or all of the caller's (empty endpoint).
  static const deletePushSubscription = connect.Spec(
    '/$name/DeletePushSubscription',
    connect.StreamType.unary,
    skilientnotifyv1notify.DeletePushSubscriptionRequest.new,
    skilientnotifyv1notify.DeletePushSubscriptionResponse.new,
  );

  /// SaveAppDevice: the caller's phone for app pushes (Firebase Cloud Messaging); at most 10 devices; a shared device
  /// moves to whoever signed in last. The payload is encrypted to the device's key, so Google can't read it. The reply
  /// is not kept for retries (the token is personal data).
  static const saveAppDevice = connect.Spec(
    '/$name/SaveAppDevice',
    connect.StreamType.unary,
    skilientnotifyv1notify.SaveAppDeviceRequest.new,
    skilientnotifyv1notify.SaveAppDeviceResponse.new,
  );

  /// DeleteAppDevice: one phone (fcm_token) or all of the caller's (empty fcm_token).
  static const deleteAppDevice = connect.Spec(
    '/$name/DeleteAppDevice',
    connect.StreamType.unary,
    skilientnotifyv1notify.DeleteAppDeviceRequest.new,
    skilientnotifyv1notify.DeleteAppDeviceResponse.new,
  );

  /// QueueOpsAlert: an operational alert to the given addresses (trust's watchdog, W10). Never held by the cap.
  static const queueOpsAlert = connect.Spec(
    '/$name/QueueOpsAlert',
    connect.StreamType.unary,
    skilientnotifyv1notify.QueueOpsAlertRequest.new,
    skilientnotifyv1notify.QueueOpsAlertResponse.new,
  );

  /// SendTransactional: queues one of web's transactional emails (university_request, org_invite,
  /// uni_admin_invite, fair_invite) through notify's Azure Communication Services drain (W13 Q2). Never held by the cap.
  static const sendTransactional = connect.Spec(
    '/$name/SendTransactional',
    connect.StreamType.unary,
    skilientnotifyv1notify.SendTransactionalRequest.new,
    skilientnotifyv1notify.SendTransactionalResponse.new,
  );

  /// LastActive: when each account was last active (TouchActivity), for the talent index and university stats.
  static const lastActive = connect.Spec(
    '/$name/LastActive',
    connect.StreamType.unary,
    skilientnotifyv1notify.LastActiveRequest.new,
    skilientnotifyv1notify.LastActiveResponse.new,
  );
}
