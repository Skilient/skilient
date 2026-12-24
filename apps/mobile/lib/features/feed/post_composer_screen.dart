import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/models/feed_models.dart';
import '../../core/network/skilient_exception.dart';
import '../../core/providers.dart';
import '../../core/theme/skilient_theme.dart';
import '../../core/widgets/widgets.dart';
import 'feed_controller.dart';
import 'feed_models_ext.dart';
import 'feed_repository.dart';

/// Injectable gallery picker function (overridable in widget tests).
typedef PostPhotoPicker = Future<Uint8List?> Function();

final postPhotoPickerProvider = Provider<PostPhotoPicker>((ref) {
  final picker = ImagePicker();
  return () async {
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return null;
    return file.readAsBytes();
  };
});

enum _ComposerPostKind {
  general('general', 'General'),
  poll('poll', 'Poll'),
  event('event', 'Event'),
  invite('invite', 'Venture');

  const _ComposerPostKind(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

class _AttachedPhoto {
  const _AttachedPhoto({
    required this.bytes,
    required this.media,
  });

  final Uint8List bytes;
  final MediaItem media;
}

/// Post Composer screen (`/post/new`) supporting text, scope, post kind,
/// WebP photo uploads (`post-media`), polls (2-4 options), event details,
/// and linked ventures with idempotent submission.
class PostComposerScreen extends ConsumerStatefulWidget {
  const PostComposerScreen({super.key});

  @override
  ConsumerState<PostComposerScreen> createState() => _PostComposerScreenState();
}

class _PostComposerScreenState extends ConsumerState<PostComposerScreen> {
  final _bodyController = TextEditingController();
  final _eventPlaceController = TextEditingController();
  final _eventUrlController = TextEditingController();
  final List<TextEditingController> _pollOptionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  FeedScope _scope = FeedScope.university;
  _ComposerPostKind _kind = _ComposerPostKind.general;
  int _pollDays = 3;
  DateTime _eventStartsAt = DateTime.now().add(const Duration(days: 1));
  String _selectedVentureId = '';
  List<ComposerVentureOption> _ventures = const [];
  final List<_AttachedPhoto> _photos = [];

  bool _uploadingPhoto = false;
  bool _submitting = false;
  String? _error;

  /// One idempotency key per draft submission; reset only when content edits.
  String _idempotencyKey = const Uuid().v4();

  @override
  void initState() {
    super.initState();
    _loadVentures();
  }

  @override
  void dispose() {
    _bodyController.dispose();
    _eventPlaceController.dispose();
    _eventUrlController.dispose();
    for (final c in _pollOptionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadVentures() async {
    final userId = ref.read(sessionProvider).shell?.me.userId ?? '';
    if (userId.isEmpty) return;
    try {
      final list = await ref
          .read(feedRepositoryProvider)
          .fetchInvitableVentures(userId);
      if (!mounted) return;
      setState(() {
        _ventures = list;
        if (_selectedVentureId.isEmpty && list.isNotEmpty) {
          _selectedVentureId = list.first.id;
        }
      });
    } catch (_) {
      // Optional enrichment; composer stays functional without ventures.
    }
  }

  void _resetIdempotencyKey() {
    _idempotencyKey = const Uuid().v4();
  }

  Future<void> _pickAndUploadPhoto() async {
    if (_uploadingPhoto || _photos.length >= 4) return;
    setState(() {
      _uploadingPhoto = true;
      _error = null;
    });
    try {
      final bytes = await ref.read(postPhotoPickerProvider)();
      if (bytes == null) {
        if (mounted) setState(() => _uploadingPhoto = false);
        return;
      }
      final uploaded = await ref.read(mediaUploaderProvider).uploadImage(
            bucket: 'post-media',
            bytes: bytes,
          );
      if (!mounted) return;
      _resetIdempotencyKey();
      setState(() {
        _photos.add(
          _AttachedPhoto(
            bytes: bytes,
            media: MediaItem(
              path: uploaded.path,
              width: uploaded.width,
              height: uploaded.height,
            ),
          ),
        );
        _uploadingPhoto = false;
      });
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _uploadingPhoto = false;
        _error = err.message;
      });
    } on SkilientNetworkException catch (err) {
      if (!mounted) return;
      setState(() {
        _uploadingPhoto = false;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _uploadingPhoto = false;
        _error = 'Could not upload photo. Try a JPEG, PNG, or WebP image.';
      });
    }
  }

  void _addPollOption() {
    if (_pollOptionControllers.length >= 4) return;
    setState(() {
      _pollOptionControllers.add(TextEditingController());
    });
  }

  void _removePollOption(int index) {
    if (_pollOptionControllers.length <= 2) return;
    setState(() {
      final removed = _pollOptionControllers.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _pickEventDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _eventStartsAt.isAfter(now) ? _eventStartsAt : now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_eventStartsAt),
    );
    if (time == null || !mounted) return;
    setState(() {
      _eventStartsAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (_submitting || _uploadingPhoto) return;

    final body = _bodyController.text.trim();
    if (_kind == _ComposerPostKind.general &&
        body.isEmpty &&
        _photos.isEmpty) {
      setState(() => _error = 'Write something or attach a photo first.');
      return;
    }

    Map<String, dynamic>? pollPayload;
    if (_kind == _ComposerPostKind.poll) {
      if (body.isEmpty) {
        setState(() => _error = 'Write a poll question first.');
        return;
      }
      final options = _pollOptionControllers
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (options.length < 2) {
        setState(() => _error = 'Add at least 2 poll options.');
        return;
      }
      pollPayload = {'options': options, 'days': _pollDays};
    }

    Map<String, dynamic>? eventPayload;
    if (_kind == _ComposerPostKind.event) {
      if (body.isEmpty) {
        setState(() => _error = 'Describe the event before posting.');
        return;
      }
      eventPayload = {
        'startsAt': _eventStartsAt.toUtc().toIso8601String(),
        'place': _eventPlaceController.text.trim(),
        'url': _eventUrlController.text.trim(),
      };
    }

    if (_kind == _ComposerPostKind.invite && _selectedVentureId.isEmpty) {
      setState(() => _error = 'Choose one of your active ventures to link.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final canAttachPhotos = _kind == _ComposerPostKind.general ||
          _kind == _ComposerPostKind.invite;
      await ref.read(feedRepositoryProvider).createPost(
            type: _kind.apiValue,
            audience: _scope.apiValue,
            body: body,
            idempotencyKey: _idempotencyKey,
            media: canAttachPhotos
                ? _photos.map((p) => p.media).toList()
                : const [],
            ventureId:
                _kind == _ComposerPostKind.invite ? _selectedVentureId : '',
            event: eventPayload,
            poll: pollPayload,
          );
      if (!mounted) return;
      // Trigger feed refresh and return to feed.
      await ref.read(feedControllerProvider.notifier).refresh();
      if (mounted) context.pop(true);
    } on SkilientRefusalException catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = err.message;
      });
    } on SkilientNetworkException catch (err) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Could not publish your post. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    final supportsPhotos = _kind == _ComposerPostKind.general ||
        _kind == _ComposerPostKind.invite;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New post'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SkilientButton(
              key: const Key('composer-publish-button'),
              label: 'Publish',
              size: SkilientButtonSize.compact,
              loading: _submitting,
              onPressed: _uploadingPhoto ? null : _submit,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          if (_error != null) ...[
            RefusalBanner(
              message: _error!,
              onDismiss: () => setState(() => _error = null),
            ),
            const SizedBox(height: 12),
          ],

          // Audience selector
          Text('Audience', style: context.sklText.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final scope in FeedScope.values)
                SkilientPill(
                  key: Key('composer-scope-${scope.apiValue}'),
                  label: scope.label,
                  selected: _scope == scope,
                  icon: scope == FeedScope.global
                      ? SkilientIcons.globe
                      : SkilientIcons.home,
                  onTap: () {
                    _resetIdempotencyKey();
                    setState(() => _scope = scope);
                  },
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Post kind selector
          Text('Post type', style: context.sklText.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kind in _ComposerPostKind.values)
                SkilientPill(
                  key: Key('composer-kind-${kind.apiValue}'),
                  label: kind.label,
                  selected: _kind == kind,
                  onTap: () {
                    _resetIdempotencyKey();
                    setState(() {
                      _kind = kind;
                      _error = null;
                    });
                  },
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Post text body
          TextField(
            key: const Key('composer-body-input'),
            controller: _bodyController,
            minLines: 4,
            maxLines: 10,
            maxLength: 2000,
            onChanged: (_) => _resetIdempotencyKey(),
            decoration: InputDecoration(
              hintText: switch (_kind) {
                _ComposerPostKind.general =>
                  'Share what you are building, a question, or a milestone...',
                _ComposerPostKind.poll => 'Ask your campus or community a question...',
                _ComposerPostKind.event =>
                  'Share details about your campus session or meetup...',
                _ComposerPostKind.invite =>
                  'Tell teammates what you are looking for on this venture...',
              },
            ),
          ),

          // Photo upload controls (WebP only, max 4, general/invite posts)
          if (supportsPhotos) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                SkilientButton(
                  key: const Key('composer-add-photo-button'),
                  label: _uploadingPhoto
                      ? 'Uploading...'
                      : 'Add photo (${_photos.length}/4)',
                  icon: SkilientIcons.upload,
                  variant: SkilientButtonVariant.secondary,
                  size: SkilientButtonSize.compact,
                  loading: _uploadingPhoto,
                  onPressed: _photos.length >= 4 ? null : _pickAndUploadPhoto,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Images convert to WebP automatically.',
                    style: context.sklText.bodySmall,
                  ),
                ),
              ],
            ),
            if (_photos.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < _photos.length; i++)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: SkilientRadii.wellBorder,
                          child: Image.memory(
                            _photos[i].bytes,
                            width: 88,
                            height: 88,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 88,
                              height: 88,
                              color: c.surfaceSunk,
                              alignment: Alignment.center,
                              child: Icon(SkilientIcons.check, color: c.verifiedInk),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () {
                              _resetIdempotencyKey();
                              setState(() => _photos.removeAt(i));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                SkilientIcons.close,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ],

          // Poll builder (2-4 options + duration)
          if (_kind == _ComposerPostKind.poll) ...[
            const SizedBox(height: 16),
            SkilientCard(
              variant: SkilientCardVariant.subtle,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Poll options', style: context.sklText.titleSmall),
                  const SizedBox(height: 10),
                  for (var i = 0; i < _pollOptionControllers.length; i++) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: Key('composer-poll-option-$i'),
                            controller: _pollOptionControllers[i],
                            maxLength: 80,
                            onChanged: (_) => _resetIdempotencyKey(),
                            decoration: InputDecoration(
                              hintText: 'Option ${i + 1}',
                              counterText: '',
                            ),
                          ),
                        ),
                        if (_pollOptionControllers.length > 2) ...[
                          const SizedBox(width: 6),
                          IconButton(
                            icon: Icon(SkilientIcons.close,
                                size: 18, color: c.muted),
                            tooltip: 'Remove option',
                            onPressed: () => _removePollOption(i),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (_pollOptionControllers.length < 4)
                    SkilientButton(
                      key: const Key('composer-add-poll-option'),
                      label: 'Add option',
                      icon: SkilientIcons.add,
                      variant: SkilientButtonVariant.secondary,
                      size: SkilientButtonSize.compact,
                      onPressed: _addPollOption,
                    ),
                  const SizedBox(height: 14),
                  Text('Duration', style: context.sklText.bodySmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final days in const [1, 3, 7])
                        SkilientPill(
                          label: '$days ${days == 1 ? 'day' : 'days'}',
                          selected: _pollDays == days,
                          onTap: () => setState(() => _pollDays = days),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          // Event builder
          if (_kind == _ComposerPostKind.event) ...[
            const SizedBox(height: 16),
            SkilientCard(
              variant: SkilientCardVariant.subtle,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Event details', style: context.sklText.titleSmall),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: _pickEventDateTime,
                    borderRadius: SkilientRadii.wellBorder,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceHi,
                        borderRadius: SkilientRadii.wellBorder,
                        border: Border.all(color: c.glassBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(SkilientIcons.calendar, size: 16, color: c.muted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              DateFormat('EEE, d MMM yyyy · HH:mm')
                                  .format(_eventStartsAt),
                              style: context.sklText.bodyMedium,
                            ),
                          ),
                          Text(
                            'Change',
                            style: SkilientTypography.ui(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: c.accentFill,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('composer-event-place'),
                    controller: _eventPlaceController,
                    maxLength: 140,
                    onChanged: (_) => _resetIdempotencyKey(),
                    decoration: const InputDecoration(
                      hintText: 'Location or hall (e.g. SDSB Auditorium)',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const Key('composer-event-url'),
                    controller: _eventUrlController,
                    keyboardType: TextInputType.url,
                    onChanged: (_) => _resetIdempotencyKey(),
                    decoration: const InputDecoration(
                      hintText: 'Registration or meeting link (optional)',
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Venture link selector
          if (_kind == _ComposerPostKind.invite) ...[
            const SizedBox(height: 16),
            SkilientCard(
              variant: SkilientCardVariant.subtle,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Link a venture', style: context.sklText.titleSmall),
                  const SizedBox(height: 8),
                  if (_ventures.isEmpty)
                    Text(
                      'Create a recruiting or in-progress venture first to post a venture invite.',
                      style: context.sklText.bodySmall,
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final v in _ventures)
                          SkilientPill(
                            label: v.title,
                            selected: _selectedVentureId == v.id,
                            onTap: () {
                              _resetIdempotencyKey();
                              setState(() => _selectedVentureId = v.id);
                            },
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
