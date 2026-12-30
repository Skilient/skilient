import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/onboarding/widgets/wizard_frame.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show SaveGithubStepRequest;
import 'package:skilient/gen/skilient/work/v1/work.pb.dart' show GithubOverviewRequest, GithubOverviewResponse, GithubOverviewResponse_Sync;
import 'package:skilient/providers.dart';

/// The student's GitHub connection, asked for again whenever the app comes back to the front: they connect it on the
/// website.
final githubOverviewProvider = FutureProvider.autoDispose<GithubOverviewResponse>(
  (ref) => ref.watch(apiClientProvider).work.githubOverview(GithubOverviewRequest(withRepos: false)),
);

/// Step 3: connect GitHub on the website, or skip.
class GithubStep extends ConsumerStatefulWidget {
  const GithubStep({super.key});

  @override
  ConsumerState<GithubStep> createState() => _GithubStepState();
}

class _GithubStepState extends ConsumerState<GithubStep> with Submits, SavesStep {
  late final AppLifecycleListener _lifecycle;
  Timer? _syncing;

  /// They went to the website and came back without it being connected.
  bool _wentToConnect = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => ref.invalidate(githubOverviewProvider));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _syncing?.cancel();
    super.dispose();
  }

  Future<void> _save(String choice) {
    final people = ref.read(apiClientProvider).people;
    final action = UserAction();
    return saveStep(3, () => people.saveGithubStep(SaveGithubStepRequest(choice: choice), headers: action.headers));
  }

  void _connect() {
    setState(() => _wentToConnect = true);
    unawaited(ref.read(webOpenerProvider).open('/onboarding/github'));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(githubOverviewProvider, (_, next) {
      _syncing?.cancel();
      // Web's 4 seconds, while the repositories are being read.
      if (next.value case final o? when _active(o)) _syncing = Timer(const Duration(seconds: 4), () => ref.invalidate(githubOverviewProvider));
    });
    final overview = ref.watch(githubOverviewProvider);
    // Not knowing yet, or not being able to ask, must not stop anyone: they can still skip.
    final github = overview.value;
    final connected = github != null && github.connected && github.revokedAt.isEmpty;
    return WizardFrame(
      step: 3,
      title: 'Turn your code into proof',
      why: 'Connect GitHub and your code becomes verified skill evidence.',
      problem: problem,
      busy: busy,
      actions: [
        if (connected)
          SkButton(label: 'Continue', expand: true, loading: busy, onPressed: () => _save('connected'))
        else ...[
          SkButton(label: 'Connect on the website', icon: Ph.githubLogo, expand: true, onPressed: busy ? null : _connect),
          const SizedBox(height: 8),
          SkButton(label: 'Skip for now', variant: SkButtonVariant.secondary, expand: true, loading: busy, onPressed: () => _save('skipped')),
        ],
      ],
      child: connected ? _Connected(github) : _Explain(checking: _wentToConnect && overview.isLoading, notYet: _wentToConnect && !overview.isLoading),
    );
  }
}

bool _active(GithubOverviewResponse o) => o.hasSync() && (o.sync.status == 'queued' || o.sync.status == 'running');

class _Explain extends StatelessWidget {
  const _Explain({required this.checking, required this.notYet});

  final bool checking, notYet;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _Point(
        Ph.githubLogo,
        'You choose which repositories Skilient can read, including private ones. We read the languages, tools and merged pull requests from your own commits. That gives your skills verified levels.',
      ),
      const SizedBox(height: 20),
      const _Point(Ph.shieldCheck, 'We never write to your repositories or store your code. Private repository names stay visible only to you. You can disconnect any time.'),
      const SizedBox(height: 20),
      Semantics(
        liveRegion: checking || notYet,
        child: Text(
          checking
              ? 'Checking your GitHub connection...'
              : notYet
              ? "GitHub isn't connected yet. Finish on the website and come back here, or skip it for now."
              : 'Connecting takes a minute. You sign in on the website, connect there and come back here. If you skip it now, you can connect it later from the website.',
          style: context.skText.bodySm,
        ),
      ),
    ],
  );
}

class _Point extends StatelessWidget {
  const _Point(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Icon(icon, size: 22, color: context.sk.signalInk),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(text, style: context.skText.body)),
    ],
  );
}

class _Connected extends StatelessWidget {
  const _Connected(this.github);

  final GithubOverviewResponse github;

  @override
  Widget build(BuildContext context) => SkCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Row(
            children: [
              Icon(Ph.githubLogo, size: 22, color: context.sk.textSecondary),
              const SizedBox(width: 10),
              Expanded(child: Text('Connected as @${github.login}', style: context.skText.h4)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Semantics(liveRegion: true, child: Text(syncLine(github.hasSync() ? github.sync : null), style: context.skText.bodySm)),
      ],
    ),
  );
}

/// Where reading the repositories has got to (web's `SyncStatus`).
String syncLine(GithubOverviewResponse_Sync? sync) {
  String n(int count, String word) => '$count $word${count == 1 ? '' : 's'}';
  switch (sync?.status) {
    case 'queued' || 'running':
      return sync!.reposTotal > 0
          ? 'Reading your repositories: ${sync.reposDone} of ${n(sync.reposTotal, 'repo')} · ${n(sync.commitsAnalysed, 'commit')} analysed · ${n(sync.skillsFound, 'skill')}. Usually takes 1 to 2 minutes.'
          : 'Finding the repositories you shared. Usually takes 1 to 2 minutes.';
    case 'done':
      final at = DateTime.tryParse(sync!.finishedAt.isEmpty ? sync.createdAt : sync.finishedAt);
      final when = at == null ? '' : ' Last synced ${DateFormat('d MMM y, HH:mm').format(at.toUtc().add(const Duration(hours: 5)))}.';
      return 'Up to date: ${n(sync.reposTotal, 'repo')} · ${n(sync.commitsAnalysed, 'commit')} analysed · ${n(sync.skillsFound, 'skill')}.$when';
    case 'failed':
      return "The last sync didn't finish. You can start it again from the website.";
    case 'cancelled':
      return 'The last sync was stopped.';
    default:
      return 'Not synced yet.';
  }
}
