import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/auth/gate_evaluator.dart';
import '../../../core/models/auth_models.dart';
import '../../../core/models/openings_models.dart';
import '../../../core/network/skilient_exception.dart';
import '../../../core/providers.dart';
import '../../../core/theme/skilient_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_domain_helper.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_scaffold.dart';

const List<String> _kStepTitles = [
  'Your university',
  'Your profile',
  'Connect GitHub',
  'Your skills',
  'What you are looking for',
  'Find your people',
];

const List<String> _kStepSubtitles = [
  'Confirm your university, department, and expected graduation batch.',
  'Pick a username, write a one-line intro, and optionally add a photo.',
  'Link GitHub so your real commits verify your skills automatically.',
  'Review detected skills or pick skills you are actively building.',
  'Let classmates and teams know what you are open to right now.',
  'Connect with classmates from your department and batch.',
];

/// `/onboarding/:step`: 6-step Skilient student onboarding wizard:
/// 1: `university`, 2: `profile`, 3: `github`, 4: `skills`, 5: `looking-for`, 6: `people`.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.stepSlug});

  final String stepSlug;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  OnboardingData? _onboarding;
  List<UniversityOption> _fallbackUniversities = const [];
  bool _loading = true;
  bool _saving = false;
  String? _loadError;
  String? _bannerError;

  // Step 1: University
  String? _universityId;
  String? _department;
  int? _graduationYear;
  final TextEditingController _programmeController = TextEditingController();
  final TextEditingController _campusController = TextEditingController();
  String? _universityError;
  String? _departmentError;
  String? _graduationYearError;

  // Step 2: Profile
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  String _avatarPath = '';
  bool _uploadingAvatar = false;
  bool? _usernameAvailable;
  bool _checkingUsername = false;
  Timer? _usernameDebounce;
  String? _usernameError;

  // Step 3: GitHub
  GithubOverviewData? _github;
  bool _loadingGithub = false;

  // Step 4: Skills
  SkillsStepData? _skillsData;
  bool _loadingSkills = false;
  final TextEditingController _skillSearchController = TextEditingController();
  String _selectedSkillCategory = 'all';
  final Set<String> _claimedSkillIds = <String>{};

  // Step 5: Looking for
  final Set<String> _lookingFor = <String>{};
  bool _recruiterVisible = false;

  // Step 6: People
  List<PersonCard> _classmates = const [];
  List<PersonCard> _suggestions = const [];
  bool _loadingPeople = false;
  final Map<String, String> _friendStatuses = <String, String>{};
  final Set<String> _friendPending = <String>{};

  int get _stepNumber => onboardingStepNumberForSlug(widget.stepSlug) ?? 1;

  @override
  void initState() {
    super.initState();
    unawaited(_loadOnboarding());
  }

  @override
  void didUpdateWidget(covariant OnboardingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stepSlug != widget.stepSlug) {
      setState(() {
        _bannerError = null;
      });
      unawaited(_loadStepSpecificData(_stepNumber));
    }
  }

  @override
  void dispose() {
    _usernameDebounce?.cancel();
    _programmeController.dispose();
    _campusController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _skillSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadOnboarding() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final repo = ref.read(authRepositoryProvider);

    try {
      final data = await repo.getOnboarding();
      var fallbackUnis = const <UniversityOption>[];
      if (data.universities.isEmpty && data.profile.universityId.isEmpty) {
        fallbackUnis = await repo
            .listUniversities()
            .catchError((_) => const <UniversityOption>[]);
      }

      if (!mounted) return;
      _hydrateFromProfile(data, fallbackUnis);
      setState(() {
        _onboarding = data;
        _fallbackUniversities = fallbackUnis;
        _loading = false;
      });
      await _loadStepSpecificData(_stepNumber);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _loadError = readableAuthError(err);
        _loading = false;
      });
    }
  }

  void _hydrateFromProfile(
    OnboardingData data,
    List<UniversityOption> fallbackUnis,
  ) {
    final p = data.profile;
    final availableUnis =
        data.universities.isNotEmpty ? data.universities : fallbackUnis;
    if (p.universityId.isNotEmpty) {
      _universityId = p.universityId;
    } else if (availableUnis.length == 1) {
      _universityId = availableUnis.first.id;
    }
    if (p.department.isNotEmpty) {
      _department = p.department;
    }
    if (p.graduationYear > 0) {
      _graduationYear = p.graduationYear;
    }
    if (_programmeController.text.isEmpty && p.programme.isNotEmpty) {
      _programmeController.text = p.programme;
    }
    if (_campusController.text.isEmpty && p.campus.isNotEmpty) {
      _campusController.text = p.campus;
    }
    if (_usernameController.text.isEmpty && p.username.isNotEmpty) {
      _usernameController.text = p.username;
    }
    if (_bioController.text.isEmpty && p.bio.isNotEmpty) {
      _bioController.text = p.bio;
    }
    _avatarPath = p.avatarPath;
    _lookingFor
      ..clear()
      ..addAll(p.lookingFor);
    _recruiterVisible = p.recruiterVisible;
  }

  Future<void> _loadStepSpecificData(int step) async {
    final repo = ref.read(authRepositoryProvider);
    if (step == 3 && _github == null && !_loadingGithub) {
      setState(() => _loadingGithub = true);
      try {
        final overview = await repo.getGithubOverview();
        if (!mounted) return;
        setState(() {
          _github = overview;
          _loadingGithub = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _github = const GithubOverviewData(connected: false);
          _loadingGithub = false;
        });
      }
    } else if (step == 4 && _skillsData == null && !_loadingSkills) {
      setState(() => _loadingSkills = true);
      try {
        final skills = await repo.loadSkillsStep();
        if (!mounted) return;
        setState(() {
          _skillsData = skills;
          _claimedSkillIds
            ..clear()
            ..addAll(skills.claimedSkillIds);
          _loadingSkills = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _skillsData = const SkillsStepData(
            detectedSkills: [],
            catalogue: [],
            claimedSkillIds: [],
            githubLogin: '',
          );
          _loadingSkills = false;
        });
      }
    } else if (step == 6 && !_loadingPeople && _classmates.isEmpty && _suggestions.isEmpty) {
      setState(() => _loadingPeople = true);
      try {
        final results = await Future.wait([
          repo.loadClassmates().catchError((_) => const <PersonCard>[]),
          repo.loadPeopleYouMayKnow().catchError((_) => const <PersonCard>[]),
        ]);
        if (!mounted) return;
        final classmates = results[0];
        final seen = classmates.map((c) => c.username).toSet();
        final pymk =
            results[1].where((s) => !seen.contains(s.username)).toList();
        setState(() {
          _classmates = classmates;
          _suggestions = pymk;
          _loadingPeople = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() => _loadingPeople = false);
      }
    }
  }

  Future<void> _advanceToStep(int nextStep) async {
    await ref.read(sessionProvider.notifier).refreshGateAndShell();
    if (!mounted) return;
    context.go(onboardingPathForStep(nextStep));
  }

  // ---- Step 1 save ----
  Future<void> _saveUniversityStep() async {
    setState(() {
      _universityError = null;
      _departmentError = null;
      _graduationYearError = null;
      _bannerError = null;
    });

    final unis = _availableUniversities;
    var hasError = false;
    final chosenUni = _universityId ??
        (unis.length == 1 ? unis.first.id : _onboarding?.profile.universityId);
    if (chosenUni == null || chosenUni.isEmpty) {
      _universityError = 'Choose your university.';
      hasError = true;
    }
    if (_department == null || _department!.trim().isEmpty) {
      _departmentError = 'Choose your department.';
      hasError = true;
    }
    if (_graduationYear == null || _graduationYear! <= 0) {
      _graduationYearError = 'Choose your graduation year.';
      hasError = true;
    }
    if (hasError) {
      setState(() {});
      return;
    }

    setState(() => _saving = true);
    try {
      final nextStep = await ref.read(authRepositoryProvider).saveUniversityStep(
            universityId: chosenUni!,
            department: _department!,
            programme: _programmeController.text,
            graduationYear: _graduationYear!,
            campus: _campusController.text,
          );
      if (!mounted) return;
      setState(() => _saving = false);
      await _advanceToStep(nextStep < 2 ? 2 : nextStep);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (err.reason == 'university_missing' ||
            err.reason == 'university_refused') {
          _universityError = err.message;
        } else if (err.reason == 'department_not_listed') {
          _departmentError = err.message;
        } else {
          _bannerError = err.message;
        }
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  // ---- Step 2 save & avatar ----
  void _onUsernameChanged(String raw) {
    final normalized = raw.trim().toLowerCase();
    setState(() {
      _usernameError = null;
      _usernameAvailable = null;
    });
    _usernameDebounce?.cancel();
    if (!kUsernameRegExp.hasMatch(normalized)) return;
    if (normalized == _onboarding?.profile.username.toLowerCase()) {
      setState(() => _usernameAvailable = true);
      return;
    }
    _usernameDebounce = Timer(const Duration(milliseconds: 350), () async {
      if (!mounted) return;
      setState(() => _checkingUsername = true);
      try {
        final available = await ref
            .read(authRepositoryProvider)
            .isUsernameAvailable(normalized);
        if (!mounted ||
            _usernameController.text.trim().toLowerCase() != normalized) {
          return;
        }
        setState(() {
          _usernameAvailable = available;
          _checkingUsername = false;
          if (!available) {
            _usernameError = 'That username is taken. Try another.';
          }
        });
      } catch (_) {
        if (!mounted) return;
        setState(() => _checkingUsername = false);
      }
    });
  }

  Future<void> _pickAndUploadAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (picked == null || !mounted) return;

    setState(() {
      _uploadingAvatar = true;
      _bannerError = null;
    });

    try {
      final bytes = await picked.readAsBytes();
      final uploaded = await ref.read(mediaUploaderProvider).uploadImage(
            bucket: 'avatars',
            bytes: bytes,
            maxDimension: 1024,
          );
      await ref.read(authRepositoryProvider).setProfileImage(
            kind: 'avatar',
            path: uploaded.path,
          );
      if (!mounted) return;
      setState(() {
        _avatarPath = uploaded.path;
        _uploadingAvatar = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _uploadingAvatar = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  Future<void> _removeAvatar() async {
    setState(() {
      _uploadingAvatar = true;
      _bannerError = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .setProfileImage(kind: 'avatar', path: '');
      if (!mounted) return;
      setState(() {
        _avatarPath = '';
        _uploadingAvatar = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _uploadingAvatar = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  Future<void> _saveProfileStep() async {
    final username = _usernameController.text.trim().toLowerCase();
    final bio = _bioController.text.trim();

    setState(() {
      _usernameError = null;
      _bannerError = null;
    });

    if (!kUsernameRegExp.hasMatch(username)) {
      setState(() => _usernameError = kUsernameHint);
      return;
    }

    setState(() => _saving = true);
    try {
      final nextStep = await ref.read(authRepositoryProvider).saveProfileStep(
            username: username,
            bio: bio,
          );
      if (!mounted) return;
      setState(() => _saving = false);
      await _advanceToStep(nextStep < 3 ? 3 : nextStep);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (err.reason == 'username_taken') {
          _usernameError = 'That username is taken. Try another.';
        } else {
          _bannerError = err.message;
        }
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  // ---- Step 3 save ----
  Future<void> _openGithubConnect() async {
    final apiConfig = ref.read(apiConfigProvider);
    final uri = Uri.parse('${apiConfig.apiBaseUrl}/settings/github');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _bannerError =
            'Could not open browser. You can connect GitHub any time from Settings.';
      });
    }
  }

  Future<void> _refreshGithubStatus() async {
    setState(() => _loadingGithub = true);
    try {
      final overview = await ref.read(authRepositoryProvider).getGithubOverview();
      if (!mounted) return;
      setState(() {
        _github = overview;
        _loadingGithub = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _loadingGithub = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  Future<void> _saveGithubStep() async {
    final connected = _github?.isActivelyConnected == true;
    setState(() {
      _saving = true;
      _bannerError = null;
    });
    try {
      final nextStep = await ref
          .read(authRepositoryProvider)
          .saveGithubStep(choice: connected ? 'connected' : 'skipped');
      if (!mounted) return;
      setState(() => _saving = false);
      await _advanceToStep(nextStep < 4 ? 4 : nextStep);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  // ---- Step 4 save ----
  Future<void> _saveSkillsStep() async {
    setState(() {
      _saving = true;
      _bannerError = null;
    });
    try {
      final nextStep = await ref.read(authRepositoryProvider).saveSkillsStep(
            claimedSkillIds: _claimedSkillIds.toList(),
          );
      if (!mounted) return;
      setState(() => _saving = false);
      await _advanceToStep(nextStep < 5 ? 5 : nextStep);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  // ---- Step 5 save ----
  Future<void> _saveLookingForStep() async {
    setState(() {
      _saving = true;
      _bannerError = null;
    });
    try {
      final nextStep =
          await ref.read(authRepositoryProvider).saveLookingForStep(
                lookingFor: _lookingFor.toList(),
                recruiterVisible: _recruiterVisible,
              );
      if (!mounted) return;
      setState(() => _saving = false);
      await _advanceToStep(nextStep < 6 ? 6 : nextStep);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  // ---- Step 6 actions & finish ----
  Future<void> _sendFriendRequest(String username) async {
    setState(() => _friendPending.add(username));
    try {
      final status =
          await ref.read(authRepositoryProvider).sendFriendRequest(username);
      if (!mounted) return;
      setState(() {
        _friendPending.remove(username);
        _friendStatuses[username] = status;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _friendPending.remove(username);
        _bannerError = readableAuthError(err);
      });
    }
  }

  Future<void> _dismissSuggestion(String username) async {
    setState(() {
      _suggestions =
          _suggestions.where((p) => p.username != username).toList();
    });
    try {
      await ref.read(authRepositoryProvider).dismissSuggestion(username);
    } catch (_) {
      // Non-fatal dismissal
    }
  }

  Future<void> _finishOnboarding() async {
    setState(() {
      _saving = true;
      _bannerError = null;
    });
    try {
      final completed =
          await ref.read(authRepositoryProvider).completeOnboarding();
      if (!mounted) return;
      if (!completed) {
        setState(() {
          _saving = false;
          _bannerError =
              'Some details are still missing: your username, university, department, and batch. Go back and fill them in.';
        });
        return;
      }
      await ref.read(sessionProvider.notifier).refreshGateAndShell();
      if (!mounted) return;
      context.go('/onboarding/done');
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _bannerError = readableAuthError(err);
      });
    }
  }

  List<UniversityOption> get _availableUniversities {
    final fromOnboarding = _onboarding?.universities ?? const [];
    if (fromOnboarding.isNotEmpty) return fromOnboarding;
    return _fallbackUniversities;
  }

  List<String> get _departmentNames {
    final depts = _onboarding?.departments ?? const [];
    if (depts.isNotEmpty) {
      return depts.map((d) => d.name).where((n) => n.isNotEmpty).toList();
    }
    return kDefaultDepartments;
  }

  List<String> get _programmesForSelectedDepartment {
    final depts = _onboarding?.departments ?? const [];
    if (depts.isEmpty || _department == null) return const [];
    for (final d in depts) {
      if (d.name == _department) return d.programmes;
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final step = _stepNumber;

    return AuthScaffold(
      maxWidth: 560,
      leading: step > 1
          ? IconButton(
              key: const Key('onboarding-back-btn'),
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'Previous step',
              onPressed: _saving
                  ? null
                  : () => context.go(onboardingPathForStep(step - 1)),
            )
          : null,
      trailing: TextButton(
        onPressed: _saving
            ? null
            : () => ref.read(sessionProvider.notifier).signOut(),
        child: const Text('Sign out'),
      ),
      eyebrow: 'Step $step of ${kOnboardingSteps.length}',
      title: _kStepTitles[step - 1],
      subtitle: _kStepSubtitles[step - 1],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildProgressBar(c, step),
          const SizedBox(height: 18),
          if (_loading)
            const SkilientCard(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(width: 140, height: 14),
                  SizedBox(height: 12),
                  SkeletonLoader(height: 48),
                  SizedBox(height: 14),
                  SkeletonLoader(height: 48),
                ],
              ),
            )
          else if (_loadError != null)
            RefusalBanner(
              message: _loadError!,
              onRetry: _loadOnboarding,
            )
          else
            SkilientCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_bannerError != null) ...[
                    RefusalBanner(
                      message: _bannerError!,
                      onDismiss: () => setState(() => _bannerError = null),
                    ),
                    const SizedBox(height: 16),
                  ],
                  switch (step) {
                    1 => _buildUniversityStep(context),
                    2 => _buildProfileStep(context),
                    3 => _buildGithubStep(context),
                    4 => _buildSkillsStep(context),
                    5 => _buildLookingForStep(context),
                    _ => _buildPeopleStep(context),
                  },
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(SkilientColors c, int step) {
    return Row(
      children: [
        for (var i = 1; i <= kOnboardingSteps.length; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: SkilientMotion.base,
              height: 5,
              decoration: BoxDecoration(
                borderRadius: SkilientRadii.pillBorder,
                color: i <= step ? c.accentFill : c.hairline,
              ),
            ),
          ),
          if (i < kOnboardingSteps.length) const SizedBox(width: 6),
        ],
      ],
    );
  }

  // ---- Step 1 UI ----
  Widget _buildUniversityStep(BuildContext context) {
    final c = context.skl;
    final unis = _availableUniversities;
    final deptNames = _departmentNames;
    final years = graduationYears();
    final programmes = _programmesForSelectedDepartment;

    final singleUniName = unis.length == 1
        ? unis.first.name
        : (_onboarding?.profile.universityName ?? '');
    final showUniDropdown = unis.length > 1 ||
        (singleUniName.isEmpty && unis.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!showUniDropdown && singleUniName.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surfaceSunk,
              borderRadius: SkilientRadii.wellBorder,
              border: Border.all(color: c.glassBorder),
            ),
            child: Row(
              children: [
                Icon(SkilientIcons.verified, size: 18, color: c.verifiedInk),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'University',
                        style: context.sklText.labelSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        singleUniName,
                        style: context.sklText.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ] else if (unis.isNotEmpty) ...[
          DropdownButtonFormField<String>(
            key: const Key('onboarding-uni-dropdown'),
            initialValue:
                unis.any((u) => u.id == _universityId) ? _universityId : null,
            decoration: InputDecoration(
              labelText: 'University',
              errorText: _universityError,
            ),
            items: [
              for (final u in unis)
                DropdownMenuItem(value: u.id, child: Text(u.name)),
            ],
            onChanged: (v) => setState(() {
              _universityId = v;
              _universityError = null;
            }),
          ),
          const SizedBox(height: 14),
        ],
        DropdownButtonFormField<String>(
          key: const Key('onboarding-dept-dropdown'),
          initialValue:
              deptNames.contains(_department) ? _department : null,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Department',
            errorText: _departmentError,
          ),
          items: [
            for (final d in deptNames)
              DropdownMenuItem(value: d, child: Text(d)),
          ],
          onChanged: (v) => setState(() {
            _department = v;
            _departmentError = null;
          }),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('onboarding-programme-field'),
          controller: _programmeController,
          maxLength: 80,
          decoration: const InputDecoration(
            labelText: 'Programme',
            hintText: 'For example BS Computer Science or BBA',
            counterText: '',
          ),
        ),
        if (programmes.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final prog in programmes)
                SkilientPill(
                  label: prog,
                  selected: _programmeController.text.trim() == prog,
                  onTap: () => setState(() {
                    _programmeController.text = prog;
                  }),
                ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        DropdownButtonFormField<int>(
          key: const Key('onboarding-batch-dropdown'),
          initialValue:
              years.contains(_graduationYear) ? _graduationYear : null,
          decoration: InputDecoration(
            labelText: 'Graduation year (batch)',
            errorText: _graduationYearError,
          ),
          items: [
            for (final y in years)
              DropdownMenuItem(value: y, child: Text('Batch of $y')),
          ],
          onChanged: (v) => setState(() {
            _graduationYear = v;
            _graduationYearError = null;
          }),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('onboarding-campus-field'),
          controller: _campusController,
          maxLength: 60,
          decoration: const InputDecoration(
            labelText: 'Campus (optional)',
            hintText: 'If your university has more than one',
            counterText: '',
          ),
        ),
        const SizedBox(height: 20),
        SkilientButton(
          key: const Key('onboarding-step1-next'),
          label: 'Continue',
          expand: true,
          size: SkilientButtonSize.large,
          loading: _saving,
          onPressed: _saveUniversityStep,
        ),
      ],
    );
  }

  // ---- Step 2 UI ----
  Widget _buildProfileStep(BuildContext context) {
    final c = context.skl;
    final apiConfig = ref.watch(apiConfigProvider);
    final avatarUrl = _avatarPath.isNotEmpty
        ? apiConfig.resolveMediaUrl(_avatarPath, bucket: 'avatars')
        : null;
    final fullName = _onboarding?.profile.fullName ?? 'Student';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SkilientAvatar(
              name: fullName,
              imageUrl: avatarUrl,
              size: 64,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Profile photo (optional)',
                      style: context.sklText.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    'Encoded as WebP on device before upload.',
                    style: context.sklText.bodySmall?.copyWith(color: c.muted),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      SkilientButton(
                        label: _avatarPath.isEmpty ? 'Choose photo' : 'Change',
                        size: SkilientButtonSize.compact,
                        variant: SkilientButtonVariant.secondary,
                        icon: SkilientIcons.upload,
                        loading: _uploadingAvatar,
                        onPressed: _pickAndUploadAvatar,
                      ),
                      if (_avatarPath.isNotEmpty)
                        SkilientButton(
                          label: 'Remove',
                          size: SkilientButtonSize.compact,
                          variant: SkilientButtonVariant.ghost,
                          onPressed: _uploadingAvatar ? null : _removeAvatar,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          key: const Key('onboarding-username-field'),
          controller: _usernameController,
          autocorrect: false,
          maxLength: 30,
          onChanged: _onUsernameChanged,
          decoration: InputDecoration(
            labelText: 'Username',
            prefixText: '@',
            helperText: _usernameAvailable == true
                ? 'Username is available.'
                : kUsernameHint,
            helperStyle: _usernameAvailable == true
                ? context.sklText.bodySmall?.copyWith(color: c.verifiedInk)
                : null,
            counterText: '',
            errorText: _usernameError,
            suffixIcon: _checkingUsername
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : (_usernameAvailable == true
                    ? Icon(SkilientIcons.check, color: c.verifiedInk)
                    : null),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('onboarding-bio-field'),
          controller: _bioController,
          maxLines: 3,
          maxLength: 280,
          decoration: const InputDecoration(
            labelText: 'Headline / one-line intro (optional)',
            hintText: 'Final-year CS student building a campus ride-share app',
          ),
        ),
        const SizedBox(height: 18),
        SkilientButton(
          key: const Key('onboarding-step2-next'),
          label: 'Continue',
          expand: true,
          size: SkilientButtonSize.large,
          loading: _saving,
          onPressed: _uploadingAvatar ? null : _saveProfileStep,
        ),
      ],
    );
  }

  // ---- Step 3 UI ----
  Widget _buildGithubStep(BuildContext context) {
    final c = context.skl;
    final connected = _github?.isActivelyConnected == true;

    if (_loadingGithub) {
      return const Column(
        children: [
          SkeletonLoader(height: 64),
          SizedBox(height: 14),
          SkeletonLoader(height: 46),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (connected) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.verifiedInk.withValues(alpha: c.isDark ? 0.14 : 0.08),
              borderRadius: SkilientRadii.wellBorder,
              border: Border.all(color: c.verifiedInk.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Icon(SkilientIcons.verified, color: c.verifiedInk, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Connected as @${_github!.login}',
                        style: context.sklText.titleSmall,
                      ),
                      if (_github!.syncStatus.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Sync status: ${_github!.syncStatus} (${_github!.skillsFound} skills found)',
                          style: context.sklText.bodySmall
                              ?.copyWith(color: c.muted),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ] else ...[
          _InfoBullet(
            icon: SkilientIcons.link,
            title: 'Real commit evidence',
            body:
                'You choose which repositories Skilient can read, including private ones. We detect languages, tools, and merged PRs from your own commits.',
          ),
          const SizedBox(height: 12),
          _InfoBullet(
            icon: SkilientIcons.shield,
            title: 'Read-only and private',
            body:
                'We never write to your repositories or store your code. Private repository names stay visible only to you, and you can disconnect any time.',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SkilientButton(
                  label: 'Connect GitHub',
                  icon: SkilientIcons.link,
                  variant: SkilientButtonVariant.primary,
                  onPressed: _saving ? null : _openGithubConnect,
                ),
              ),
              const SizedBox(width: 10),
              SkilientButton(
                label: 'Refresh',
                variant: SkilientButtonVariant.secondary,
                onPressed: _saving ? null : _refreshGithubStatus,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'If you skip this now, Connect GitHub stays on your getting-started checklist.',
            style: context.sklText.bodySmall?.copyWith(color: c.muted),
          ),
          const SizedBox(height: 18),
        ],
        SkilientButton(
          key: const Key('onboarding-step3-next'),
          label: connected ? 'Continue' : 'Skip for now',
          variant: connected
              ? SkilientButtonVariant.primary
              : SkilientButtonVariant.secondary,
          expand: true,
          size: SkilientButtonSize.large,
          loading: _saving,
          onPressed: _saveGithubStep,
        ),
      ],
    );
  }

  // ---- Step 4 UI ----
  Widget _buildSkillsStep(BuildContext context) {
    final c = context.skl;
    if (_loadingSkills || _skillsData == null) {
      return const Column(
        children: [
          SkeletonLoader(height: 48),
          SizedBox(height: 12),
          SkeletonLoader(height: 110),
        ],
      );
    }

    final data = _skillsData!;
    final query = _skillSearchController.text.trim().toLowerCase();
    final categories = <String>{
      'all',
      for (final s in data.catalogue)
        if (s.category.isNotEmpty) s.category.toLowerCase(),
    }.toList();

    final filtered = data.catalogue.where((s) {
      final matchesCat = _selectedSkillCategory == 'all' ||
          s.category.toLowerCase() == _selectedSkillCategory;
      final matchesQuery = query.isEmpty ||
          s.name.toLowerCase().contains(query) ||
          s.id.toLowerCase().contains(query);
      return matchesCat && matchesQuery;
    }).take(28).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Every verified skill on Skilient comes with proof (L1 in repos up to L4 vouched for). Self-added skills stay private until verified by GitHub or a teammate.',
          style: context.sklText.bodySmall?.copyWith(color: c.muted),
        ),
        const SizedBox(height: 14),
        if (data.detectedSkills.isNotEmpty) ...[
          Text(
            'Detected from your code (${data.detectedSkills.length})',
            style: context.sklText.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in data.detectedSkills)
                SkillChip(label: s.label, level: s.level),
            ],
          ),
          const SizedBox(height: 16),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Add skills you are building',
              style: context.sklText.titleSmall,
            ),
            Text(
              '${_claimedSkillIds.length}/10',
              style: SkilientTypography.mono(fontSize: 12, color: c.muted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('onboarding-skill-search'),
          controller: _skillSearchController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search skills (Python, Flutter, Postgres...)',
            prefixIcon: Icon(SkilientIcons.search, size: 18),
          ),
        ),
        if (categories.length > 1) ...[
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cat in categories) ...[
                  SkilientPill(
                    label: cat == 'all'
                        ? 'All'
                        : '${cat[0].toUpperCase()}${cat.substring(1)}',
                    selected: _selectedSkillCategory == cat,
                    onTap: () => setState(() => _selectedSkillCategory = cat),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              data.catalogue.isEmpty
                  ? 'Skill catalogue will load once you are connected. You can continue and add skills later.'
                  : 'No skills match your search.',
              style: context.sklText.bodySmall?.copyWith(color: c.muted),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final skill in filtered)
                SkilientPill(
                  label: skill.name,
                  selected: _claimedSkillIds.contains(skill.id),
                  icon: _claimedSkillIds.contains(skill.id)
                      ? SkilientIcons.check
                      : SkilientIcons.add,
                  onTap: () {
                    setState(() {
                      if (_claimedSkillIds.contains(skill.id)) {
                        _claimedSkillIds.remove(skill.id);
                      } else if (_claimedSkillIds.length < 10) {
                        _claimedSkillIds.add(skill.id);
                      }
                    });
                  },
                ),
            ],
          ),
        const SizedBox(height: 20),
        SkilientButton(
          key: const Key('onboarding-step4-next'),
          label: 'Continue',
          expand: true,
          size: SkilientButtonSize.large,
          loading: _saving,
          onPressed: _saveSkillsStep,
        ),
      ],
    );
  }

  // ---- Step 5 UI ----
  Widget _buildLookingForStep(BuildContext context) {
    final c = context.skl;
    final recruiterPortalOpen =
        ref.watch(sessionProvider.select((s) => s.gateState?.portals.recruiter)) ??
            false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in kLookingForOptions) ...[
          _SelectableGoalTile(
            key: Key('looking-for-${option.value}'),
            label: option.label,
            description: option.description,
            selected: _lookingFor.contains(option.value),
            onTap: () => setState(() {
              if (_lookingFor.contains(option.value)) {
                _lookingFor.remove(option.value);
              } else {
                _lookingFor.add(option.value);
              }
            }),
          ),
          const SizedBox(height: 10),
        ],
        if (recruiterPortalOpen) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surfaceSunk,
              borderRadius: SkilientRadii.wellBorder,
              border: Border.all(color: c.glassBorder),
            ),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _recruiterVisible,
              onChanged: (v) => setState(() => _recruiterVisible = v),
              title: Text(
                'Let recruiters find me',
                style: context.sklText.titleSmall,
              ),
              subtitle: Text(
                'Verified recruiters can see your verified skills and contact you with a reason.',
                style: context.sklText.bodySmall?.copyWith(color: c.muted),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        SkilientButton(
          key: const Key('onboarding-step5-next'),
          label: 'Continue',
          expand: true,
          size: SkilientButtonSize.large,
          loading: _saving,
          onPressed: _saveLookingForStep,
        ),
      ],
    );
  }

  // ---- Step 6 UI ----
  Widget _buildPeopleStep(BuildContext context) {
    final c = context.skl;
    if (_loadingPeople) {
      return const Column(
        children: [
          SkeletonLoader(height: 64),
          SizedBox(height: 10),
          SkeletonLoader(height: 64),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Classmates on Skilient', style: context.sklText.titleMedium),
        const SizedBox(height: 10),
        if (_classmates.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.surfaceSunk,
              borderRadius: SkilientRadii.wellBorder,
              border: Border.all(color: c.glassBorder),
            ),
            child: Text(
              'You are early. Nobody from your department and batch has joined yet. You can invite classmates any time from Friends.',
              style: context.sklText.bodySmall?.copyWith(color: c.muted),
            ),
          )
        else
          for (final person in _classmates) ...[
            _PersonConnectRow(
              person: person,
              status: _friendStatuses[person.username],
              pending: _friendPending.contains(person.username),
              onConnect: () => _sendFriendRequest(person.username),
            ),
            const SizedBox(height: 8),
          ],
        if (_suggestions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('People you may know', style: context.sklText.titleMedium),
          const SizedBox(height: 10),
          for (final person in _suggestions) ...[
            _PersonConnectRow(
              person: person,
              status: _friendStatuses[person.username],
              pending: _friendPending.contains(person.username),
              onConnect: () => _sendFriendRequest(person.username),
              onDismiss: () => _dismissSuggestion(person.username),
            ),
            const SizedBox(height: 8),
          ],
        ],
        const SizedBox(height: 12),
        Text(
          'Nothing here is required. You can connect with classmates any time.',
          style: context.sklText.bodySmall?.copyWith(color: c.muted),
        ),
        const SizedBox(height: 18),
        SkilientButton(
          key: const Key('onboarding-finish-btn'),
          label: 'Finish setup',
          expand: true,
          size: SkilientButtonSize.large,
          loading: _saving,
          onPressed: _finishOnboarding,
        ),
      ],
    );
  }
}

class _InfoBullet extends StatelessWidget {
  const _InfoBullet({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: c.surfaceSunk,
            shape: BoxShape.circle,
            border: Border.all(color: c.glassBorder),
          ),
          child: Icon(icon, size: 17, color: c.ink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.sklText.titleSmall),
              const SizedBox(height: 2),
              Text(
                body,
                style: context.sklText.bodySmall?.copyWith(color: c.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SelectableGoalTile extends StatelessWidget {
  const _SelectableGoalTile({
    super.key,
    required this.label,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Material(
      color: selected ? c.selectedBg : c.surfaceSunk,
      shape: RoundedRectangleBorder(
        borderRadius: SkilientRadii.wellBorder,
        side: BorderSide(
          color: selected ? c.selectedBorder : c.glassBorder,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: SkilientRadii.wellBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? c.selectedSolid : Colors.transparent,
                  border: Border.all(
                    color: selected ? c.selectedSolid : c.hairlineStrong,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const Icon(
                        SkilientIcons.check,
                        size: 14,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: context.sklText.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style:
                          context.sklText.bodySmall?.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonConnectRow extends ConsumerWidget {
  const _PersonConnectRow({
    required this.person,
    required this.status,
    required this.pending,
    required this.onConnect,
    this.onDismiss,
  });

  final PersonCard person;
  final String? status;
  final bool pending;
  final VoidCallback onConnect;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.skl;
    final apiConfig = ref.watch(apiConfigProvider);
    final avatarUrl = person.avatarPath.isNotEmpty
        ? apiConfig.resolveMediaUrl(person.avatarPath, bucket: 'avatars')
        : null;

    final metaParts = <String>[
      if (person.department.isNotEmpty) person.department,
      if (person.graduationYear > 0) 'Batch of ${person.graduationYear}',
      if (person.reason.isNotEmpty) person.reason,
    ];

    final buttonLabel = switch (status) {
      'accepted' => 'Friends',
      'pending' => 'Requested',
      _ => 'Connect',
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surfaceSunk,
        borderRadius: SkilientRadii.wellBorder,
        border: Border.all(color: c.glassBorder),
      ),
      child: Row(
        children: [
          SkilientAvatar(
            name: person.fullName,
            imageUrl: avatarUrl,
            size: 42,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.sklText.titleSmall,
                ),
                if (metaParts.isNotEmpty)
                  Text(
                    metaParts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.sklText.bodySmall?.copyWith(color: c.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SkilientButton(
            label: buttonLabel,
            size: SkilientButtonSize.compact,
            variant: status == null
                ? SkilientButtonVariant.primary
                : SkilientButtonVariant.secondary,
            loading: pending,
            onPressed: status == null ? onConnect : null,
          ),
          if (onDismiss != null && status == null) ...[
            const SizedBox(width: 4),
            IconButton(
              onPressed: onDismiss,
              tooltip: 'Dismiss',
              visualDensity: VisualDensity.compact,
              icon: Icon(SkilientIcons.close, size: 16, color: c.muted),
            ),
          ],
        ],
      ),
    );
  }
}
