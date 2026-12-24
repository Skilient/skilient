import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'api_config.dart';
import 'skilient_exception.dart';
import 'skilient_rpc_client.dart';

@immutable
class DownloadedPdf {
  const DownloadedPdf({
    required this.filePath,
    required this.filename,
    required this.bytes,
    this.sha256 = '',
    this.exportId = '',
  });

  final String filePath;
  final String filename;
  final int bytes;
  final String sha256;
  final String exportId;
}

/// Downloads signed Verified CV and Record PDFs using Bearer authentication
/// to local temporary storage for viewing or sharing.
class PdfDownloader {
  PdfDownloader({
    required this.config,
    required this.rpcClient,
    http.Client? httpClient,
    Future<Directory> Function()? tempDirProvider,
  })  : _http = httpClient ?? http.Client(),
        _tempDirProvider = tempDirProvider ?? getTemporaryDirectory;

  final ApiConfig config;
  final SkilientRpcClient rpcClient;
  final http.Client _http;
  final Future<Directory> Function() _tempDirProvider;
  final Uuid _uuid = const Uuid();

  /// Calls `POST /api/mobile/pdf/cv` and downloads the returned signed PDF URL.
  Future<DownloadedPdf> downloadCvPdf({
    required String recordId,
    String template = 'standard',
    String paper = 'a4',
  }) async {
    final token = await rpcClient.getFreshAccessToken();
    if (token == null || token.isEmpty) {
      throw const SkilientRefusalException(
        statusCode: 401,
        code: 'no_session',
        reason: 'not_signed_in',
        message: 'Your session expired. Sign in again to continue.',
      );
    }

    final requestId = _uuid.v4();
    final response = await _http.post(
      config.cvPdfUri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-Request-Id': requestId,
      },
      body: jsonEncode({
        'recordId': recordId,
        'template': template,
        'paper': paper,
      }),
    );

    if (response.statusCode != 200) {
      throw SkilientRefusalException.fromHttpResponse(
        statusCode: response.statusCode,
        rawBody: response.body,
        requestId: response.headers['x-request-id'] ?? requestId,
      );
    }

    final decoded = jsonDecode(response.body);
    final map = decoded is Map ? Map<String, dynamic>.from(decoded) : const {};
    final downloadUrl = map['url']?.toString() ?? '';
    final sha256 = map['sha256']?.toString() ?? '';
    if (downloadUrl.isEmpty) {
      throw const SkilientNetworkException('Missing signed PDF download URL.');
    }

    final pdfResponse = await _http.get(Uri.parse(downloadUrl));
    if (pdfResponse.statusCode != 200) {
      throw SkilientNetworkException(
        'Could not download CV PDF (HTTP ${pdfResponse.statusCode}).',
      );
    }

    final filename = 'skilient-cv-${recordId.substring(0, 8)}.pdf';
    final file = await _writeTempFile(filename, pdfResponse.bodyBytes);
    return DownloadedPdf(
      filePath: file.path,
      filename: filename,
      bytes: pdfResponse.bodyBytes.length,
      sha256: sha256,
    );
  }

  /// Calls `POST /api/mobile/pdf/record` (`kind`: `certificate` or `transcript`)
  /// and saves the streamed `application/pdf` bytes locally.
  Future<DownloadedPdf> downloadRecordPdf({
    required String kind,
    String? entryId,
  }) async {
    final token = await rpcClient.getFreshAccessToken();
    if (token == null || token.isEmpty) {
      throw const SkilientRefusalException(
        statusCode: 401,
        code: 'no_session',
        reason: 'not_signed_in',
        message: 'Your session expired. Sign in again to continue.',
      );
    }

    final requestId = _uuid.v4();
    final payload = kind == 'certificate'
        ? {'kind': 'certificate', 'entryId': entryId}
        : {'kind': 'transcript'};

    final response = await _http.post(
      config.recordPdfUri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/pdf, application/json',
        'X-Request-Id': requestId,
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      throw SkilientRefusalException.fromHttpResponse(
        statusCode: response.statusCode,
        rawBody: response.body,
        requestId: response.headers['x-request-id'] ?? requestId,
      );
    }

    final exportId = response.headers['x-record-export'] ?? '';
    final sha256 = response.headers['x-record-sha256'] ?? '';
    final filename = _extractFilename(
          response.headers['content-disposition'],
        ) ??
        (kind == 'certificate'
            ? 'skilient-certificate.pdf'
            : 'skilient-record.pdf');

    final file = await _writeTempFile(filename, response.bodyBytes);
    return DownloadedPdf(
      filePath: file.path,
      filename: filename,
      bytes: response.bodyBytes.length,
      sha256: sha256,
      exportId: exportId,
    );
  }

  Future<File> _writeTempFile(String filename, Uint8List bytes) async {
    final dir = await _tempDirProvider();
    final pdfDir = Directory('${dir.path}/skilient_pdfs');
    if (!await pdfDir.exists()) {
      await pdfDir.create(recursive: true);
    }
    final file = File('${pdfDir.path}/$filename');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  String? _extractFilename(String? disposition) {
    if (disposition == null || disposition.isEmpty) return null;
    final match = RegExp(r'filename="([^"]+)"').firstMatch(disposition);
    return match?.group(1);
  }
}
