import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/me/me_screen.dart' show SignOutButton;
import 'package:skilient/features/me/shared/parts.dart';

/// /settings.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(String section) => context.push('/settings/$section');
    return ListPage(
      title: 'Settings',
      children: [
        RowsCard(
          children: [
            OpenRow(icon: Ph.identificationCard, title: 'Edit profile', subtitle: 'Your photos, name and what others see', onTap: () => open('profile')),
            OpenRow(icon: Ph.userCircle, title: 'Account', subtitle: 'Your email, and deleting your account', onTap: () => open('account')),
            OpenRow(icon: Ph.shieldCheck, title: 'Security', subtitle: 'Password, two-factor and signed-in devices', onTap: () => open('security')),
            OpenRow(icon: Ph.lockSimple, title: 'Privacy', subtitle: 'Who sees you, leaderboards and blocked people', onTap: () => open('privacy')),
            OpenRow(icon: Ph.chatsCircle, title: 'Chat', subtitle: 'Who can message you, activity and read receipts', onTap: () => open('chat')),
            OpenRow(icon: Ph.bell, title: 'Notifications', subtitle: 'This phone, and your email', onTap: () => open('notifications')),
            OpenRow(icon: Ph.moon, title: 'Appearance', subtitle: 'Light or dark', onTap: () => open('appearance')),
            OpenRow(icon: Ph.info, title: 'About', subtitle: 'Version, agreement and licences', onTap: () => open('about')),
          ],
        ),
        const Heading('On skilient.com'),
        const RowsCard(
          children: [
            OpenRow(icon: Ph.githubLogo, title: 'GitHub', web: '/settings/github'),
            OpenRow(icon: Ph.creditCard, title: 'Billing', web: '/settings/billing'),
            OpenRow(icon: Ph.scales, title: 'Appeals', web: '/appeals'),
          ],
        ),
        const SizedBox(height: 24),
        const SignOutButton(),
      ],
    );
  }
}
