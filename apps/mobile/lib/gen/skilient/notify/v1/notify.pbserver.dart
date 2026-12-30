// This is a generated file - do not edit.
//
// Generated from skilient/notify/v1/notify.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'notify.pb.dart' as $0;
import 'notify.pbjson.dart';

export 'notify.pb.dart';

abstract class NotifyServiceBase extends $pb.GeneratedService {
  $async.Future<$0.MyNotificationsResponse> myNotifications(
      $pb.ServerContext ctx, $0.MyNotificationsRequest request);
  $async.Future<$0.UnreadCountResponse> unreadCount(
      $pb.ServerContext ctx, $0.UnreadCountRequest request);
  $async.Future<$0.MarkReadResponse> markRead(
      $pb.ServerContext ctx, $0.MarkReadRequest request);
  $async.Future<$0.MarkAllReadResponse> markAllRead(
      $pb.ServerContext ctx, $0.MarkAllReadRequest request);
  $async.Future<$0.TouchActivityResponse> touchActivity(
      $pb.ServerContext ctx, $0.TouchActivityRequest request);
  $async.Future<$0.MySettingsResponse> mySettings(
      $pb.ServerContext ctx, $0.MySettingsRequest request);
  $async.Future<$0.SetPrefResponse> setPref(
      $pb.ServerContext ctx, $0.SetPrefRequest request);
  $async.Future<$0.PushPublicKeyResponse> pushPublicKey(
      $pb.ServerContext ctx, $0.PushPublicKeyRequest request);
  $async.Future<$0.MyPushSettingsResponse> myPushSettings(
      $pb.ServerContext ctx, $0.MyPushSettingsRequest request);
  $async.Future<$0.SetPushPrefResponse> setPushPref(
      $pb.ServerContext ctx, $0.SetPushPrefRequest request);
  $async.Future<$0.SavePushSubscriptionResponse> savePushSubscription(
      $pb.ServerContext ctx, $0.SavePushSubscriptionRequest request);
  $async.Future<$0.DeletePushSubscriptionResponse> deletePushSubscription(
      $pb.ServerContext ctx, $0.DeletePushSubscriptionRequest request);
  $async.Future<$0.SaveAppDeviceResponse> saveAppDevice(
      $pb.ServerContext ctx, $0.SaveAppDeviceRequest request);
  $async.Future<$0.DeleteAppDeviceResponse> deleteAppDevice(
      $pb.ServerContext ctx, $0.DeleteAppDeviceRequest request);
  $async.Future<$0.QueueOpsAlertResponse> queueOpsAlert(
      $pb.ServerContext ctx, $0.QueueOpsAlertRequest request);
  $async.Future<$0.SendTransactionalResponse> sendTransactional(
      $pb.ServerContext ctx, $0.SendTransactionalRequest request);
  $async.Future<$0.LastActiveResponse> lastActive(
      $pb.ServerContext ctx, $0.LastActiveRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'MyNotifications':
        return $0.MyNotificationsRequest();
      case 'UnreadCount':
        return $0.UnreadCountRequest();
      case 'MarkRead':
        return $0.MarkReadRequest();
      case 'MarkAllRead':
        return $0.MarkAllReadRequest();
      case 'TouchActivity':
        return $0.TouchActivityRequest();
      case 'MySettings':
        return $0.MySettingsRequest();
      case 'SetPref':
        return $0.SetPrefRequest();
      case 'PushPublicKey':
        return $0.PushPublicKeyRequest();
      case 'MyPushSettings':
        return $0.MyPushSettingsRequest();
      case 'SetPushPref':
        return $0.SetPushPrefRequest();
      case 'SavePushSubscription':
        return $0.SavePushSubscriptionRequest();
      case 'DeletePushSubscription':
        return $0.DeletePushSubscriptionRequest();
      case 'SaveAppDevice':
        return $0.SaveAppDeviceRequest();
      case 'DeleteAppDevice':
        return $0.DeleteAppDeviceRequest();
      case 'QueueOpsAlert':
        return $0.QueueOpsAlertRequest();
      case 'SendTransactional':
        return $0.SendTransactionalRequest();
      case 'LastActive':
        return $0.LastActiveRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'MyNotifications':
        return myNotifications(ctx, request as $0.MyNotificationsRequest);
      case 'UnreadCount':
        return unreadCount(ctx, request as $0.UnreadCountRequest);
      case 'MarkRead':
        return markRead(ctx, request as $0.MarkReadRequest);
      case 'MarkAllRead':
        return markAllRead(ctx, request as $0.MarkAllReadRequest);
      case 'TouchActivity':
        return touchActivity(ctx, request as $0.TouchActivityRequest);
      case 'MySettings':
        return mySettings(ctx, request as $0.MySettingsRequest);
      case 'SetPref':
        return setPref(ctx, request as $0.SetPrefRequest);
      case 'PushPublicKey':
        return pushPublicKey(ctx, request as $0.PushPublicKeyRequest);
      case 'MyPushSettings':
        return myPushSettings(ctx, request as $0.MyPushSettingsRequest);
      case 'SetPushPref':
        return setPushPref(ctx, request as $0.SetPushPrefRequest);
      case 'SavePushSubscription':
        return savePushSubscription(
            ctx, request as $0.SavePushSubscriptionRequest);
      case 'DeletePushSubscription':
        return deletePushSubscription(
            ctx, request as $0.DeletePushSubscriptionRequest);
      case 'SaveAppDevice':
        return saveAppDevice(ctx, request as $0.SaveAppDeviceRequest);
      case 'DeleteAppDevice':
        return deleteAppDevice(ctx, request as $0.DeleteAppDeviceRequest);
      case 'QueueOpsAlert':
        return queueOpsAlert(ctx, request as $0.QueueOpsAlertRequest);
      case 'SendTransactional':
        return sendTransactional(ctx, request as $0.SendTransactionalRequest);
      case 'LastActive':
        return lastActive(ctx, request as $0.LastActiveRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => NotifyServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => NotifyServiceBase$messageJson;
}
