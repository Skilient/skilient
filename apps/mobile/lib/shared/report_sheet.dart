import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/gen/skilient/trust/v1/trust.pb.dart';
import 'package:skilient/providers.dart';

/// What can be reported from the app; the names are trust's (`SubmitReport.target_type`).
enum ReportTarget {
  post('post'),
  comment('comment'),
  message('message'),
  profile('profile'),
  event('event');

  const ReportTarget(this.noun);

  final String noun;
}

/// A message the reporter may include, so that staff can follow the conversation.
typedef EarlierMessage = ({String id, String sender, String excerpt});

/// Reports something (web's report dialog, apps/web/components/reports/report-button.tsx). [earlier] is for a chat
/// message: up to ten can be ticked, and staff see only those.
Future<void> showReportSheet(BuildContext context, {required ReportTarget target, required String id, List<EarlierMessage> earlier = const []}) =>
    showSkSheet<void>(context, title: 'Report this ${target.noun}', builder: (context) => _ReportForm(target: target, id: id, earlier: earlier));

const _reasons = {
  'spam': 'Spam',
  'harassment': 'Harassment',
  'inappropriate': 'Inappropriate content',
  'misinformation': 'Misinformation',
  'impersonation': 'Impersonation',
  'other': 'Other',
};

class _ReportForm extends ConsumerStatefulWidget {
  const _ReportForm({required this.target, required this.id, required this.earlier});

  final ReportTarget target;
  final String id;
  final List<EarlierMessage> earlier;

  @override
  ConsumerState<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends ConsumerState<_ReportForm> {
  static const _mostMessages = 10;

  final _detail = TextEditingController();

  /// The same report however often Send is pressed.
  final _action = UserAction();
  final _attached = <String>{};
  String? _reason, _error;
  bool _sending = false, _done = false;

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_reason == null) return setState(() => _error = 'Choose a reason.');
    setState(() {
      _error = null;
      _sending = true;
    });
    try {
      await ref.read(apiClientProvider).trust.submitReport(
        SubmitReportRequest(targetType: widget.target.name, targetId: widget.id, reason: _reason!, detail: _detail.text.trim(), messageIds: _attached),
        headers: _action.headers,
      );
      if (mounted) setState(() => _done = true);
    } catch (error) {
      if (mounted) setState(() => _error = ApiFailure.from(error).message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.skText;
    if (_done) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(liveRegion: true, child: Text('Thanks. We usually review reports within 2 days and tell you the outcome.', style: text.body)),
          const SizedBox(height: 16),
          SkButton(label: 'Close', onPressed: () => Navigator.pop(context)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("Reports are private. The person isn't told who reported them.", style: text.bodySm),
        const SizedBox(height: 8),
        RadioGroup<String>(
          groupValue: _reason,
          onChanged: (value) => setState(() {
            _reason = value;
            _error = null;
          }),
          child: Column(
            children: [
              for (final MapEntry(key: value, value: label) in _reasons.entries)
                RadioListTile<String>(value: value, title: Text(label, style: text.body), contentPadding: EdgeInsets.zero, dense: true, activeColor: context.sk.accentFill),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SkField(label: 'Anything else? (optional)', controller: _detail, minLines: 2, maxLines: 4, maxLength: 500),
        if (widget.earlier.isNotEmpty) ...[
          Text('Include earlier messages (up to $_mostMessages)', style: text.label),
          Text('Moderators see only the reported message and the ones you tick.', style: text.bodySm),
          for (final message in widget.earlier)
            CheckboxListTile(
              value: _attached.contains(message.id),
              onChanged: !_attached.contains(message.id) && _attached.length >= _mostMessages
                  ? null
                  : (on) => setState(() => on! ? _attached.add(message.id) : _attached.remove(message.id)),
              title: Text('${message.sender}: ${message.excerpt}', maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodySm),
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeColor: context.sk.accentFill,
            ),
        ],
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Semantics(liveRegion: true, child: Text(_error!, style: text.bodySm.copyWith(color: context.sk.textError))),
          ),
        SkButton(label: 'Send report', loading: _sending, onPressed: _send),
      ],
    );
  }
}
