import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/features/me/record_data.dart' show ShareLink, formatCode;
import 'package:skilient/features/me/shared/json_doc.dart';
import 'package:skilient/features/me/shared/parts.dart' show tierLabel;
import 'package:skilient/features/me/skills_data.dart' show skillCategories;
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart' show IssueCvRequest, MyCvRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';

/// The verified CV (web's lib/data/cv.ts, and lib/cv/document.ts for what the paper says).

class CvVersion {
  CvVersion(Json r)
    : code = r.text('code'),
      version = r.whole('version'),
      issuedAt = r.time('issued_at'),
      revokedAt = r.time('revoked_at'),
      revokedBy = r.text('revoked_reason'),
      snapshot = r.maybe('snapshot');

  final String code;
  final int version;
  final DateTime? issuedAt, revokedAt;

  /// owner, staff, suspended or deleted.
  final String revokedBy;

  /// What was signed. Only the newest version carries it.
  final Json? snapshot;

  String get issuedLabel => issuedAt == null ? '' : dayLabel(issuedAt!);

  static const _by = {'owner': 'revoked by you', 'staff': 'revoked by Skilient', 'suspended': 'revoked (account suspended)'};
  String get revokedLabel => revokedAt == null ? '' : '${_by[revokedBy] ?? 'revoked'} ${dayLabel(revokedAt!)}';
}

class MyCv {
  MyCv(Json r)
    : versions = [for (final v in r.objects('records')) CvVersion(v)],
      links = [for (final l in r.objects('links')) ShareLink(l)],
      onlyMe = r.object('settings').text('visibility') == 'private',
      viewsLast30 = r.object('views').whole('last_30_days'),
      viewsTotal = r.object('views').whole('total'),
      spark = !const {'', 'raw'}.contains(r.text('tier')),
      canRefresh = r.object('rights').flag('refresh_on_demand'),
      username = r.text('username');

  /// Newest first.
  final List<CvVersion> versions;
  final List<ShareLink> links;

  /// Set to "Only me": the links are paused.
  final bool onlyMe;
  final int viewsLast30, viewsTotal;

  /// Spark or above: ten links, and links without an end.
  final bool spark;
  final bool canRefresh;
  final String username;

  CvVersion get latest => versions.first;
}

/// This account can't have a CV.
class CvNotEligible implements Exception {
  const CvNotEligible();
}

/// The first visit signs the first CV, as on web.
final cvProvider = FutureProvider.autoDispose<MyCv>((ref) async {
  final credentials = ref.watch(apiClientProvider).credentials;
  Future<MyCv> read() async => MyCv(jsonDoc((await credentials.myCv(MyCvRequest())).json));
  final cv = await read();
  if (cv.versions.isNotEmpty) return cv;
  try {
    await credentials.issueCv(IssueCvRequest(action: 'ensure'), headers: UserAction().headers);
  } catch (error) {
    if (const {'cv_students_only', 'cv_not_eligible', 'not_eligible'}.contains(ApiFailure.from(error).reason)) throw const CvNotEligible();
    rethrow;
  }
  final issued = await read();
  if (issued.versions.isEmpty) throw const ApiFailure(kind: FailureKind.unavailable, message: "Signing your first CV didn't work just now. Try again in a minute.");
  return issued;
});

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "2026-06" as "Jun 2026", and "2026-09-25" as "25 Sep 2026".
String cvDate(String value) {
  final parts = value.split('-');
  final month = parts.length < 2 ? null : int.tryParse(parts[1]);
  if (month == null || month < 1 || month > 12) return value;
  return [if (parts.length > 2) '${int.tryParse(parts[2]) ?? parts[2]}', _months[month - 1], parts[0]].join(' ');
}

/// "1 January": when the monthly refresh next runs, on Pakistan's calendar.
String nextRefreshLabel(DateTime now) {
  const names = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  return '1 ${names[toPkt(now).month % 12]}';
}

/// One line or bullet; [strong] comes first, in bold.
typedef CvLine = ({String strong, String text});
typedef CvProject = ({String title, String dates, String meta, String description, List<String> highlights, String skills});
typedef CvSection = ({String heading, List<CvLine> lines, bool bullets, List<CvProject> projects});

/// The document as plain text: what web's CV and its PDF both draw.
class CvPaperText {
  CvPaperText(CvVersion version, Uri site) : this._(version.snapshot ?? const {}, version, site);

  CvPaperText._(Json s, CvVersion version, Uri site)
    : name = s.object('person').text('name'),
      about = _joined([s.object('person').text('department'), s.object('person').text('university'), _batch(s.object('person'))]),
      standing = _standing(s.object('standing')),
      contact = s.object('person').text('email').isEmpty ? 'Contact through Skilient' : 'Email: ${s.object('person').text('email')}',
      sections = [for (final key in s.texts('sections')) ?_section(s, key)],
      verifyUrl = '${site.replace(path: '/verify/${version.code}')}',
      issued = 'Verified CV issued by Skilient on ${_issuedOn(version.issuedAt)}. Code ${formatCode(version.code)}.';

  final String name, about, standing, contact, verifyUrl, issued;
  final List<CvSection> sections;

  static String _joined(List<String> parts, [String by = ' · ']) => parts.where((p) => p.isNotEmpty).join(by);
  static String _batch(Json from) => from.whole('graduation_year') > 0 ? 'Batch of ${from.whole('graduation_year')}' : '';

  static String _issuedOn(DateTime? at) {
    if (at == null) return '';
    final day = toPkt(at);
    return '${day.day} ${_months[day.month - 1]} ${day.year}';
  }

  static String _standing(Json standing) {
    final tier = standing.text('tier');
    if (tier.isEmpty || tier == 'raw') return '';
    final top = standing.whole('top_percent');
    return '${tierLabel(tier)} tier on Skilient${top > 0 ? ' · Top $top% of students' : ''}';
  }

  static CvLine _plain(String text) => (strong: '', text: text);
  static CvSection _lines(String heading, List<CvLine> lines, {bool bullets = false}) => (heading: heading, lines: lines, bullets: bullets, projects: const []);

  static CvSection? _section(Json s, String key) {
    switch (key) {
      case 'summary':
        var text = s.text('summary');
        if (s.object('standing').text('tier') == 'raw') text = text.replaceFirst(RegExp(r'\s+Raw tier on Skilient(?:,\s*top \d+%)?\.\s*$'), '').trim();
        return text.isEmpty ? null : _lines('Summary', [_plain(text)]);
      case 'skills':
        final skills = s.objects('skills');
        return skills.isEmpty ? null : _lines('Skills', _skills(skills));
      case 'projects':
        final projects = s.objects('projects');
        if (projects.isEmpty) return null;
        return (heading: 'Projects', lines: const [], bullets: false, projects: [for (final p in projects) _project(p)]);
      case 'open_source':
        final merged = s.objects('open_source');
        if (merged.isEmpty) return null;
        return _lines('Open-source work', bullets: true, [
          for (final pr in merged)
            _plain(
              '${pr['number'] == null ? 'Merged pull request to a ${pr.text('repository').toLowerCase()}' : 'Merged pull request #${pr.whole('number')} to ${pr.text('repository')}'}, ${cvDate(pr.text('merged'))}.'
              '${pr.texts('skills').isEmpty ? '' : ' Skills: ${pr.texts('skills').join(', ')}'}',
            ),
        ]);
      case 'endorsements':
        final endorsements = s.objects('endorsements');
        if (endorsements.isEmpty) return null;
        return _lines('Endorsements', bullets: true, [
          for (final e in endorsements)
            (
              strong: e.text('endorser'),
              text:
                  ' endorsed ${e.text('skill')} on ${e.text('venture')}, ${cvDate(e.text('date').split('-').take(2).join('-'))}${e.text('note').isEmpty ? '.' : ': “${e.text('note')}”'}',
            ),
        ]);
      case 'activities':
        final activities = s.objects('activities');
        if (activities.isEmpty) return null;
        return _lines('Leadership and activities', bullets: true, [for (final a in activities) (strong: a.text('label'), text: ', ${a.text('issuer')}, ${a.text('when')}')]);
      case 'credentials':
        final credentials = s.objects('credentials');
        if (credentials.isEmpty) return null;
        return _lines('Credentials', bullets: true, [
          for (final c in credentials)
            (strong: c.text('title'), text: ', ${c.text('issuer')}, ${cvDate(c.text('issued'))}${c.text('expires').isEmpty ? '' : ' to ${cvDate(c.text('expires'))}'}'),
        ]);
      case 'education':
        final e = s.object('education');
        final line = _plain(_joined([e.text('university'), e.text('department'), _batch(e)], ', '));
        final awards = s.objects('awards');
        return _lines('Education', bullets: awards.isNotEmpty, [
          line,
          for (final a in awards) (strong: a.text('name'), text: ', awarded by ${a.text('university')}, ${cvDate(a.text('awarded'))}.'),
        ]);
      default:
        return null;
    }
  }

  static const _groups = [
    ('Languages', ['language']),
    ('Frameworks and libraries', ['framework', 'library']),
    ('Tools and platforms', ['tool', 'platform']),
    ('Practices', ['practice']),
  ];

  /// One line for each kind of skill; CVs signed before skills had a kind get one plain line.
  static List<CvLine> _skills(List<Json> skills) {
    String names(Iterable<Json> of) => of.map((k) => k.text('name')).join(', ');
    final other = skills.where((k) => !skillCategories.containsKey(k.text('category')));
    if (other.length == skills.length) return [_plain(names(skills))];
    return [
      for (final (label, kinds) in _groups)
        if (skills.where((k) => kinds.contains(k.text('category'))) case final group when group.isNotEmpty) (strong: '$label:', text: ' ${names(group)}'),
      if (other.isNotEmpty) (strong: 'Other:', text: ' ${names(other)}'),
    ];
  }

  static const _roles = {'lead': 'Team lead', 'developer': 'Developer', 'designer': 'Designer', 'researcher': 'Researcher', 'former_member': 'Former member'};

  static CvProject _project(Json p) {
    final creator = p.containsKey('creator') ? p.flag('creator') : p.flag('owner');
    final startup = p.text('type') == 'startup';
    final lead = creator ? (startup ? 'Founder' : 'Creator') : (p.flag('owner') ? 'Owner' : '');
    final started = cvDate(p.text('started')), completed = cvDate(p.text('completed'));
    final type = p.text('type');
    return (
      title: p.text('title'),
      dates: p.text('status') == 'completed' ? (started.isEmpty ? 'Completed $completed' : '$started – $completed') : (started.isEmpty ? 'In progress' : '$started – Present'),
      meta: _joined([
        _joined([lead, _roles[p.text('role')] ?? 'Team member'], ', '),
        type.isEmpty ? '' : '${type[0].toUpperCase()}${type.substring(1)}',
        p.whole('team_size') > 1 ? 'Team of ${p.whole('team_size')}' : '',
      ]),
      description: p.text('description'),
      highlights: p.texts('highlights'),
      skills: p.texts('skills').isEmpty ? '' : 'Skills: ${p.texts('skills').join(', ')}',
    );
  }
}
