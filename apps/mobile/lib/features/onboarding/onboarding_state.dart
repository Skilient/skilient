import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart';
import 'package:skilient/providers.dart';

/// Everything the wizard's steps ask for, as typed so far. It outlives each step's screen, so going Back, or a save
/// that fails, loses nothing.
@immutable
class OnboardingForm {
  const OnboardingForm({
    this.universityId = '',
    this.department = '',
    this.programme = '',
    this.graduationYear = 0,
    this.campus = '',
    this.username = '',
    this.bio = '',
    this.avatarPath = '',
    this.coverPath = '',
    this.lookingFor = const {},
    this.recruiterVisible = false,
  });

  final String universityId, department, programme, campus, username, bio, avatarPath, coverPath;

  /// 0 until it is chosen.
  final int graduationYear;
  final Set<String> lookingFor;
  final bool recruiterVisible;

  OnboardingForm copyWith({
    String? universityId,
    String? department,
    String? programme,
    int? graduationYear,
    String? campus,
    String? username,
    String? bio,
    String? avatarPath,
    String? coverPath,
    Set<String>? lookingFor,
    bool? recruiterVisible,
  }) => OnboardingForm(
    universityId: universityId ?? this.universityId,
    department: department ?? this.department,
    programme: programme ?? this.programme,
    graduationYear: graduationYear ?? this.graduationYear,
    campus: campus ?? this.campus,
    username: username ?? this.username,
    bio: bio ?? this.bio,
    avatarPath: avatarPath ?? this.avatarPath,
    coverPath: coverPath ?? this.coverPath,
    lookingFor: lookingFor ?? this.lookingFor,
    recruiterVisible: recruiterVisible ?? this.recruiterVisible,
  );
}

@immutable
class OnboardingData {
  const OnboardingData({required this.form, required this.fullName, required this.savedUsername, required this.universities, required this.departments});

  final OnboardingForm form;
  final String fullName;

  /// The username people already holds for this account: always free for its owner.
  final String savedUsername;

  /// The universities that own the student's email domain: usually one.
  final List<University> universities;

  /// The university's own departments; empty when it has no list.
  final List<String> departments;

  OnboardingData withForm(OnboardingForm form, {String? savedUsername}) =>
      OnboardingData(form: form, fullName: fullName, savedUsername: savedUsername ?? this.savedUsername, universities: universities, departments: departments);
}

final onboardingProvider = AsyncNotifierProvider<OnboardingController, OnboardingData>(OnboardingController.new);

class OnboardingController extends AsyncNotifier<OnboardingData> {
  @override
  Future<OnboardingData> build() async {
    ref.watch(viewerIdProvider);
    final reply = await _load(ref.watch(apiClientProvider));
    final p = reply.profile;
    return OnboardingData(
      fullName: p.fullName,
      savedUsername: p.username,
      universities: [...reply.universities]..sort((a, b) => a.name.compareTo(b.name)),
      departments: reply.ownList ? [for (final d in reply.departments) d.name] : const [],
      form: OnboardingForm(
        universityId: p.universityId,
        department: p.department,
        programme: p.programme,
        graduationYear: p.graduationYear,
        campus: p.campus,
        username: p.username,
        bio: p.bio,
        avatarPath: p.avatarPath,
        coverPath: p.coverPath,
        lookingFor: p.lookingFor.toSet(),
        recruiterVisible: p.recruiterVisible,
      ),
    );
  }

  /// People makes a new account's profile from identity's event, a moment after the code is confirmed: wait for it
  /// for up to 4 seconds, as web does, rather than failing the first step.
  static Future<GetOnboardingResponse> _load(ApiClient api) async {
    for (var i = 0; ; i++) {
      try {
        final reply = await api.people.getOnboarding(GetOnboardingRequest());
        if (reply.profile.universityId.isNotEmpty || reply.universities.isNotEmpty || i == 20) return reply;
      } catch (error) {
        if (i == 20 || ApiFailure.from(error).kind != FailureKind.refused) rethrow;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }

  void edit(OnboardingForm Function(OnboardingForm form) change, {String? savedUsername}) {
    if (state.value case final data?) state = AsyncData(data.withForm(change(data.form), savedUsername: savedUsername));
  }
}
