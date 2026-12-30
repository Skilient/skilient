// This is a generated file - do not edit.
//
// Generated from skilient/media/v1/media.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'media.pb.dart' as $0;
import 'media.pbjson.dart';

export 'media.pb.dart';

abstract class MediaServiceBase extends $pb.GeneratedService {
  $async.Future<$0.CreateUploadResponse> createUpload(
      $pb.ServerContext ctx, $0.CreateUploadRequest request);
  $async.Future<$0.PutFileResponse> putFile(
      $pb.ServerContext ctx, $0.PutFileRequest request);
  $async.Future<$0.CheckFilesResponse> checkFiles(
      $pb.ServerContext ctx, $0.CheckFilesRequest request);
  $async.Future<$0.DownloadLinksResponse> downloadLinks(
      $pb.ServerContext ctx, $0.DownloadLinksRequest request);
  $async.Future<$0.StorageUsageResponse> storageUsage(
      $pb.ServerContext ctx, $0.StorageUsageRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'CreateUpload':
        return $0.CreateUploadRequest();
      case 'PutFile':
        return $0.PutFileRequest();
      case 'CheckFiles':
        return $0.CheckFilesRequest();
      case 'DownloadLinks':
        return $0.DownloadLinksRequest();
      case 'StorageUsage':
        return $0.StorageUsageRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'CreateUpload':
        return createUpload(ctx, request as $0.CreateUploadRequest);
      case 'PutFile':
        return putFile(ctx, request as $0.PutFileRequest);
      case 'CheckFiles':
        return checkFiles(ctx, request as $0.CheckFilesRequest);
      case 'DownloadLinks':
        return downloadLinks(ctx, request as $0.DownloadLinksRequest);
      case 'StorageUsage':
        return storageUsage(ctx, request as $0.StorageUsageRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => MediaServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => MediaServiceBase$messageJson;
}
