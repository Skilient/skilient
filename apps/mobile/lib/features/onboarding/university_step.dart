import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart';
import 'package:skilient/features/onboarding/onboarding_options.dart';
import 'package:skilient/features/onboarding/onboarding_state.dart';
import 'package:skilient/features/onboarding/widgets/wizard_frame.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show SaveUniversityStepRequest, University;
import 'package:skilient/providers.dart';

/// Step 1: the university the email belongs to, department, programme, batch and campus.
class UniversityStep extends ConsumerStatefulWidget {
  const UniversityStep({super.key, required this.data});

  final OnboardingData data;

  @override
  ConsumerState<UniversityStep> createState() => _UniversityStepState();
}

class _UniversityStepState extends ConsumerState<UniversityStep> with Submits, SavesStep {
  late final _programme = TextEditingController(text: widget.data.form.programme);
  late final _campus = TextEditingController(text: widget.data.form.campus);
  Map<String, String> _errors = const {};

  @override
  void dispose() {
    _programme.dispose();
    _campus.dispose();
    super.dispose();
  }

  void _edit(OnboardingForm Function(OnboardingForm form) change) => ref.read(onboardingProvider.notifier).edit(change);

  Future<void> _save() async {
    final form = widget.data.form;
    setState(
      () => _errors = {
        if (form.universityId.isEmpty) 'university': 'Choose your university.',
        if (form.department.isEmpty) 'department': 'Choose your department.',
        if (form.graduationYear == 0) 'batch': 'Choose your batch.',
      },
    );
    if (_errors.isNotEmpty) return;
    final people = ref.read(apiClientProvider).people;
    final action = UserAction();
    await saveStep(
      1,
      () => people.saveUniversityStep(
        SaveUniversityStepRequest(
          universityId: form.universityId,
          department: form.department,
          programme: form.programme.trim(),
          graduationYear: form.graduationYear,
          campus: form.campus.trim(),
        ),
        headers: action.headers,
      ),
      explain: (failure) {
        final error = switch (failure.reason) {
          'university_refused' => {'university': 'Choose one of the universities listed.'},
          'university_missing' => {'university': 'Choose your university.'},
          'department_not_listed' => {'department': "Choose one of your university's departments."},
          _ => null,
        };
        if (error != null) setState(() => _errors = error);
        return error != null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final form = data.form;
    final university = data.universities.where((u) => u.id == form.universityId).firstOrNull;
    const gap = SizedBox(height: 20);
    return WizardFrame(
      step: 1,
      title: 'Join your university',
      why: 'Puts you in your university feed, leaderboards and events.',
      problem: problem,
      busy: busy,
      actions: [SkButton(label: 'Continue', expand: true, loading: busy, onPressed: _save)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (university != null && data.universities.length <= 1)
            MergeSemantics(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: context.sk.bgSubtle, borderRadius: BorderRadius.circular(SkRadii.md)),
                child: Row(
                  children: [
                    Icon(Ph.buildings, size: 22, color: context.sk.textSecondary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('University', style: context.skText.bodySm),
                          Text(university.name, style: context.skText.h4),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            PickField<University>(
              label: 'University',
              placeholder: 'Choose your university',
              options: data.universities,
              optionLabel: (u) => u.name,
              value: university,
              error: _errors['university'],
              onChanged: (u) => _edit((f) => f.copyWith(universityId: u.id)),
            ),
          gap,
          PickField<String>(
            label: 'Department',
            placeholder: 'Choose your department',
            searchHint: 'Search departments',
            noMatch: 'No matching departments.',
            options: data.departments.isEmpty ? departments : data.departments,
            optionLabel: (d) => d,
            value: form.department.isEmpty ? null : form.department,
            error: _errors['department'],
            onChanged: (d) => _edit((f) => f.copyWith(department: d)),
          ),
          gap,
          SkField(
            label: 'Programme',
            help: 'For example BS Computer Science or BBA.',
            controller: _programme,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [LengthLimitingTextInputFormatter(programmeMax)],
            onChanged: (v) => _edit((f) => f.copyWith(programme: v)),
          ),
          gap,
          PickField<int>(
            label: 'Batch (graduation year)',
            placeholder: 'Choose your batch',
            help: 'The year you graduate (or graduated).',
            options: graduationYears(DateTime.now()),
            optionLabel: (y) => 'Batch of $y',
            value: form.graduationYear == 0 ? null : form.graduationYear,
            error: _errors['batch'],
            onChanged: (y) => _edit((f) => f.copyWith(graduationYear: y)),
          ),
          gap,
          SkField(
            label: 'Campus (optional)',
            help: 'If your university has more than one.',
            controller: _campus,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.words,
            inputFormatters: [LengthLimitingTextInputFormatter(campusMax)],
            onChanged: (v) => _edit((f) => f.copyWith(campus: v)),
          ),
        ],
      ),
    );
  }
}
