import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show Submits;
import 'package:skilient/features/auth/widgets/auth_frame.dart' show AuthAlert;
import 'package:skilient/features/me/me_screen.dart' show SignOutButton, meProvider;
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart' show MyAccountRequest, MyAccountResponse, RequestAccountDeletionRequest;
import 'package:skilient/providers.dart';

final accountProvider = FutureProvider.autoDispose<MyAccountResponse>((ref) => ref.watch(apiClientProvider).identity.myAccount(MyAccountRequest()));

/// /settings/account.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListPage(
    title: 'Account',
    onRefresh: () {
      ref.invalidate(accountProvider);
      return settled(ref.read(accountProvider.future));
    },
    children: [
      SkAsync(
        value: ref.watch(accountProvider),
        onRetry: () => ref.invalidate(accountProvider),
        loading: (_) => const BlocksLoading([90]),
        builder: (context, account) => SkCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Email', style: context.skText.label),
              const SizedBox(height: 4),
              Text(account.email, style: context.skText.body),
              const SizedBox(height: 6),
              Text('This is how Skilient knows where you study.', style: context.skText.bodySm),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      RowsCard(
        children: [
          OpenRow(icon: Ph.deviceMobile, title: 'Signed-in devices', subtitle: 'See them, and sign the others out', onTap: () => context.push('/settings/security')),
          OpenRow(icon: Ph.trash, title: 'Delete account', subtitle: 'After a 14-day cooling-off', danger: true, onTap: () => context.push('/settings/account/delete')),
        ],
      ),
      const SizedBox(height: 24),
      const SignOutButton(),
    ],
  );
}

/// /settings/account/delete: what goes, and the 14 days in which it can still be undone. The router then holds the
/// account on the page that cancels it.
class DeleteAccountScreen extends ConsumerWidget {
  const DeleteAccountScreen({super.key});

  static const _what = [
    "You get 14 days. During them your account can't be used, and you can cancel when you sign in.",
    'After that your profile, posts, messages, endorsements you gave, credentials and score are permanently deleted.',
    'Ventures you own pass to your longest-standing teammate; ventures with no one else on the team are deleted.',
    'Your signed CVs are revoked, so anyone who verifies one sees that it no longer holds.',
    "Records that mention you in other people's history keep no name or link back to you.",
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListPage(
    title: 'Delete account',
    children: [
      const Heading('What happens', top: 0),
      for (final line in _what)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: SizedBox(width: 18, child: Text('•', style: context.skText.body)),
              ),
              Expanded(child: Text(line, style: context.skText.body)),
            ],
          ),
        ),
      Text('There is no data export at launch.', style: context.skText.bodySm),
      const SizedBox(height: 20),
      SkAsync(
        value: ref.watch(meProvider),
        onRetry: () => ref.invalidate(meProvider),
        loading: (_) => const BlocksLoading([170]),
        builder: (context, me) => _DeleteForm(me.username),
      ),
    ],
  );
}

class _DeleteForm extends ConsumerStatefulWidget {
  const _DeleteForm(this.username);

  final String username;

  @override
  ConsumerState<_DeleteForm> createState() => _DeleteFormState();
}

class _DeleteFormState extends ConsumerState<_DeleteForm> with Submits {
  final _typed = TextEditingController();
  final _action = UserAction();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  bool get _matches => widget.username.isNotEmpty && _typed.text.trim().toLowerCase() == widget.username;

  Future<void> _delete() async {
    final identity = ref.read(apiClientProvider).identity;
    final auth = ref.read(authRepositoryProvider);
    await submit(() async {
      await identity.requestAccountDeletion(RequestAccountDeletionRequest(), headers: _action.headers);
      await auth.refreshGate();
    });
  }

  @override
  Widget build(BuildContext context) => SkCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text('Delete my account', style: context.skText.h4)),
        const SizedBox(height: 12),
        SkField(label: 'Type your username, ${widget.username}, to confirm', controller: _typed, keyboardType: TextInputType.visiblePassword, onChanged: (_) => setState(() {})),
        const SizedBox(height: 14),
        if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 12)],
        SkButton(label: 'Start the 14-day countdown', variant: SkButtonVariant.danger, loading: busy, onPressed: _matches ? _delete : null),
      ],
    ),
  );
}
