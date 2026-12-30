import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/features/me/shared/json_doc.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart' show MyRecordRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';

/// The Record (web's lib/data/record.ts and lib/record/constants.ts).

const recordKinds = {
  'office_bearer': 'Office bearer',
  'result': 'Result',
  'volunteer': 'Volunteer',
  'completed': 'Completed',
  'attended': 'Attended',
  'venture_completed': 'Venture completed',
};

const _revokedFor = {'issued_in_error': 'Issued in error', 'not_earned': 'Not earned', 'misconduct': 'Misconduct'};

/// "7RCD0-K2M4P", as it is printed.
String formatCode(String code) => code.length <= 5 ? code : '${code.substring(0, 5)}-${code.substring(5)}';

class RecordEntry {
  RecordEntry(Json r)
    : id = r.text('id'),
      kind = r.text('kind'),
      _title = r.text('title').trim(),
      society = r.text('issuer_type') == 'society',
      issuer = r.text('issuer_name'),
      line = r.text('line'),
      happenedOn = r.time('occurred_on'),
      status = r.text('status'),
      code = r.text('code'),
      signedAt = r.time('signed_at'),
      hidden = r.flag('hidden'),
      pinned = r.flag('pinned'),
      revokedAt = r.time('revoked_at'),
      _revokedReason = r.text('revoked_reason'),
      _revokedCategory = r.text('revoked_category'),
      supersededBy = r.text('superseded_by_code'),
      academicYear = r.whole('academic_year'),
      mistakeOpen = r.flag('mistake_open'),
      appealable = r.flag('appealable');

  final String id, kind, issuer, line, code, supersededBy;

  /// awaiting, pending, sealed, revoked or superseded.
  final String status;
  final String _title, _revokedReason, _revokedCategory;
  final bool society, hidden, pinned, mistakeOpen, appealable;
  final DateTime? happenedOn, signedAt, revokedAt;
  final int academicYear;

  bool get sealed => status == 'sealed';

  /// "Attended: Spring Hackathon", unless the title already begins that way.
  String get title {
    final label = recordKinds[kind] ?? '';
    final lower = _title.toLowerCase(), prefix = label.toLowerCase();
    return label.isEmpty || lower == prefix || lower.startsWith('$prefix ') || lower.startsWith('$prefix:') ? _title : '$label: $_title';
  }

  String get dateLabel => happenedOn == null ? '' : dayLabel(happenedOn!);
  String get revokedLine => '${_revokedFor[_revokedCategory] ?? 'Other'}${revokedAt == null ? '' : ' · ${dayLabel(revokedAt!)}'}: $_revokedReason';
}

/// An active link to share something, without its address: that was shown once.
class ShareLink {
  ShareLink(Json r)
    : id = r.text('id'),
      label = r.text('label').isEmpty ? 'Share link' : r.text('label'),
      expiresAt = r.time('expires_at'),
      createdAt = r.time('created_at'),
      views = r.whole('view_count');

  final String id, label;

  /// Null for a link without an end.
  final DateTime? expiresAt, createdAt;
  final int views;

  bool expired(DateTime now) => expiresAt != null && !expiresAt!.isAfter(now);
}

class MyRecord {
  MyRecord(Json r)
    : entries = [for (final e in r.objects('entries')) RecordEntry(e)],
      superseded = [for (final e in r.objects('superseded')) RecordEntry(e)],
      links = [for (final l in r.objects('links')) ShareLink(l)],
      waiting = r.whole('waiting');

  final List<RecordEntry> entries, superseded;

  /// Certificates issued to this person's email before they joined, not claimed yet.
  final int waiting;
  final List<ShareLink> links;

  int get sealed => entries.where((e) => e.sealed).length;
  bool get signing => entries.any((e) => e.status == 'pending');

  /// How many sealed entries there are of each kind, those with none left out.
  Map<String, int> get counts => {
    for (final kind in recordKinds.keys)
      if (entries.where((e) => e.sealed && e.kind == kind).length case final n when n > 0) kind: n,
  };
}

/// "2026–27": academic years run from September to August.
String academicYearLabel(int year) => '$year–${'${(year + 1) % 100}'.padLeft(2, '0')}';

/// Newest year first, each in the order credentials sent it.
List<(int, List<RecordEntry>)> byYear(Iterable<RecordEntry> entries) {
  final years = <int, List<RecordEntry>>{};
  for (final e in entries) {
    (years[e.academicYear] ??= []).add(e);
  }
  return [for (final year in years.keys.toList()..sort((a, b) => b - a)) (year, years[year]!)];
}

final recordProvider = FutureProvider.autoDispose<MyRecord>((ref) async => MyRecord(jsonDoc((await ref.watch(apiClientProvider).credentials.myRecord(MyRecordRequest())).json)));
