//
//  Generated code. Do not modify.
//  source: skilient/media/v1/media.proto
//

import "package:connectrpc/connect.dart" as connect;
import "media.pb.dart" as skilientmediav1media;
import "media.connect.spec.dart" as specs;

/// media: signed upload and download links, one row per file with its owner and bucket, the file checks other
/// services make before they attach a file (content's posts, messaging's chat images, community's proofs, media
/// and receipts, work's credentials and venture updates, credentials' CV exports), private buckets readable only by
/// their owner or by whoever the owning service allows, and deleting unused files (the storage-cleanup rules, one
/// per bucket) (docs/azure/prd.md, "Platform services"; docs/azure/media-function-bins.md). Image re-encoding stays
/// in web at the floor; media signs and records.
/// A path is `<folder>/<uuid>.<webp|pdf>` (event receipts: `<event>/<registration>/<uuid>.<ext>`). For the buckets
/// people own, the first folder is the uploader; for chat images, receipts and the group buckets it is the group,
/// and the owning service checks the group when it attaches the file (CheckFiles returns the uploader).
extension type MediaServiceClient (connect.Transport _transport) {
  /// CreateUpload: a signed link to PUT one file (web, as the uploader). The reply is not kept for retries.
  Future<skilientmediav1media.CreateUploadResponse> createUpload(
    skilientmediav1media.CreateUploadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MediaService.createUpload,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PutFile: a service stores bytes it made (credentials' render job). Owner and path come from the caller.
  Future<skilientmediav1media.PutFileResponse> putFile(
    skilientmediav1media.PutFileRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MediaService.putFile,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CheckFiles: what media knows about files (owner, type, size, stored); a file uploaded since its link was made
  /// is confirmed against the store first. Services only. At most 50 paths.
  Future<skilientmediav1media.CheckFilesResponse> checkFiles(
    skilientmediav1media.CheckFilesRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MediaService.checkFiles,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DownloadLinks: signed links to read files. Web: only the caller's own files of a private bucket (public
  /// buckets: anyone). Services: any file, for readers they have authorised. At most 50 paths. One database trip.
  Future<skilientmediav1media.DownloadLinksResponse> downloadLinks(
    skilientmediav1media.DownloadLinksRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MediaService.downloadLinks,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// StorageUsage: files and bytes per bucket (staff with two-factor). One database trip.
  Future<skilientmediav1media.StorageUsageResponse> storageUsage(
    skilientmediav1media.StorageUsageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MediaService.storageUsage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
