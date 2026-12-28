import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/config/app_config.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart' show CurrentAgreementVersionRequest, CurrentAgreementVersionResponse;
import 'package:skilient/providers.dart';

const agreementName = 'Skilient User Agreement and Privacy Notice';

/// The published agreement with its text.
final agreementProvider = FutureProvider<CurrentAgreementVersionResponse>(
  (ref) => ref.watch(apiClientProvider).identity.currentAgreementVersion(CurrentAgreementVersionRequest(withText: true)),
);

/// Which parts don't apply while a portal is closed (web's `agreementPortalNotice`); null when both are open.
String? agreementPortalNotice(AppConfig? config) {
  final recruiter = config?.recruiterPortal ?? false;
  final university = config?.universityPortal ?? false;
  if (!recruiter && !university) {
    return 'Right now Skilient is open to students only. Sections below about recruiter accounts, recruiter visibility and university portals do not apply while those portals are off.';
  }
  if (!recruiter) {
    return "Recruiter accounts aren't open on Skilient right now. Sections below about recruiter accounts and recruiter visibility do not apply while that portal is off.";
  }
  if (!university) {
    return "University portals aren't open on Skilient right now. Sections below about university accounts and student records do not apply while that portal is off.";
  }
  return null;
}

/// The agreement's text: "## " headings and plain paragraphs, as web renders it.
class AgreementText extends ConsumerWidget {
  const AgreementText(this.markdown, {super.key});

  final String markdown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = agreementPortalNotice(ref.watch(appConfigProvider));
    final blocks = markdown.split(RegExp(r'\n{2,}')).map((b) => b.trim()).where((b) => b.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (notice != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AuthAlert(notice, tone: AlertTone.note),
          ),
        for (final block in blocks)
          if (block.startsWith('## '))
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              child: Semantics(header: true, child: Text(block.substring(3), style: context.skText.h4)),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(block, style: context.skText.body.copyWith(color: context.sk.textSecondary)),
            ),
      ],
    );
  }
}

/// Opens the agreement over the page, to read before agreeing.
Future<void> showAgreement(BuildContext context) => showSkSheet<void>(
  context,
  title: 'User Agreement',
  builder: (context) => Consumer(
    builder: (context, ref, _) => SkAsync(
      value: ref.watch(agreementProvider),
      onRetry: () => ref.invalidate(agreementProvider),
      loading: (_) => const AgreementSkeleton(),
      builder: (context, agreement) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (agreement.version > 0) Text('Version ${agreement.version}', style: context.skText.mono),
          const SizedBox(height: 12),
          AgreementText(agreement.bodyMd),
        ],
      ),
    ),
  ),
);

class AgreementSkeleton extends StatelessWidget {
  const AgreementSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final width in const [160.0, null, null, 240.0, null, null, 200.0])
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SkSkeleton(width: width),
        ),
    ],
  );
}

/// The tick a new account needs, with the text one press away.
class AgreementTick extends StatelessWidget {
  const AgreementTick({super.key, required this.value, required this.onChanged, this.label = 'I agree to the $agreementName.', this.error});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TickRow(label: label, value: value, onChanged: onChanged, error: error),
      Padding(
        padding: const EdgeInsets.only(left: 44),
        child: AuthLink('Read the agreement', dense: true, onPressed: () => showAgreement(context)),
      ),
    ],
  );
}
