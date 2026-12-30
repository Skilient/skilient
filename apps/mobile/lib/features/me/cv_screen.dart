import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/me/cv_data.dart';
import 'package:skilient/features/me/record_data.dart' show formatCode;
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/features/me/shared/phone_data.dart' show clockProvider;
import 'package:skilient/features/me/shared/share_links.dart';
import 'package:skilient/gen/skilient/credentials/v1/credentials.pb.dart' show CreateCvShareLinkRequest, IssueCvRequest, RevokeCvShareLinkRequest;
import 'package:skilient/providers.dart';

/// /me/cv: the signed CV as it reads today, and its share links. Editing it, its PDF and revoking a version are on the
/// website.
class CvScreen extends ConsumerWidget {
  const CvScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cv = ref.watch(cvProvider);
    return ListPage(
      title: 'Your verified CV',
      onRefresh: () {
        ref.invalidate(cvProvider);
        return settled(ref.read(cvProvider.future));
      },
      children: [
        if (cv.error is CvNotEligible && !cv.hasValue)
          const SkEmpty(icon: Ph.fileText, title: 'Your CV starts after onboarding', description: 'Verified CVs are for students who finished onboarding.')
        else
          SkAsync(value: cv, onRetry: () => ref.invalidate(cvProvider), loading: (_) => const BlocksLoading([520, 120]), builder: (context, cv) => _Cv(cv)),
      ],
    );
  }
}

class _Cv extends ConsumerWidget {
  const _Cv(this.cv);

  final MyCv cv;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.skText;
    final latest = cv.latest;
    final revoked = latest.revokedAt != null;
    final credentials = ref.read(apiClientProvider).credentials;
    final site = ref.watch(appEnvProvider).webUrl;
    Future<void> issue(String how, UserAction action) async {
      await credentials.issueCv(IssueCvRequest(action: how), headers: action.headers);
      ref.invalidate(cvProvider);
      await settled(ref.read(cvProvider.future));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Built from your verified work and signed by Skilient. Anyone can verify code ${formatCode(latest.code)}, issued ${latest.issuedLabel}.', style: text.bodySm),
        const SizedBox(height: 14),
        if (revoked || latest.snapshot == null)
          Notice(
            'Checking its code shows Revoked, and share links stop working.${latest.revokedBy == 'owner' ? ' Issue the same content under a new code to turn them back on.' : ''}',
            title: 'Your newest version is revoked',
            icon: Ph.warningCircle,
            action: latest.revokedBy == 'owner'
                ? ActButton(label: 'Issue under a new code', variant: SkButtonVariant.primary, done: 'Your CV has a new code.', run: (action) => issue('reissue', action))
                : null,
          )
        else
          CvPaper(CvPaperText(latest, site)),
        const SizedBox(height: 14),
        const WebButton('Edit it or get the PDF', path: '/me/cv', expand: true),
        const Heading('Updates'),
        SkCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Your CV refreshes on ${nextRefreshLabel(ref.watch(clockProvider)())} with the month's new work, if anything changed. Each refresh gets a new code; older codes show Superseded.",
                style: text.bodySm,
              ),
              const SizedBox(height: 8),
              Text('Views through your links: ${cv.viewsLast30} in the last 30 days, ${cv.viewsTotal} in all.', style: text.bodySm),
              if (cv.canRefresh && !revoked) ...[
                const SizedBox(height: 12),
                ActButton(label: 'Refresh now', done: 'Your CV is up to date.', run: (action) => issue('refresh', action)),
              ],
            ],
          ),
        ),
        const Heading('Share links'),
        SkCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                cv.spark
                    ? 'Up to 10 active share links, including links with no expiry.'
                    : '1 active expiring share link at Raw; up to 10, including links with no expiry, from Spark.',
                style: text.bodySm,
              ),
              if (cv.onlyMe) ...[const SizedBox(height: 8), Text('Your CV is set to "Only me", so these links are paused.', style: text.label)],
              const SizedBox(height: 12),
              ShareLinks(
                links: cv.links,
                hint: 'For Systems Ltd',
                lasting: cv.spark,
                most: cv.spark ? 10 : 1,
                full: cv.spark
                    ? 'You have 10 active links. Revoke one to make another.'
                    : 'You have 1 active share link, the limit at Raw. Revoke it to make another, or reach Spark for up to 10.',
                revoked: 'Anyone with this link will no longer be able to view your CV.',
                create: (label, days, action) async {
                  final link = await credentials.createCvShareLink(
                    CreateCvShareLinkRequest(label: label, days: days),
                    headers: action.headers,
                  );
                  if (context.mounted) ref.invalidate(cvProvider);
                  return '${site.replace(path: '/cv/${cv.username.isEmpty ? 'me' : cv.username}', queryParameters: {'t': link.token})}';
                },
                revoke: (link, action) async {
                  await credentials.revokeCvShareLink(RevokeCvShareLinkRequest(linkId: link.id), headers: action.headers);
                  ref.invalidate(cvProvider);
                },
              ),
            ],
          ),
        ),
        const Heading('Versions'),
        RowsCard(
          children: [
            for (final (i, v) in cv.versions.indexed)
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(formatCode(v.code), style: text.mono.copyWith(fontSize: 15, color: context.sk.textPrimary)),
                          Text(['Version ${v.version}', 'issued ${v.issuedLabel}', if (v.revokedAt != null) v.revokedLabel].join(' · '), style: text.caption),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (v.revokedAt != null)
                      const ToneTag('Revoked', tone: Tone.error)
                    else if (i == 0)
                      const ToneTag('Current', tone: Tone.success)
                    else
                      const SkTag('Superseded'),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The CV as a sheet of paper, light in both themes like a printed page (web's `CvPaper`).
class CvPaper extends StatelessWidget {
  const CvPaper(this.cv, {super.key});

  final CvPaperText cv;

  static const _ink = Color(0xFF0E0D0B), _muted = Color(0xFF55524C), _accent = Color(0xFFC03910), _rule = Color(0xFFD9D5CE);

  @override
  Widget build(BuildContext context) {
    final body = context.skText.body.copyWith(fontSize: 14, height: 1.45, color: _ink);
    final muted = body.copyWith(color: _muted);
    final strong = body.copyWith(fontWeight: FontWeight.w600);
    final heading = context.skText.belief.copyWith(fontWeight: FontWeight.w600, color: _ink);
    Widget line(CvLine line) => Text.rich(
      TextSpan(
        children: [
          if (line.strong.isNotEmpty) TextSpan(text: line.strong, style: strong),
          TextSpan(text: line.text),
        ],
      ),
      style: body,
    );
    Widget bullet(Widget child) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: SizedBox(width: 16, child: Text('•', style: body)),
          ),
          Expanded(child: child),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(SkRadii.md),
        border: Border.all(color: context.sk.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(cv.name, style: heading.copyWith(fontSize: 27, height: 1.15))),
          for (final line in [cv.about, cv.standing, cv.contact])
            if (line.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(line, style: muted),
              ),
          for (final section in cv.sections) ...[
            Container(
              margin: const EdgeInsets.only(top: 18, bottom: 6),
              padding: const EdgeInsets.only(bottom: 3),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _accent, width: 2)),
              ),
              child: Semantics(header: true, child: Text(section.heading, style: heading.copyWith(fontSize: 18, height: 1.25))),
            ),
            for (final l in section.lines) section.bullets ? bullet(line(l)) : Padding(padding: const EdgeInsets.only(top: 3), child: line(l)),
            for (final p in section.projects) ...[
              const SizedBox(height: 8),
              Text(p.title, style: strong.copyWith(fontSize: 15)),
              Text(p.dates, style: muted),
              Text(p.meta, style: muted),
              if (p.description.isNotEmpty) Text(p.description, style: body),
              for (final h in p.highlights) bullet(Text(h, style: body)),
              if (p.skills.isNotEmpty) Text(p.skills, style: body),
            ],
          ],
          Container(
            margin: const EdgeInsets.only(top: 24),
            padding: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: _rule)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: Text('${cv.issued}\nEvidence for every item: ${cv.verifyUrl}', style: muted.copyWith(fontSize: 12))),
                const SizedBox(width: 12),
                Semantics(
                  container: true,
                  label: 'QR code of the verify link',
                  excludeSemantics: true,
                  image: true,
                  child: QrImageView(
                    data: cv.verifyUrl,
                    size: 84,
                    padding: EdgeInsets.zero,
                    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
                    dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
