import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/chat/data/drafts.dart';
import 'package:skilient/features/chat/data/models.dart';
import 'package:skilient/features/chat/data/rules.dart';

typedef PickedPhoto = ({Uint8List bytes, int width, int height});

/// Lets the person choose a photo; null when they close the gallery. A provider, so a test can choose one.
final pickPhotoProvider = Provider<Future<PickedPhoto?> Function()>(
  (ref) => () async {
    // The server keeps 2,000 px on the longer side.
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2000, maxHeight: 2000, imageQuality: 90, requestFullMetadata: false);
    if (picked == null) return null;
    final bytes = await picked.readAsBytes();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final image = await ui.ImageDescriptor.encoded(buffer);
    final size = (bytes: bytes, width: image.width, height: image.height);
    image.dispose();
    buffer.dispose();
    return size;
  },
);

/// What the next message is about: the one it answers, or the one it corrects.
sealed class ComposerTarget {
  const ComposerTarget(this.message);

  final ChatMessage message;
}

class Replying extends ComposerTarget {
  const Replying(super.message, this.name);

  final String name;
}

class Editing extends ComposerTarget {
  const Editing(super.message);
}

/// Where someone writes. It grows to five lines, stays above the keyboard, and keeps what isn't sent as the chat's
/// draft.
class Composer extends ConsumerStatefulWidget {
  const Composer({super.key, required this.threadId, required this.onSend, required this.onEdit, required this.onTyped, required this.onClearTarget, this.target, this.allowPhoto = true});

  final String threadId;
  final void Function(String body, PickedPhoto? photo) onSend;
  final void Function(ChatMessage message, String body) onEdit;
  final VoidCallback onTyped, onClearTarget;
  final ComposerTarget? target;
  final bool allowPhoto;

  @override
  ConsumerState<Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<Composer> with WidgetsBindingObserver {
  final _text = TextEditingController();
  final _focus = FocusNode();
  late final Drafts _drafts = ref.read(draftsProvider.notifier);
  PickedPhoto? _photo;
  bool _picking = false;
  String? _problem;

  /// What was being written before an edit began.
  String _aside = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(
      _drafts.of(widget.threadId).then((draft) {
        if (mounted && _text.text.isEmpty && draft.isNotEmpty) setState(() => _put(draft));
      }),
    );
  }

  @override
  void didUpdateWidget(Composer old) {
    super.didUpdateWidget(old);
    final target = widget.target;
    if (identical(target, old.target)) return;
    if (old.target is Editing) _put(_aside);
    if (target is Editing) {
      _aside = _text.text;
      _put(target.message.body);
    }
    if (target != null) _focus.requestFocus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Android may close an app in the background without another word.
    if (state == AppLifecycleState.paused) _drafts.save();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _put(String text) => _text.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));

  void _changed(String value) {
    setState(() => _problem = null);
    if (widget.target is Editing) return;
    _drafts.set(widget.threadId, value);
    if (value.isNotEmpty) widget.onTyped();
  }

  Future<void> _pick() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _problem = null;
    });
    try {
      final photo = await ref.read(pickPhotoProvider)();
      if (mounted && photo != null) setState(() => _photo = photo);
    } on Object {
      if (mounted) setState(() => _problem = "That photo couldn't be opened. Choose another one.");
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  bool get _ready => _text.text.trim().isNotEmpty || (_photo != null && widget.target is! Editing);

  void _submit() {
    if (!_ready) return;
    final body = _text.text.trim();
    if (widget.target case Editing(:final message)) {
      if (body != message.body) widget.onEdit(message, body);
      widget.onClearTarget();
      return;
    }
    widget.onSend(body, widget.allowPhoto ? _photo : null);
    _drafts.set(widget.threadId, '');
    setState(() {
      _put('');
      _photo = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.sk, text = context.skText;
    final editing = widget.target is Editing;
    OutlineInputBorder line(Color color, [double width = 1]) => OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: color, width: width));
    return Container(
      decoration: BoxDecoration(color: t.bgPage, border: Border(top: BorderSide(color: t.borderDefault))),
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.target case final target?)
            _About(
              title: switch (target) {
                Replying(:final name) => 'Replying to $name',
                Editing() => 'Editing your message',
              },
              excerpt: target.message.excerpt,
              cancel: editing ? 'Stop editing' : 'Cancel reply',
              onCancel: widget.onClearTarget,
            ),
          if (_photo case final photo? when !editing)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(SkRadii.md),
                    child: Image.memory(photo.bytes, width: 72, height: 72, cacheWidth: 216, fit: BoxFit.cover, semanticLabel: 'The photo you chose', errorBuilder: (_, _, _) => const SkSkeleton(width: 72, height: 72, radius: 0)),
                  ),
                  SkIconButton(icon: Ph.x, label: 'Remove photo', onPressed: () => setState(() => _photo = null)),
                ],
              ),
            ),
          if (_problem != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              child: Semantics(liveRegion: true, child: Text(_problem!, style: text.bodySm.copyWith(color: t.textError))),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (widget.allowPhoto && !editing) SkIconButton(icon: Ph.imageSquare, label: 'Add a photo', onPressed: _picking ? null : _pick) else const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  label: editing ? 'Edit message' : 'Message',
                  child: TextField(
                    controller: _text,
                    focusNode: _focus,
                    onChanged: _changed,
                    minLines: 1,
                    maxLines: 5,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    inputFormatters: [LengthLimitingTextInputFormatter(longestMessage)],
                    style: text.body.copyWith(height: 1.4),
                    decoration: InputDecoration(
                      hintText: 'Write a message',
                      hintStyle: text.body.copyWith(height: 1.4, color: t.textSecondary),
                      isDense: true,
                      filled: true,
                      fillColor: t.surfaceHi,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      enabledBorder: line(t.borderStrong),
                      focusedBorder: line(t.focusRing, 2),
                    ),
                  ),
                ),
              ),
              SkIconButton(icon: editing ? Ph.check : Ph.paperPlaneRightFill, label: editing ? 'Save changes' : 'Send', selected: true, onPressed: _ready ? _submit : null),
            ],
          ),
        ],
      ),
    );
  }
}

class _About extends StatelessWidget {
  const _About({required this.title, required this.excerpt, required this.cancel, required this.onCancel});

  final String title, excerpt, cancel;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(12, 0, 8, 6),
    padding: const EdgeInsets.only(left: 10),
    decoration: BoxDecoration(border: Border(left: BorderSide(color: context.sk.accentFill, width: 2))),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.skText.label),
              Text(excerpt, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.skText.bodySm.copyWith(height: 1.35)),
            ],
          ),
        ),
        SkIconButton(icon: Ph.x, label: cancel, onPressed: onCancel),
      ],
    ),
  );
}
