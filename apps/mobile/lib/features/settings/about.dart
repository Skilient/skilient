import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/agreement_text.dart' show showAgreement;
import 'package:skilient/features/auth/widgets/auth_frame.dart' show SkilientLogo;
import 'package:skilient/features/me/shared/parts.dart';

/// "0.1.0 (12)".
final appVersionProvider = FutureProvider<String>((ref) async {
  final app = await PackageInfo.fromPlatform();
  return '${app.version} (${app.buildNumber})';
});

/// /settings/about.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionProvider).value;
    return ListPage(
      title: 'About',
      children: [
        const SizedBox(height: 12),
        const Center(child: SkilientLogo(height: 34)),
        const SizedBox(height: 10),
        Text(version == null ? 'Skilient for Android' : 'Version $version', textAlign: TextAlign.center, style: context.skText.mono),
        const SizedBox(height: 24),
        RowsCard(
          children: [
            OpenRow(icon: Ph.fileText, title: 'User agreement', subtitle: 'The terms you accepted', onTap: () => showAgreement(context)),
            const OpenRow(icon: Ph.lockSimple, title: 'Privacy notice', web: '/privacy'),
            OpenRow(
              icon: Ph.code,
              title: 'Licences',
              subtitle: 'The open-source software in this app',
              onTap: () => showLicensePage(context: context, applicationName: 'Skilient', applicationVersion: version),
            ),
            const OpenRow(icon: Ph.chatCircleText, title: 'Feedback', web: '/feedback?from=/settings'),
          ],
        ),
      ],
    );
  }
}
