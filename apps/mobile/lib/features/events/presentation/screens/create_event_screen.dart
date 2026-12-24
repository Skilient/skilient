import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/skilient_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/events_models_ext.dart';
import '../controllers/events_controller.dart';

/// Host / Create Event screen (`/events/new`) with Simple & Advanced mode
/// toggle, WebP cover upload via `mediaUploaderProvider`, schedule pickers,
/// venue/online link, capacity, custom registration questions, society host
/// selector, and Idempotency-Key protected creation.
class CreateEventScreen extends ConsumerStatefulWidget {
  const CreateEventScreen({super.key});

  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends ConsumerState<CreateEventScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();
  final TextEditingController _venueController = TextEditingController();
  final TextEditingController _onlineUrlController = TextEditingController();
  final TextEditingController _capacityController =
      TextEditingController(text: '60');
  final TextEditingController _ticketNameController =
      TextEditingController(text: 'General Admission');
  final TextEditingController _priceController = TextEditingController();
  final List<TextEditingController> _questionControllers = [];

  late DateTime _startsAt;
  late DateTime _endsAt;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _startsAt = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 15, 0);
    _endsAt = _startsAt.add(const Duration(hours: 2));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _venueController.dispose();
    _onlineUrlController.dispose();
    _capacityController.dispose();
    _ticketNameController.dispose();
    _priceController.dispose();
    for (final c in _questionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    await ref.read(createEventProvider.notifier).uploadCoverBytes(bytes);
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final current = isStart ? _startsAt : _endsAt;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;
    final next = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _startsAt = next;
        if (!_endsAt.isAfter(_startsAt)) {
          _endsAt = _startsAt.add(const Duration(hours: 2));
        }
      } else {
        _endsAt = next;
      }
    });
  }

  void _addQuestionField() {
    setState(() {
      _questionControllers.add(TextEditingController());
    });
  }

  void _removeQuestionField(int index) {
    setState(() {
      final ctrl = _questionControllers.removeAt(index);
      ctrl.dispose();
    });
  }

  Future<void> _submit() async {
    final capacity = int.tryParse(_capacityController.text.trim()) ?? 0;
    final price = int.tryParse(_priceController.text.trim()) ?? 0;
    final eventId = await ref.read(createEventProvider.notifier).submit(
          title: _titleController.text,
          description: _summaryController.text,
          startsAt: _startsAt,
          endsAt: _endsAt,
          location: _venueController.text,
          onlineLink: _onlineUrlController.text,
          capacity: capacity,
          ticketName: _ticketNameController.text,
          pricePkr: price,
          questionLabels: _questionControllers.map((c) => c.text).toList(),
        );
    if (!mounted) return;
    if (eventId != null && eventId.isNotEmpty) {
      context.go('/events/$eventId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final state = ref.watch(createEventProvider);
    final controller = ref.read(createEventProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Host event'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
        children: [
          // Simple vs Advanced mode toggle
          Row(
            children: [
              SkilientPill(
                key: const ValueKey('create_event_simple_mode'),
                label: 'Simple mode',
                selected: !state.advancedMode,
                onTap: () => controller.setAdvancedMode(false),
              ),
              const SizedBox(width: 8),
              SkilientPill(
                key: const ValueKey('create_event_advanced_mode'),
                label: 'Advanced mode',
                selected: state.advancedMode,
                onTap: () => controller.setAdvancedMode(true),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (state.error != null) ...[
            RefusalBanner(message: state.error!),
            const SizedBox(height: 14),
          ],
          if (state.officerSocieties.isNotEmpty) ...[
            Text('Host as', style: context.sklText.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SkilientPill(
                  key: const ValueKey('host_as_me_pill'),
                  label: 'Myself',
                  selected: state.hostAsMe,
                  onTap: () => controller.setSelectedSociety(''),
                ),
                for (final soc in state.officerSocieties)
                  SkilientPill(
                    key: ValueKey('host_society_${soc.id}'),
                    label: soc.name,
                    selected: state.selectedSocietyId == soc.id,
                    onTap: () => controller.setSelectedSociety(soc.id),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          // Cover WebP upload
          SkilientCard(
            variant: SkilientCardVariant.glass,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(SkilientIcons.upload, size: 18, color: c.muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Cover image (WebP)',
                        style: context.sklText.titleSmall,
                      ),
                    ),
                    if (state.coverPath.isNotEmpty)
                      TextButton(
                        onPressed: controller.clearCover,
                        child: const Text('Remove'),
                      ),
                  ],
                ),
                if (state.coverPreviewBytes != null) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: SkilientRadii.wellBorder,
                    child: Image.memory(
                      state.coverPreviewBytes!,
                      height: 140,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        height: 80,
                        color: c.surfaceSunk,
                        alignment: Alignment.center,
                        child: Text(
                          'Cover uploaded',
                          style: SkilientTypography.mono(
                            fontSize: 12,
                            color: c.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                SkilientButton(
                  key: const ValueKey('create_event_upload_cover'),
                  label: state.coverPath.isNotEmpty
                      ? 'Replace cover photo'
                      : 'Upload cover photo',
                  icon: SkilientIcons.upload,
                  variant: SkilientButtonVariant.secondary,
                  size: SkilientButtonSize.compact,
                  loading: state.uploadingCover,
                  onPressed: _pickCoverImage,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('create_event_title'),
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Event title',
              hintText: 'e.g. Systems Engineering Workshop',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('create_event_summary'),
            controller: _summaryController,
            maxLines: 3,
            minLines: 2,
            decoration: const InputDecoration(
              labelText: 'Summary',
              hintText: 'What attendees will build, learn, or ship',
            ),
          ),
          const SizedBox(height: 14),
          Text('Event format', style: context.sklText.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kEventTypes.map((type) {
              return SkilientPill(
                label: formatCategoryLabel(type),
                selected: state.eventType == type,
                onTap: () => controller.setEventType(type),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SkilientCard(
                  variant: SkilientCardVariant.sunk,
                  padding: const EdgeInsets.all(12),
                  onTap: () => _pickDateTime(isStart: true),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Starts',
                        style: SkilientTypography.ui(
                          fontSize: 11.5,
                          color: c.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatEventDateTime(_startsAt.toIso8601String()),
                        style: SkilientTypography.mono(
                          fontSize: 11.5,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SkilientCard(
                  variant: SkilientCardVariant.sunk,
                  padding: const EdgeInsets.all(12),
                  onTap: () => _pickDateTime(isStart: false),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ends',
                        style: SkilientTypography.ui(
                          fontSize: 11.5,
                          color: c.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatEventDateTime(_endsAt.toIso8601String()),
                        style: SkilientTypography.mono(
                          fontSize: 11.5,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey('create_event_venue'),
            controller: _venueController,
            decoration: const InputDecoration(
              labelText: 'Venue',
              hintText: 'Auditorium, Lab 3, or Campus Quad',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('create_event_online_url'),
            controller: _onlineUrlController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Online URL (optional)',
              hintText: 'https://meet.example.com/session',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('create_event_capacity'),
            controller: _capacityController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Seat capacity',
              hintText: '60',
            ),
          ),
          if (state.advancedMode) ...[
            const SizedBox(height: 18),
            Divider(color: c.hairline),
            const SizedBox(height: 14),
            Text('Advanced options', style: context.sklText.titleMedium),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('create_event_ticket_name'),
              controller: _ticketNameController,
              decoration: const InputDecoration(
                labelText: 'Ticket tier name',
              ),
            ),
            if (!state.hostAsMe) ...[
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('create_event_price'),
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Ticket price in PKR (0 for free)',
                  hintText: '0',
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text('Audience', style: context.sklText.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const [
                ('university', 'My university'),
                ('all', 'All universities'),
                ('public', 'Public'),
              ].map((opt) {
                return SkilientPill(
                  label: opt.$2,
                  selected: state.eligibilityScope == opt.$1,
                  onTap: () => controller.setEligibilityScope(opt.$1),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text('Registration approval', style: context.sklText.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                SkilientPill(
                  label: 'Automatic',
                  selected: state.approvalMode == 'automatic',
                  onTap: () => controller.setApprovalMode('automatic'),
                ),
                SkilientPill(
                  label: 'Manual review',
                  selected: state.approvalMode == 'manual',
                  onTap: () => controller.setApprovalMode('manual'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Registration questions',
                    style: context.sklText.titleSmall,
                  ),
                ),
                SkilientButton(
                  key: const ValueKey('create_event_add_question'),
                  label: 'Add question',
                  size: SkilientButtonSize.compact,
                  variant: SkilientButtonVariant.secondary,
                  icon: SkilientIcons.add,
                  onPressed: _addQuestionField,
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < _questionControllers.length; i++) ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: ValueKey('create_event_question_$i'),
                      controller: _questionControllers[i],
                      decoration: InputDecoration(
                        labelText: 'Question ${i + 1}',
                        hintText: 'e.g. GitHub profile or track choice',
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(SkilientIcons.close, color: c.muted),
                    onPressed: () => _removeQuestionField(i),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 14),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Publish immediately',
              style: context.sklText.titleSmall,
            ),
            subtitle: Text(
              'Turn off to save as a draft first.',
              style: context.sklText.bodySmall?.copyWith(color: c.muted),
            ),
            value: state.publishNow,
            onChanged: controller.setPublishNow,
          ),
          const SizedBox(height: 18),
          SkilientButton(
            key: const ValueKey('create_event_submit'),
            label: state.publishNow ? 'Create and publish' : 'Save draft',
            icon: SkilientIcons.check,
            loading: state.submitting,
            expand: true,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
