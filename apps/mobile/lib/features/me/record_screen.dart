import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/auth_rules.dart' show emailError;
import 'package:skilient/features/auth/widgets/auth_fields.dart' show CodeField, Submits;
import 'package:skilient/features/auth/widgets/auth_frame.dart' show AlertTone, AuthAlert;
import 'package:skilient/features/me/me_screen.dart' show meProvider;
import 'package:skilient/features/me/record_data.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/me/shared/share_links.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart';
import 'package:skilient/providers.dart';
import 'package:skilient/shared/time.dart';

/// /me/record: what societies and Skilient signed for this person, and who may see it.
class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({super.key});

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends ConsumerState<RecordScreen> {
  /// A kind, `revoked`, or empty for everything.
  String _filter = '';

  @override
  Widget build(BuildContext context) => ListPage(
    title: 'Record',
    onRefresh: () {
      ref.invalidate(recordProvider);
      return settled(ref.read(recordProvider.future));
    },
    children: [
      Semantics(header: true, child: Text('Your Record', style: context.skText.display.copyWith(fontSize: 34))),
      const SizedBox(height: 6),
      Text('Verified societies and Skilient sign your events, offices and results here. Anyone can check a sealed entry by its code.', style: context.skText.bodySm),
      const SizedBox(height: 16),
      SkAsync(
        value: ref.watch(recordProvider),
        onRetry: () => ref.invalidate(recordProvider),
        loading: (_) => const BlocksLoading([90, 160, 160]),
        builder: (context, record) => _content(context, record),
      ),
    ],
  );

  Widget _content(BuildContext context, MyRecord record) {
    final counts = record.counts;
    final revoked = record.entries.any((e) => e.status == 'revoked');
    final filter = _filter == 'revoked' && !revoked ? '' : _filter;
    final shown = record.entries.where((e) => filter.isEmpty || (filter == 'revoked' ? e.status == 'revoked' : e.kind == filter));
    final kinds = [
      for (final kind in recordKinds.keys)
        if (record.entries.any((e) => e.kind == kind)) kind,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (record.waiting > 0) ...[_Waiting(record.waiting), const SizedBox(height: 14)],
        if (record.signing) const _Signing(),
        if (record.entries.isEmpty)
          SkEmpty(
            icon: Ph.seal,
            title: 'Your first entry is one event away',
            description: "Check in at a verified society's event, hold an office or volunteer, and the society signs an entry onto your Record.",
            actionLabel: 'Find events',
            onAction: () => context.go('/events'),
          )
        else ...[
          TilePair(
            StatTile(label: 'Sealed entries', value: '${record.sealed}'),
            counts.isEmpty ? const StatTile(label: 'By kind', value: '0') : StatTile(label: recordKinds[counts.keys.first]!, value: '${counts.values.first}'),
          ),
          const SizedBox(height: 10),
          if (kinds.length > 1 || revoked)
            Wrap(
              spacing: 8,
              children: [
                for (final (value, label) in [('', 'All entries'), for (final k in kinds) (k, recordKinds[k]!), if (revoked) ('revoked', 'Revoked')])
                  SkChoice(label: label, selected: filter == value, onChanged: (_) => setState(() => _filter = value)),
              ],
            ),
          for (final (year, entries) in byYear(shown)) ...[
            Heading(academicYearLabel(year), top: 14),
            RowsCard(children: [for (final e in entries) _EntryRow(e)]),
          ],
          if (record.superseded.isNotEmpty) ...[
            const Heading('Corrected entries'),
            RowsCard(children: [for (final e in record.superseded) _EntryRow(e)]),
          ],
          const Heading('Share your Record'),
          SkCard(
            child: ShareLinks(
              links: record.links,
              hint: 'Scholarship application',
              revoked: 'Anyone with this link will no longer be able to view your Record.',
              create: (label, days, action) async {
                final credentials = ref.read(apiClientProvider).credentials;
                final site = ref.read(appEnvProvider).webUrl;
                final username = (await ref.read(meProvider.future)).username;
                final link = await credentials.createRecordShareLink(
                  CreateRecordShareLinkRequest(label: label, days: days),
                  headers: action.headers,
                );
                if (mounted) ref.invalidate(recordProvider);
                return '${site.replace(path: '/record/$username', queryParameters: {'t': link.token})}';
              },
              revoke: (link, action) async {
                await ref.read(apiClientProvider).credentials.revokeRecordShareLink(RevokeRecordShareLinkRequest(linkId: link.id), headers: action.headers);
                ref.invalidate(recordProvider);
              },
            ),
          ),
          const SizedBox(height: 10),
          const WebButton('Transcript and certificates as PDF', path: '/me/record'),
        ],
        const SizedBox(height: 24),
        const ClaimAnotherEmail(),
      ],
    );
  }
}

/// Certificates a host issued to this email before its owner joined.
class _Waiting extends ConsumerWidget {
  const _Waiting(this.count);

  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Notice(
    'A verified host issued ${count == 1 ? 'it' : 'them'} for this email before you joined. Claim ${count == 1 ? 'it' : 'them'} onto your Record and profile.',
    title: 'You have ${plural(count, 'certificate')} waiting',
    icon: Ph.envelopeSimple,
    action: ActButton(
      label: 'Claim',
      variant: SkButtonVariant.primary,
      done: "Claimed. They're being signed now and appear here in a minute.",
      run: (action) async {
        await ref.read(apiClientProvider).credentials.claimRecordEntries(ClaimRecordEntriesRequest(), headers: action.headers);
        ref.invalidate(recordProvider);
      },
    ),
  );
}

/// Reads the Record again while something on it is being signed, which takes under a minute.
class _Signing extends ConsumerStatefulWidget {
  const _Signing();

  @override
  ConsumerState<_Signing> createState() => _SigningState();
}

class _SigningState extends ConsumerState<_Signing> {
  static const _every = Duration(seconds: 8), _most = 30;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_every, (timer) {
      if (timer.tick >= _most) timer.cancel();
      ref.invalidate(recordProvider);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Text('Signing an entry. It usually takes under a minute.', style: context.skText.bodySm),
  );
}

class _EntryRow extends StatelessWidget {
  const _EntryRow(this.entry);

  final RecordEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final text = context.skText;
    final t = context.sk;
    final (IconData icon, Color ink) = switch (e.status) {
      'sealed' => (Ph.sealCheckFill, t.verified),
      'revoked' => (Ph.warningCircle, t.error),
      _ => (Ph.hourglass, t.textSecondary),
    };
    return Semantics(
      container: true,
      button: true,
      child: InkWell(
        onTap: () => showSkSheet<void>(context, title: e.title, builder: (context) => _EntryDetails(e)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 24, color: ink),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.issuer, style: text.caption),
                    Text(e.title, style: text.h4.copyWith(fontSize: 16, decoration: e.status == 'revoked' ? TextDecoration.lineThrough : null)),
                    if (e.line.isNotEmpty) Text(e.line, style: text.bodySm),
                    const SizedBox(height: 4),
                    Text([e.dateLabel, if (e.code.isNotEmpty) formatCode(e.code)].join(' · '), style: text.mono),
                    if (_tags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(spacing: 6, runSpacing: 4, children: _tags),
                      ),
                  ],
                ),
              ),
              Icon(Ph.caretRight, size: 18, color: t.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> get _tags => [
    switch (entry.status) {
      'awaiting' => const SkTag('Waiting for a second officer'),
      'pending' => const ToneTag('Signing', tone: Tone.info),
      'revoked' => const ToneTag('Revoked', tone: Tone.error),
      'superseded' => const SkTag('Superseded'),
      _ => const ToneTag('Sealed', tone: Tone.success),
    },
    if (entry.pinned) const SkTag('Pinned', icon: Ph.pushPin),
    if (entry.hidden) const SkTag('Hidden from your profile', icon: Ph.eyeSlash),
  ];
}

/// What the person can do with one entry (web's `EntryActions`).
class _EntryDetails extends ConsumerWidget {
  const _EntryDetails(this.opened);

  /// As it was when the sheet opened; what is shown follows the page behind it.
  final RecordEntry opened;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(recordProvider).value?.entries.where((e) => e.id == opened.id).firstOrNull ?? opened;
    final text = context.skText;
    final credentials = ref.read(apiClientProvider).credentials;
    Future<void> display(UserAction action, {required bool pinned, required bool hidden}) async {
      await credentials.setRecordDisplay(
        SetRecordDisplayRequest(entryId: e.id, pinned: pinned, hidden: hidden),
        headers: action.headers,
      );
      ref.invalidate(recordProvider);
      await settled(ref.read(recordProvider.future));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${e.issuer} · ${e.dateLabel}', style: text.bodySm),
        if (e.line.isNotEmpty) Text(e.line, style: text.body),
        if (e.sealed && e.signedAt != null) Text('Sealed ${dayAndTime(e.signedAt!)}', style: text.mono),
        if (e.supersededBy.isNotEmpty) Text('Superseded by ${formatCode(e.supersededBy)}', style: text.mono),
        if (e.status == 'revoked') ...[
          const SizedBox(height: 10),
          Notice(
            e.revokedLine,
            title: 'Revoked',
            icon: Ph.warningCircle,
            action: e.appealable ? const WebButton('Appeal', path: '/appeals') : null,
          ),
        ],
        if (e.sealed) ...[
          const SizedBox(height: 10),
          SavedSwitch(
            title: 'Show on your profile',
            subtitle: 'And on your share links',
            value: !e.hidden,
            save: (on, action) => display(action, pinned: false, hidden: !on),
          ),
          SavedSwitch(
            title: 'Pin as a highlight',
            subtitle: e.hidden ? 'Show it on your profile first' : 'Up to 3, at the top of your profile',
            value: e.pinned,
            enabled: !e.hidden,
            save: (on, action) => display(action, pinned: on, hidden: false),
          ),
          const SizedBox(height: 10),
          Text('Verify link', style: text.label),
          const SizedBox(height: 6),
          CopyAndShare('${ref.watch(appEnvProvider).webUrl.replace(path: '/verify/${e.code}')}'),
          const SizedBox(height: 10),
          const WebButton('Certificate', path: '/me/record'),
          if (e.society) ...[
            const SizedBox(height: 18),
            if (e.mistakeOpen) Text("Mistake reported. The society's officers have your note.", style: text.bodySm) else _ReportMistake(e.id),
          ],
        ],
      ],
    );
  }
}

class _ReportMistake extends ConsumerStatefulWidget {
  const _ReportMistake(this.entryId);

  final String entryId;

  @override
  ConsumerState<_ReportMistake> createState() => _ReportMistakeState();
}

class _ReportMistakeState extends ConsumerState<_ReportMistake> with Submits {
  final _note = TextEditingController();
  final _action = UserAction();
  bool _open = false;
  String? _short;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final note = _note.text.trim();
    setState(() => _short = note.length < 10 ? 'Say what is wrong in at least 10 characters.' : null);
    if (_short != null) return;
    final credentials = ref.read(apiClientProvider).credentials;
    final sent = await submit(
      () => credentials.reportRecordMistake(
        ReportRecordMistakeRequest(entryId: widget.entryId, note: note),
        headers: _action.headers,
      ),
    );
    if (sent) ref.invalidate(recordProvider);
  }

  @override
  Widget build(BuildContext context) {
    if (!_open) return SkButton(label: 'Report a mistake', variant: SkButtonVariant.ghost, icon: Ph.flag, onPressed: () => setState(() => _open = true));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("The society's officers see your note. If they correct it, a new entry replaces this one and this code reads \"superseded\".", style: context.skText.bodySm),
        const SizedBox(height: 10),
        SkField(label: 'What is wrong?', controller: _note, minLines: 3, maxLines: 6, maxLength: 1000, error: _short, textCapitalization: TextCapitalization.sentences),
        const SizedBox(height: 8),
        if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 10)],
        SkButton(label: 'Send to the society', loading: busy, onPressed: _send),
      ],
    );
  }
}

/// Moves certificates issued to another of the person's addresses here, once a code proves it is theirs.
class ClaimAnotherEmail extends ConsumerStatefulWidget {
  const ClaimAnotherEmail({super.key});

  @override
  ConsumerState<ClaimAnotherEmail> createState() => _ClaimAnotherEmailState();
}

class _ClaimAnotherEmailState extends ConsumerState<ClaimAnotherEmail> with Submits {
  final _email = TextEditingController(), _code = TextEditingController();
  bool _open = false;
  String? _wrong, _challenge, _done;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _address => _email.text.trim().toLowerCase();

  Future<void> _sendCode() async {
    setState(() => _wrong = emailError(_address));
    if (_wrong != null) return;
    final credentials = ref.read(apiClientProvider).credentials;
    String? challenge;
    if (!await submit(() async => challenge = (await credentials.startClaimEmail(StartClaimEmailRequest(email: _address), headers: UserAction().headers)).challengeId)) return;
    _code.clear();
    setState(() => _challenge = challenge);
  }

  Future<void> _confirm() async {
    if (_code.text.length != 6) return;
    final credentials = ref.read(apiClientProvider).credentials;
    var claimed = 0;
    final worked = await submit(
      () async => claimed = (await credentials.confirmClaimEmail(
        ConfirmClaimEmailRequest(challengeId: _challenge, email: _address, code: _code.text),
        headers: UserAction().headers,
      )).claimed,
    );
    if (!worked) return;
    ref.invalidate(recordProvider);
    setState(() {
      _challenge = null;
      _open = false;
      _done = claimed > 0
          ? '${plural(claimed, 'certificate')} added to your Record. They are being signed now and appear in a minute.'
          : 'Address verified. No certificates were waiting there, and any event registrations under it are now yours.';
      _email.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    return SkCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text('Claim with another email', style: text.h4)),
          const SizedBox(height: 4),
          Text('Registered for an event as a guest with Gmail or another address? Verify that email to move its certificates and tickets to your account.', style: text.bodySm),
          const SizedBox(height: 12),
          if (_done != null) ...[AuthAlert(_done!, tone: AlertTone.success), const SizedBox(height: 12)],
          if (!_open)
            SkButton(
              label: 'Verify another email',
              variant: SkButtonVariant.secondary,
              onPressed: () => setState(() {
                _open = true;
                _done = null;
              }),
            )
          else if (_challenge == null) ...[
            SkField(
              label: 'Email used at the event',
              controller: _email,
              hint: 'you@gmail.com',
              error: _wrong,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendCode(),
            ),
            const SizedBox(height: 12),
            if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 12)],
            SkButton(label: 'Send 6-digit code', loading: busy, onPressed: _sendCode),
          ] else ...[
            Text('Enter the 6-digit code sent to $_address. It works for 15 minutes.', style: text.bodySm),
            const SizedBox(height: 10),
            CodeField(label: 'Verification code', controller: _code, onComplete: _confirm, error: problem == null ? null : ApiFailure.from(problem!).message),
            const SizedBox(height: 12),
            SkButton(label: 'Verify and claim', loading: busy, onPressed: _confirm),
            const SizedBox(height: 4),
            SkButton(
              label: 'Use another email',
              variant: SkButtonVariant.ghost,
              onPressed: busy
                  ? null
                  : () => setState(() {
                      _challenge = null;
                      problem = null;
                    }),
            ),
          ],
        ],
      ),
    );
  }
}
