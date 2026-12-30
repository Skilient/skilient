//
//  Generated code. Do not modify.
//  source: skilient/media/v1/media.proto
//

import "package:connectrpc/connect.dart" as connect;
import "media.pb.dart" as skilientmediav1media;

/// media: signed upload and download links, one row per file with its owner and bucket, the file checks other
/// services make before they attach a file (content's posts, messaging's chat images, community's proofs, media
/// and receipts, work's credentials and venture updates, credentials' CV exports), private buckets readable only by
/// their owner or by whoever the owning service allows, and deleting unused files (the storage-cleanup rules, one
/// per bucket) (docs/azure/prd.md, "Platform services"; docs/azure/media-function-bins.md). Image re-encoding stays
/// in web at the floor; media signs and records.
/// A path is `<folder>/<uuid>.<webp|pdf>` (event receipts: `<event>/<registration>/<uuid>.<ext>`). For the buckets
/// people own, the first folder is the uploader; for chat images, receipts and the group buckets it is the group,
/// and the owning service checks the group when it attaches the file (CheckFiles returns the uploader).
abstract final class MediaService {
  /// Fully-qualified name of the MediaService service.
  static const name = 'skilient.media.v1.MediaService';

  /// CreateUpload: a signed link to PUT one file (web, as the uploader). The reply is not kept for retries.
  static const createUpload = connect.Spec(
    '/$name/CreateUpload',
    connect.StreamType.unary,
    skilientmediav1media.CreateUploadRequest.new,
    skilientmediav1media.CreateUploadResponse.new,
  );

  /// PutFile: a service stores bytes it made (credentials' render job). Owner and path come from the caller.
  static const putFile = connect.Spec(
    '/$name/PutFile',
    connect.StreamType.unary,
    skilientmediav1media.PutFileRequest.new,
    skilientmediav1media.PutFileResponse.new,
  );

  /// CheckFiles: what media knows about files (owner, type, size, stored); a file uploaded since its link was made
  /// is confirmed against the store first. Services only. At most 50 paths.
  static const checkFiles = connect.Spec(
    '/$name/CheckFiles',
    connect.StreamType.unary,
    skilientmediav1media.CheckFilesRequest.new,
    skilientmediav1media.CheckFilesResponse.new,
  );

  /// DownloadLinks: signed links to read files. Web: only the caller's own files of a private bucket (public
  /// buckets: anyone). Services: any file, for readers they have authorised. At most 50 paths. One database trip.
  static const downloadLinks = connect.Spec(
    '/$name/DownloadLinks',
    connect.StreamType.unary,
    skilientmediav1media.DownloadLinksRequest.new,
    skilientmediav1media.DownloadLinksResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// StorageUsage: files and bytes per bucket (staff with two-factor). One database trip.
  static const storageUsage = connect.Spec(
    '/$name/StorageUsage',
    connect.StreamType.unary,
    skilientmediav1media.StorageUsageRequest.new,
    skilientmediav1media.StorageUsageResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );
}
