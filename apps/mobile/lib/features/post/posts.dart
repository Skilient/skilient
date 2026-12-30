import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skilient/core/api/api_client.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/features/post/post.dart';
import 'package:skilient/features/post/post_views.dart';
import 'package:skilient/gen/skilient/content/v1/content.pb.dart';
import 'package:skilient/gen/skilient/people/v1/people.pb.dart' show BlockUserRequest, MuteUserRequest;
import 'package:skilient/providers.dart';
import 'package:skilient/shared/people_cards.dart';

/// Every post on screen, by id. Lists hold ids and cards read the post here, so a vote on a post's own page also
/// shows in the feed under it.
final postsProvider = NotifierProvider<Posts, Map<String, Post>>(Posts.new);

class Posts extends Notifier<Map<String, Post>> {
  /// Content's limit for `PostCards` and `SurveyForPosts`.
  static const _atOnce = 50;

  @override
  Map<String, Post> build() {
    ref.watch(viewerIdProvider);
    return const {};
  }

  ApiClient get _api => ref.read(apiClientProvider);

  /// Keeps [cards] with their authors' tiers and this reader's survey questions, one call each for all of them
  /// (web's `decorate`). A card can do without either, so neither failing keeps it back.
  Future<void> add(List<PostCard> cards) async {
    if (cards.isEmpty) return;
    final viewer = ref.read(viewerIdProvider);
    final (tiers, surveys) = await (_tiers(cards), _surveys(cards)).wait;
    if (!ref.mounted || viewer != ref.read(viewerIdProvider)) return;
    state = {...state, for (final card in cards) card.id: _decorated(card, tiers[card.authorId], surveys?[card.id], keepSurvey: surveys == null)};
  }

  Post _decorated(PostCard card, String? tier, SurveyForPostsResponse_Entry? entry, {required bool keepSurvey}) {
    final before = state[card.id];
    return Post(
      card,
      tier: tier,
      survey: keepSurvey
          ? before?.survey
          : entry == null || entry.questionId == 0 || entry.question.isEmpty
          ? null
          : PostSurvey(question: entry.question, answer: entry.myAnswer.isEmpty ? null : entry.myAnswer == 'yes', canChange: entry.canChange),
      publicLine: keepSurvey
          ? before?.publicLine ?? const []
          : [
              for (final part in entry?.publicLine ?? const <SurveyForPostsResponse_PublicPart>[])
                if (part.dimension == 'informative' || part.dimension == 'interesting') part,
            ],
    );
  }

  Future<Map<String, String>> _tiers(List<PostCard> cards) async {
    try {
      return await ref.read(peopleCardsProvider).tiers(cards.map((c) => c.authorId));
    } on Object {
      return const {};
    }
  }

  /// Null when it couldn't be asked.
  Future<Map<String, SurveyForPostsResponse_Entry>?> _surveys(List<PostCard> cards) async {
    try {
      final reply = await _api.content.surveyForPosts(SurveyForPostsRequest(postIds: cards.map((c) => c.id).take(_atOnce)));
      return {for (final entry in reply.entries) entry.postId: entry};
    } on Object {
      return null;
    }
  }

  /// Shows [cards] kept from the last visit until newer ones arrive.
  void addSaved(Iterable<PostCard> cards) => state = {for (final card in cards) card.id: Post(card), ...state};

  /// Reads posts by id and returns those this reader may see, in the order asked.
  Future<List<String>> load(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final reply = await _api.content.postCards(PostCardsRequest(postIds: ids.take(_atOnce)));
    if (!ref.mounted) return const [];
    await add(reply.cards);
    final found = {for (final card in reply.cards) card.id};
    if (ref.mounted) _forget(ids.where((id) => !found.contains(id)));
    return ids.where(found.contains).toList();
  }

  void _forget(Iterable<String> ids) {
    final gone = ids.toSet();
    if (state.keys.any(gone.contains)) state = {...state}..removeWhere((id, _) => gone.contains(id));
  }

  void _change(String id, Post Function(Post post) change) {
    final post = state[id];
    if (post != null) state = {...state, id: change(post)};
  }

  /// The card again, after something on it changed on the server. What is shown stays when that fails.
  Future<void> _reread(String id) async {
    try {
      final reply = await _api.content.postCards(PostCardsRequest(postIds: [id]));
      final card = reply.cards.firstOrNull;
      if (!ref.mounted) return;
      if (card == null) return _forget([id]);
      _change(id, (post) => Post(card, tier: post.tier, survey: post.survey, publicLine: post.publicLine, folded: post.folded));
    } on Object {
      // The next read brings it.
    }
  }

  /// Runs a change that already shows, and takes it back when it fails. A refusal means the card was out of date.
  Future<void> _attempt(String id, Future<void> Function() call, {required Post Function(Post post) undo}) async {
    try {
      await call();
    } catch (error) {
      if (ref.mounted) {
        _change(id, undo);
        if (ApiFailure.from(error).kind == FailureKind.refused) unawaited(_reread(id));
      }
      rethrow;
    }
  }

  Future<void> vote(String id, int position, {required UserAction action}) async {
    final before = state[id]?.card.poll;
    if (before == null) return;
    _change(
      id,
      (post) => post.withCard(
        (card) => card.poll
          ..myVote = position
          ..total += 1,
      ),
    );
    await _attempt(
      id,
      () => _api.content.votePoll(
        VotePollRequest(postId: id, position: position),
        headers: action.headers,
      ),
      undo: (post) => post.withCard((card) => card.poll = before.deepCopy()),
    );
    // Voting is what shows the counts.
    await _reread(id);
  }

  /// `going`, `interested`, or empty to take it back.
  Future<void> rsvp(String id, String status) async {
    final before = state[id]?.card.event;
    if (before == null) return;
    _change(
      id,
      (post) => post.withCard((card) {
        int count(String kind, int now) => now + (status == kind ? 1 : 0) - (before.mine == kind ? 1 : 0);
        card.event
          ..going = count('going', before.going)
          ..interested = count('interested', before.interested)
          ..mine = status;
      }),
    );
    await _attempt(
      id,
      () => _api.content.rsvpEvent(
        RsvpEventRequest(postId: id, status: status),
        headers: UserAction().headers,
      ),
      undo: (post) => post.withCard((card) => card.event = before.deepCopy()),
    );
  }

  Future<void> edit(String id, String body, {required UserAction action}) async {
    await _api.content.editPost(
      EditPostRequest(postId: id, body: body),
      headers: action.headers,
    );
    if (!ref.mounted) return;
    _change(
      id,
      (post) => post.withCard(
        (card) => card
          ..body = body
          ..editedAt = DateTime.now().toUtc().toIso8601String(),
      ),
    );
    // A link in the new text brings another preview.
    unawaited(_reread(id));
  }

  Future<void> delete(String id, {required UserAction action}) async {
    await _api.content.deletePost(DeletePostRequest(postId: id), headers: action.headers);
    if (ref.mounted) _forget([id]);
  }

  Future<void> hide(String id, {required bool hide}) async {
    await _api.content.hidePost(
      HidePostRequest(postId: id, hide: hide),
      headers: UserAction().headers,
    );
    if (ref.mounted) _change(id, (post) => post.withFolded(hide ? Folded.hidden : null));
  }

  Future<void> mute(Post post, {required bool mute}) async {
    await _api.people.muteUser(
      MuteUserRequest(username: post.card.authorUsername, mute: mute),
      headers: UserAction().headers,
    );
    if (ref.mounted) _change(post.id, (p) => p.withFolded(mute ? Folded.muted : null));
  }

  /// Blocks the author. Neither sees the other's posts from then on, so all of theirs go at once.
  Future<void> block(Post post) async {
    await _api.people.blockUser(BlockUserRequest(username: post.card.authorUsername), headers: UserAction().headers);
    if (!ref.mounted) return;
    forgetAuthor(post.card.authorId);
  }

  void forgetAuthor(String userId) {
    ref.read(peopleCardsProvider).forget(userId);
    _forget([
      for (final post in state.values)
        if (post.card.authorId == userId) post.id,
    ]);
  }

  /// Answers the survey. Content takes an answer only from someone whose view it has, so that goes first.
  Future<void> answer(String id, bool yes, {required Duration latency}) async {
    await ref.read(viewTrackerProvider).ensureSent(id);
    try {
      await _api.content.answerSurvey(
        AnswerSurveyRequest(postId: id, answer: yes, latencyMs: latency.inMilliseconds),
        headers: UserAction().headers,
      );
    } catch (error) {
      if (ref.mounted && ApiFailure.from(error).reason == 'answer_final') {
        _change(id, (post) => post.withSurvey(PostSurvey(question: post.survey!.question, answer: post.survey!.answer)));
      }
      rethrow;
    }
    if (!ref.mounted) return;
    _change(id, (post) => post.withSurvey(PostSurvey(question: post.survey!.question, answer: yes, canChange: post.survey!.answer == null || post.survey!.canChange)));
  }

  void setCommentCount(String id, int count) {
    if (state[id] case final post? when post.card.commentCount != count) _change(id, (p) => p.withCard((card) => card.commentCount = count));
  }
}
