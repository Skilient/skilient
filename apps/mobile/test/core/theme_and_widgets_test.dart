import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skilient_mobile/core/models/events_models.dart';
import 'package:skilient_mobile/core/models/feed_models.dart';
import 'package:skilient_mobile/core/theme/skilient_theme.dart';
import 'package:skilient_mobile/core/widgets/widgets.dart';

void main() {
  setUpAll(() {
    SkilientTypography.useSystemFallback = true;
  });

  Widget wrap(Widget child, {ThemeData? theme}) {
    return MaterialApp(
      theme: theme ?? SkilientTheme.light(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  group('SkilientTheme tokens', () {
    test('matches live Obsidian & Cool Alabaster tokens.css values', () {
      const light = SkilientColors.light;
      const dark = SkilientColors.dark;

      expect(light.surface, const Color(0xFFF3F5FA));
      expect(light.surfaceHi, const Color(0xFFFFFFFF));
      expect(light.surfaceSunk, const Color(0xFFE2E7F2));
      expect(light.signal, const Color(0xFFD91B42));
      expect(light.accentFill, const Color(0xFF1D4ED8));
      expect(light.verifiedInk, const Color(0xFF0B5F77));

      expect(dark.surface, const Color(0xFF09090D));
      expect(dark.surfaceHi, const Color(0xFF13151F));
      expect(dark.surfaceSunk, const Color(0xFF10121C));
      expect(dark.signal, const Color(0xFFE11D48));
      expect(dark.accentFill, const Color(0xFF2563EB));
      expect(dark.verifiedInk, const Color(0xFF22D3EE));

      expect(light.tierColor(SkilientTier.raw), const Color(0xFF94A3B8));
      expect(light.tierColor(SkilientTier.spark), const Color(0xFF60A5FA));
      expect(light.tierColor(SkilientTier.flare), const Color(0xFFFF5C7C));
      expect(light.tierColor(SkilientTier.shine), const Color(0xFFFACC15));
      expect(light.tierColor(SkilientTier.radiant), const Color(0xFFF472B6));
      expect(light.tierColor(SkilientTier.luminary), const Color(0xFFC084FC));
    });
  });

  group('Core Widgets', () {
    testWidgets('SkilientPostCard renders comments/share and NEVER likes/saves',
        (tester) async {
      var commentTapped = false;
      var shareTapped = false;
      int? votedPosition;

      const post = PostCard(
        id: 'post-1',
        type: 'poll',
        audience: 'university',
        body: 'Which track should we ship first for Demo Day?',
        createdAt: '2026-12-23T04:00:00Z',
        authorId: 'u-1',
        authorUsername: 'bilal',
        authorName: 'Bilal Ahmed',
        authorTier: 'flare',
        commentCount: 4,
        poll: PostPoll(
          closesAt: '2026-12-25T00:00:00Z',
          closed: false,
          myVote: 0,
          total: 10,
          options: [
            PostPollOption(position: 1, label: 'Mobile client', votes: -1),
            PostPollOption(position: 2, label: 'Check-in scanner', votes: -1),
          ],
        ),
      );

      await tester.pumpWidget(
        wrap(
          SkilientPostCard(
            post: post,
            onCommentTap: () => commentTapped = true,
            onShareTap: () => shareTapped = true,
            onVotePoll: (pos) => votedPosition = pos,
          ),
        ),
      );

      expect(find.text('Bilal Ahmed'), findsOneWidget);
      expect(find.text('Flare'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('Share to chat'), findsOneWidget);

      // Strict Skilient rule: ZERO likes, reactions, or saves on posts.
      expect(find.textContaining('Like'), findsNothing);
      expect(find.textContaining('Save'), findsNothing);
      expect(find.textContaining('Bookmark'), findsNothing);
      expect(find.textContaining('React'), findsNothing);

      await tester.tap(find.text('Mobile client'));
      expect(votedPosition, 1);

      await tester.tap(find.text('4'));
      expect(commentTapped, isTrue);

      await tester.tap(find.text('Share to chat'));
      expect(shareTapped, isTrue);
    });

    testWidgets('SurveyStrip triggers tick and cross callbacks', (tester) async {
      bool? lastAnswer;
      const question = SurveyQuestion(
        postId: 'p-1',
        dimension: 'usefulness',
        prompt: 'Was this post genuinely useful?',
      );

      await tester.pumpWidget(
        wrap(
          SurveyStrip(
            question: question,
            onAnswer: (ans) => lastAnswer = ans,
          ),
        ),
      );

      expect(find.text('Was this post genuinely useful?'), findsOneWidget);
      await tester.tap(find.byTooltip('Yes'));
      expect(lastAnswer, isTrue);
      await tester.tap(find.byTooltip('No'));
      expect(lastAnswer, isFalse);
    });

    testWidgets('QrTicketCard renders confirmed QR and offline notice',
        (tester) async {
      const ticket = EventTicket(
        registrationId: 'r-1',
        eventId: 'e-1',
        eventTitle: 'LUMS Builder Night',
        status: 'confirmed',
        qrPayload: 'skl:v1:signed-ticket',
        holderName: 'Zainab Tariq',
        place: 'SDSB Auditorium',
      );

      await tester.pumpWidget(
        wrap(
          const QrTicketCard(ticket: ticket, offline: true),
          theme: SkilientTheme.dark(),
        ),
      );

      expect(find.text('LUMS Builder Night'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text('Saved on device for offline check-in'), findsOneWidget);
    });

    testWidgets('SkilientTurnstileWidget uses overridable turnstileBuilderProvider',
        (tester) async {
      String? receivedToken;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            turnstileBuilderProvider.overrideWithValue(
              (context, {required action, required onTokenChanged, required resetCounter}) {
                return TextButton(
                  onPressed: () => onTokenChanged('tok-$action-$resetCounter'),
                  child: Text('Solve $action'),
                );
              },
            ),
          ],
          child: wrap(
            SkilientTurnstileWidget(
              action: 'email_code',
              resetCounter: 2,
              onTokenChanged: (t) => receivedToken = t,
            ),
          ),
        ),
      );

      expect(find.text('Solve email_code'), findsOneWidget);
      await tester.tap(find.text('Solve email_code'));
      expect(receivedToken, 'tok-email_code-2');
    });
  });
}
