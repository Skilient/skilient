import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/ui/ui.dart';
import 'package:skilient/features/auth/widgets/auth_fields.dart' show Submits, TickRow;
import 'package:skilient/features/auth/widgets/auth_frame.dart' show AuthAlert;
import 'package:skilient/features/events/event_models.dart';
import 'package:skilient/features/me/shared/parts.dart';
import 'package:skilient/gen/skilient/community/v1/community.pb.dart' show RegisterEventRequest;
import 'package:skilient/providers.dart';

/// Registers for [event]. True once the person has a registration, whatever its status: the ticket page shows it.
Future<bool> showRegisterSheet(BuildContext context, EventPage event) async =>
    await showSkSheet<bool>(context, title: 'Register', builder: (context) => _RegisterForm(event)) ?? false;

/// Web's `RegisterSheet`: a ticket type, the host's questions, and a team to create or join. Community checks all of it
/// again under the seat lock.
class _RegisterForm extends ConsumerStatefulWidget {
  const _RegisterForm(this.event);

  final EventPage event;

  @override
  ConsumerState<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<_RegisterForm> with Submits {
  /// The same registration however often the button is pressed.
  final _action = UserAction();
  final _teamName = TextEditingController(), _teamCode = TextEditingController();
  late final _texts = [for (final _ in widget.event.questions) TextEditingController()];
  late final _picked = [for (final _ in widget.event.questions) <String>{}];
  late String? _ticket = widget.event.ticketTypes.firstOrNull?.id;
  bool _joining = false;
  final _missing = <int>{};
  String? _teamProblem;

  @override
  void dispose() {
    for (final text in [_teamName, _teamCode, ..._texts]) {
      text.dispose();
    }
    super.dispose();
  }

  bool _isChoice(EventQuestion q) => q.kind == 'single' || q.kind == 'multi';
  bool _answered(int i) => _isChoice(widget.event.questions[i]) ? _picked[i].isNotEmpty : _texts[i].text.trim().isNotEmpty;

  /// One string per question; several choices are a JSON list inside theirs, as web sends them.
  String get _answers => jsonEncode([
    for (final (i, q) in widget.event.questions.indexed)
      switch (q.kind) {
        'multi' => jsonEncode([
          for (final o in q.options)
            if (_picked[i].contains(o)) o,
        ]),
        'single' => _picked[i].firstOrNull ?? '',
        _ => _texts[i].text.trim(),
      },
  ]);

  Future<void> _send() async {
    final e = widget.event;
    setState(() {
      _missing
        ..clear()
        ..addAll([
          for (final (i, q) in e.questions.indexed)
            if (q.required && !_answered(i)) i,
        ]);
      _teamProblem = e.teamSize == null || (_joining ? _teamCode : _teamName).text.trim().isNotEmpty ? null : (_joining ? "Enter the team's code." : 'Name your team.');
    });
    if (_missing.isNotEmpty || _teamProblem != null) return;
    final community = ref.read(apiClientProvider).community;
    final sent = await submit(() async {
      try {
        await community.registerEvent(
          RegisterEventRequest(
            eventId: e.id,
            ticketTypeId: _ticket,
            answersJson: _answers,
            teamCreate: e.teamSize != null && !_joining ? _teamName.text.trim() : '',
            teamCode: e.teamSize != null && _joining ? _teamCode.text.trim().toUpperCase() : '',
          ),
          headers: _action.headers,
        );
      } catch (error) {
        // Registered from another device meanwhile: the ticket is there all the same.
        if (ApiFailure.from(error).reason != 'already_registered') rethrow;
      }
    });
    if (sent && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final text = context.skText;
    final ticket = e.ticketTypes.where((t) => t.id == _ticket).firstOrNull;
    final paid = (ticket?.price ?? 0) > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (e.manualApproval) ...[Text('${e.hostName} approves each registration.', style: text.bodySm), const SizedBox(height: 8)],
        Text('Ticket', style: text.label),
        RadioGroup<String>(
          groupValue: _ticket,
          onChanged: (id) => setState(() => _ticket = id),
          child: Column(
            children: [
              for (final t in e.ticketTypes)
                RadioListTile<String>(
                  value: t.id,
                  title: Text(t.name, style: text.body),
                  subtitle: Text('${t.priceLabel} · ${t.left > 0 ? '${t.left} left' : 'waitlist'}', style: text.mono),
                  contentPadding: EdgeInsets.zero,
                  activeColor: context.sk.accentFill,
                ),
            ],
          ),
        ),
        if (paid) ...[
          const SizedBox(height: 8),
          Notice(
            "You pay ${e.hostName} directly (${pkr(ticket!.price)}), on the website. Skilient doesn't handle the money.${e.refundLine == null ? '' : ' ${e.refundLine}'}",
            icon: Ph.info,
          ),
          const SizedBox(height: 14),
          WebButton('Get this ticket', path: '/events/${e.id}', variant: SkButtonVariant.primary),
        ] else ...[
          for (final (i, q) in e.questions.indexed) ...[const SizedBox(height: 14), _question(context, i, q)],
          if (e.teamSize case final size?) ...[const SizedBox(height: 14), ..._team(context, size)],
          const SizedBox(height: 16),
          if (problem != null) ...[AuthAlert.failure(ApiFailure.from(problem!)), const SizedBox(height: 12)],
          SkButton(label: (ticket?.left ?? 1) <= 0 && !e.manualApproval ? 'Join the waitlist' : 'Register', loading: busy, onPressed: ticket == null ? null : _send),
        ],
      ],
    );
  }

  Widget _question(BuildContext context, int i, EventQuestion q) {
    final label = q.required ? '${q.label} (required)' : q.label;
    final error = _missing.contains(i) ? 'Answer this question.' : null;
    void changed() => setState(() => _missing.remove(i));
    if (!_isChoice(q)) {
      final long = q.kind == 'long';
      return SkField(
        label: label,
        controller: _texts[i],
        error: error,
        minLines: long ? 3 : null,
        maxLines: long ? 6 : 1,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [LengthLimitingTextInputFormatter(long ? 2000 : 200)],
        onChanged: (_) => _missing.contains(i) ? changed() : null,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: context.skText.label),
        if (q.kind == 'single')
          RadioGroup<String>(
            groupValue: _picked[i].firstOrNull,
            onChanged: (option) {
              _picked[i]
                ..clear()
                ..add(option!);
              changed();
            },
            child: Column(
              children: [
                for (final o in q.options)
                  RadioListTile<String>(
                    value: o,
                    title: Text(o, style: context.skText.body),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: context.sk.accentFill,
                  ),
              ],
            ),
          )
        else
          for (final o in q.options)
            TickRow(
              label: o,
              value: _picked[i].contains(o),
              onChanged: (on) {
                on ? _picked[i].add(o) : _picked[i].remove(o);
                changed();
              },
            ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(error, style: context.skText.bodySm.copyWith(color: context.sk.textError)),
          ),
      ],
    );
  }

  List<Widget> _team(BuildContext context, ({int min, int max}) size) => [
    Text('Team (${size.min}–${size.max} people)', style: context.skText.label),
    RadioGroup<bool>(
      groupValue: _joining,
      onChanged: (joining) => setState(() {
        _joining = joining!;
        _teamProblem = null;
      }),
      child: Column(
        children: [
          for (final (joining, label) in const [(false, "Create a team (you're the captain; share its code)"), (true, 'Join a team with its code')])
            RadioListTile<bool>(
              value: joining,
              title: Text(label, style: context.skText.body),
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeColor: context.sk.accentFill,
            ),
        ],
      ),
    ),
    const SizedBox(height: 8),
    if (_joining)
      SkField(
        key: const ValueKey('code'),
        label: 'Team code',
        controller: _teamCode,
        error: _teamProblem,
        textCapitalization: TextCapitalization.characters,
        inputFormatters: [LengthLimitingTextInputFormatter(12)],
      )
    else
      SkField(
        key: const ValueKey('name'),
        label: 'Team name',
        controller: _teamName,
        error: _teamProblem,
        textCapitalization: TextCapitalization.words,
        inputFormatters: [LengthLimitingTextInputFormatter(60)],
      ),
  ];
}
