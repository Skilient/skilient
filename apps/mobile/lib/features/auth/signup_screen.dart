import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/auth_rules.dart';
import 'package:skilient/features/auth/auth_state.dart';
import 'package:skilient/features/auth/signin_screen.dart' show humanCheckMessage;
import 'package:skilient/features/auth/universities.dart';
import 'package:skilient/features/auth/widgets/agreement_text.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/auth/widgets/auth_frame.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show University;
import 'package:skilient/providers.dart';

/// /signup: a new student account (web's `SignupForm`).
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> with Submits {
  final _name = TextEditingController();
  final _password = TextEditingController();
  bool _agreed = false;
  bool _google = false;

  /// The university picked when several share the address's domain.
  University? _university;

  /// The choices the server asked to pick from, for when the directory hasn't loaded.
  List<University> _offered = const [];

  /// By field: name, email, university, password, agreement.
  Map<String, String> _errors = const {};

  /// The refusal behind `_errors['email']`, which decides what to offer beside it.
  String _emailReason = '';

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  void _emailChanged() => setState(() {
    _university = null;
    _offered = const [];
    _errors = {..._errors}..remove('email');
    _emailReason = '';
  });

  Future<void> _create() async {
    final email = ref.read(typedEmailProvider);
    final checks = {
      'name': ?nameError(_name.text),
      'email': ?emailError(email),
      'password': ?newPasswordError(_password.text),
      if (!_agreed) 'agreement': 'Accept the User Agreement and Privacy Notice to continue.',
    };
    setState(() {
      _errors = checks;
      _emailReason = '';
      _google = false;
    });
    if (checks.isNotEmpty) return;
    final address = normalizeEmail(email);
    final pending = ref.read(pendingEmailProvider.notifier);
    final cooldown = ref.read(cooldownProvider('verify $address').notifier);
    final sent = await submit(
      () => ref.read(authRepositoryProvider).signUp(fullName: _name.text.trim(), email: address, password: _password.text, universityId: _university?.id ?? ''),
    );
    if (sent) {
      TextInput.finishAutofillContext();
      pending.set(address);
      cooldown.start(resendSeconds);
      if (mounted) await context.push('/signup/verify');
      return;
    }
    if (!mounted || problem == null) return;
    final failure = ApiFailure.from(problem!);
    if (failure.reason == 'choose_university') return _offerUniversities(address);
    final field = switch (failure.reason) {
      'breached_password' => 'password',
      'already_registered' || 'invalid_email' || 'personal_email' || 'university_not_on_skilient' || 'wrong_university' || 'role_not_open' || 'signup_refused' => 'email',
      _ => null,
    };
    // The gateway names the fields it refused; what this form checks itself can't be among them, short of a newer rule.
    final refused = failure.reason == 'invalid_input' ? {for (final name in failure.values) ?_fieldNames['$name']: 'Check this.'} : const <String, String>{};
    if (field == null && refused.isEmpty) return;
    setState(() {
      problem = null;
      _errors = field == null ? refused : {field: failure.message};
      _emailReason = field == 'email' ? failure.reason : '';
    });
  }

  static const _fieldNames = {'full_name': 'name', 'email': 'email', 'password': 'password', 'university_id': 'university', 'accept_agreement': 'agreement'};

  Future<void> _offerUniversities(String email) async {
    final api = ref.read(apiClientProvider);
    var owners = const <University>[];
    if (!await submit(() async => owners = await universitiesFor(api, email)) || !mounted) return;
    setState(() {
      _offered = owners;
      _errors = const {'university': 'Choose your university.'};
    });
  }

  Future<void> _continueWithGoogle() async {
    setState(() {
      _errors = _agreed ? const {} : const {'agreement': 'Accept the User Agreement to continue.'};
      _google = true;
    });
    if (!_agreed) return;
    await submit(() => ref.read(authRepositoryProvider).signInWithGoogle(acceptAgreement: true));
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(typedEmailProvider);
    final directory = ref.watch(universityDirectoryProvider).value;
    final detection = directory?.detect(email) ?? const Detection(DetectionKind.none);
    final owners = _offered.isNotEmpty ? _offered : (detection.kind == DetectionKind.match ? detection.universities : const <University>[]);
    final notHere = detection.kind == DetectionKind.unknown || detection.kind == DetectionKind.notLive || _emailReason == 'university_not_on_skilient';
    final suggested = notHere ? directory?.closest(emailDomain(email) ?? '') : null;
    final failure = problem == null ? null : ApiFailure.from(problem!);
    const gap = SizedBox(height: 16);

    return AuthFrame(
      title: 'Join Skilient',
      description: const Text("Sign up with your university email. We'll send a code to confirm it."),
      footer: Center(child: AuthLink('Already have an account? Sign in', onPressed: busy ? null : () => swapPage(context, '/signin'))),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (failure != null) ...[
              failure.reason == 'captcha_required'
                  ? AuthAlert.failure(failure, message: humanCheckMessage, actionLabel: 'Open skilient.com', onAction: () => ref.read(webOpenerProvider).open('/signup'))
                  : AuthAlert.failure(failure),
              gap,
            ],
            SkField(
              label: 'Full name',
              controller: _name,
              error: _errors['name'],
              autofillHints: const [AutofillHints.name],
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              inputFormatters: [LengthLimitingTextInputFormatter(60)],
            ),
            gap,
            EmailField(hint: 'you@university.edu.pk', error: _errors['email'] ?? detection.message, textInputAction: TextInputAction.next, onChanged: _emailChanged),
            if (_emailReason == 'already_registered') AuthLink('Sign in with this email', dense: true, onPressed: () => swapPage(context, '/signin')),
            if (notHere) ...[
              if (suggested != null)
                AuthLink(
                  'Did you mean @$suggested?',
                  dense: true,
                  onPressed: () {
                    ref.read(typedEmailProvider.notifier).set('${email.split('@').first.trim()}@$suggested');
                    _emailChanged();
                  },
                ),
              AuthLink(
                'Request your university',
                dense: true,
                onPressed: () => ref.read(webOpenerProvider).open(Uri(path: '/request-university', queryParameters: {'email': email.trim()}).toString()),
              ),
            ],
            if (owners.length == 1) ...[const SizedBox(height: 8), _SigningUpAs(owners.single.name, domain: detection.domain)],
            if (owners.length > 1) ...[
              gap,
              PickField<University>(
                label: 'Your university',
                placeholder: 'Choose your university',
                help: 'More than one university uses this email domain.',
                error: _errors['university'],
                options: owners,
                optionLabel: (u) => u.name,
                value: _university,
                onChanged: (u) => setState(() {
                  _university = u;
                  _errors = {..._errors}..remove('university');
                }),
              ),
            ],
            gap,
            PasswordField(controller: _password, isNew: true, meter: true, error: _errors['password'], textInputAction: TextInputAction.done),
            gap,
            AgreementTick(
              value: _agreed,
              error: _errors['agreement'],
              onChanged: busy
                  ? null
                  : (agreed) => setState(() {
                      _agreed = agreed;
                      _errors = {..._errors}..remove('agreement');
                    }),
            ),
            const SizedBox(height: 12),
            SkButton(label: 'Create account', expand: true, loading: busy && !_google, onPressed: busy && _google ? null : _create),
            if (ref.watch(authRepositoryProvider).googleAvailable) ...[
              const SizedBox(height: 20),
              const OrDivider('or'),
              const SizedBox(height: 20),
              SkButton(
                label: 'Continue with Google',
                icon: Ph.googleLogo,
                variant: SkButtonVariant.secondary,
                expand: true,
                loading: busy && _google,
                onPressed: busy && !_google ? null : _continueWithGoogle,
              ),
              const SizedBox(height: 8),
              Text('Only your university Google account works.', textAlign: TextAlign.center, style: context.skText.bodySm),
            ],
          ],
        ),
      ),
    );
  }
}

/// Which university the address belongs to, and why it can't be another.
class _SigningUpAs extends StatefulWidget {
  const _SigningUpAs(this.university, {required this.domain});

  final String university, domain;

  @override
  State<_SigningUpAs> createState() => _SigningUpAsState();
}

class _SigningUpAsState extends State<_SigningUpAs> {
  bool _why = false;

  @override
  Widget build(BuildContext context) {
    final t = context.sk;
    final small = context.skText.bodySm;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(Ph.buildings, size: 18, color: t.textSecondary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                liveRegion: true,
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'Signing up as a student of '),
                      TextSpan(
                        text: widget.university,
                        style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                  style: small,
                ),
              ),
              if (_why)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('On Skilient, only ${widget.university} uses @${widget.domain}. Sign up with the email your own university gave you.', style: small),
                )
              else
                AuthLink('Not your university?', dense: true, onPressed: () => setState(() => _why = true)),
            ],
          ),
        ),
      ],
    );
  }
}
