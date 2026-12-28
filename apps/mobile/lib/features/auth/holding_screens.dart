import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/auth_state.dart';
import 'package:skilient/features/auth/mfa_screen.dart' show SignOutLink;
import 'package:skilient/features/auth/widgets/agreement_text.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/gen/skilient/identity/v1/identity.pb.dart' show AcceptAgreementRequest, CancelAccountDeletionRequest, CurrentAgreementVersionResponse, GetGateStateRequest;
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show GetMyProfileRequest;
import 'package:skilient/providers.dart';

/// Whether this account accepted an earlier version: then the page is about what changed.
final _acceptedBeforeProvider = FutureProvider.autoDispose<bool>(
  (ref) async => (await ref.watch(apiClientProvider).identity.getGateState(GetGateStateRequest())).hasAcceptedBefore,
);

/// /agreement: holds someone until they accept the current version (a first sign-in with Google, or a new version).
class AgreementScreen extends ConsumerStatefulWidget {
  const AgreementScreen({super.key});

  @override
  ConsumerState<AgreementScreen> createState() => _AgreementScreenState();
}

class _AgreementScreenState extends ConsumerState<AgreementScreen> with Submits {
  /// Said above the text after a newer version replaced the one that was open.
  bool _newer = false;

  Future<void> _accept(int version) async {
    final api = ref.read(apiClientProvider);
    final auth = ref.read(authRepositoryProvider);
    final action = UserAction();
    final accepted = await submit(() async {
      await api.identity.acceptAgreement(AcceptAgreementRequest(version: version), headers: action.headers);
      await auth.refreshGate();
    });
    if (accepted || !mounted || problem == null || ApiFailure.from(problem!).kind != FailureKind.refused) return;
    // Identity only refuses a version that is no longer the current one.
    setState(() {
      problem = null;
      _newer = true;
    });
    ref.invalidate(agreementProvider);
  }

  /// Nothing to accept: ask again where this account stands.
  Future<void> _carryOn() => submit(ref.read(authRepositoryProvider).refreshGate);

  @override
  Widget build(BuildContext context) {
    final agreement = ref.watch(agreementProvider);
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, centerTitle: true, title: const SkilientLogo()),
      body: SafeArea(
        top: false,
        child: SkAsync(
          value: agreement,
          onRetry: () => ref.invalidate(agreementProvider),
          loading: (_) => const Padding(padding: EdgeInsets.all(20), child: AgreementSkeleton()),
          builder: _content,
        ),
      ),
      // With nothing to accept on the page, this is still the way out.
      bottomNavigationBar: (agreement.value?.version ?? 0) > 0
          ? null
          : const SafeArea(
              child: Padding(padding: EdgeInsets.all(12), child: SignOutLink()),
            ),
    );
  }

  Widget _content(BuildContext context, CurrentAgreementVersionResponse agreement) {
    final text = context.skText;
    if (agreement.version == 0) {
      return SkEmpty(title: "There's no agreement to accept right now.", icon: Ph.fileText, actionLabel: 'Continue', onAction: busy ? null : _carryOn);
    }
    // Unknown until it has loaded, and if that fails: the first-time wording fits both.
    final isUpdate = ref.watch(_acceptedBeforeProvider).value ?? false;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            children: [
              Semantics(header: true, child: Text(isUpdate ? "We've updated our User Agreement" : agreement.title, style: text.h1)),
              const SizedBox(height: 8),
              Text(
                isUpdate ? 'Read what changed, then accept to keep using Skilient.' : 'Accept the User Agreement and Privacy Notice to finish setting up your account.',
                style: text.body.copyWith(color: context.sk.textSecondary),
              ),
              const SizedBox(height: 16),
              if (_newer) ...[const AuthAlert('A newer version was just published. Read it, then accept.', tone: AlertTone.note), const SizedBox(height: 16)],
              if (isUpdate && agreement.summaryMd.isNotEmpty) ...[
                SkCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(header: true, child: Text('What changed', style: text.h4)),
                      const SizedBox(height: 6),
                      Text(agreement.summaryMd, style: text.body.copyWith(color: context.sk.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SkCard(child: AgreementText(agreement.bodyMd)),
              const SizedBox(height: 16),
              Text(
                "Don't agree? You can delete your account on the website. Deleting starts a 14-day cooling-off period during which your account is paused and you can still cancel.",
                style: text.bodySm,
              ),
              AuthLink('Delete your account', dense: true, onPressed: () => ref.read(webOpenerProvider).open('/settings/account/delete')),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.sk.bgElevated,
            border: Border(top: BorderSide(color: context.sk.borderDefault)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (problem != null) ...[
                  AuthAlert.failure(ApiFailure.from(problem!), message: ApiFailure.from(problem!).kind == FailureKind.offline ? null : "Couldn't save your acceptance. Try again."),
                  const SizedBox(height: 12),
                ],
                SkButton(label: 'I agree', expand: true, loading: busy, onPressed: () => _accept(agreement.version)),
                const SizedBox(height: 4),
                SignOutLink(label: 'Not now, sign out', enabled: !busy),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// /use-website: an account that isn't a student's. Its portal is on the website.
class UseWebsiteScreen extends ConsumerWidget {
  const UseWebsiteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AuthFrame(
    title: 'Your account works on the website',
    description: const Text('This app is for students. Recruiter, organiser and university accounts are on skilient.com.'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkButton(label: 'Open skilient.com', icon: Ph.arrowSquareOut, expand: true, onPressed: () => ref.read(webOpenerProvider).open('/')),
        const SizedBox(height: 8),
        const SignOutLink(),
      ],
    ),
  );
}

final _deleteAfterProvider = FutureProvider.autoDispose<DateTime?>((ref) async {
  final profile = await ref.watch(apiClientProvider).people.getMyProfile(GetMyProfileRequest());
  return DateTime.tryParse(profile.deleteAfter);
});

/// "Monday 11 January 2027", on Pakistan's calendar (UTC+5 all year), as web says it.
String deletionDay(DateTime at) => DateFormat('EEEE d MMMM y').format(at.toUtc().add(const Duration(hours: 5)));

/// /account-deleting: the 14 days in which a deletion can still be cancelled.
class AccountDeletingScreen extends ConsumerStatefulWidget {
  const AccountDeletingScreen({super.key});

  @override
  ConsumerState<AccountDeletingScreen> createState() => _AccountDeletingScreenState();
}

class _AccountDeletingScreenState extends ConsumerState<AccountDeletingScreen> with Submits {
  Future<void> _keep() async {
    final api = ref.read(apiClientProvider);
    final auth = ref.read(authRepositoryProvider);
    final action = UserAction();
    await submit(() async {
      await api.identity.cancelAccountDeletion(CancelAccountDeletionRequest(), headers: action.headers);
      await auth.refreshGate();
    });
  }

  @override
  Widget build(BuildContext context) => AuthFrame(
    title: 'Your account is scheduled for deletion',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkAsync(
          value: ref.watch(_deleteAfterProvider),
          onRetry: () => ref.invalidate(_deleteAfterProvider),
          loading: (_) => const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [SkSkeleton(), SizedBox(height: 10), SkSkeleton(), SizedBox(height: 10), SkSkeleton(width: 200)],
          ),
          builder: (context, day) => Text.rich(
            TextSpan(
              children: [
                TextSpan(text: day == null ? 'It will be permanently deleted soon.' : 'It will be permanently deleted on '),
                if (day != null)
                  TextSpan(
                    text: deletionDay(day),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                TextSpan(text: "${day == null ? '' : '.'} Until then it can't be used, and nobody else is told. Changed your mind? Keep it and everything is back as it was."),
              ],
            ),
            style: context.skText.body,
          ),
        ),
        const SizedBox(height: 20),
        if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 16)],
        SkButton(label: 'Keep my account', expand: true, loading: busy, onPressed: _keep),
        const SizedBox(height: 8),
        SignOutLink(enabled: !busy),
      ],
    ),
  );
}
