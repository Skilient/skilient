//
//  Generated code. Do not modify.
//  source: skilient/ranking/v1/ranking.proto
//

import "package:connectrpc/connect.dart" as connect;
import "ranking.pb.dart" as skilientrankingv1ranking;
import "ranking.connect.spec.dart" as specs;

/// ranking: the score formula, the nightly run, tiers, leaderboards, the score page, anti-gaming flags,
/// adjustments, snapshots and exam periods (docs/azure/prd.md, service catalogue; docs/azure/ranking-function-bins.md
/// maps every ported SQL function to a method here).
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/ranking/src/refusals.ts lists each
/// with today's wording for web). Times are RFC 3339 strings and dates YYYY-MM-DD; an empty string means none.
/// Names, usernames, avatars and university names are people's: methods return ids, and web asks people's
/// ProfileCards for the faces. Tiers: raw | spark | flare | shine | radiant | luminary ("" for none).
/// Others see rank, tier and weekly change, never points; the owner sees every component on the score page.
/// ---- Students ----
extension type RankingServiceClient (connect.Transport _transport) {
  /// Leaderboard is one page of a board (50 after a position): the reader's university (optionally one
  /// department and one batch) or global. Opted-out, unranked and deleting students are left out, and blocked
  /// people skipped (ranks keep their gaps).
  Future<skilientrankingv1ranking.LeaderboardResponse> leaderboard(
    skilientrankingv1ranking.LeaderboardRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.leaderboard,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// LeaderboardMe is the reader's own place on a board, pinned above it.
  Future<skilientrankingv1ranking.LeaderboardMeResponse> leaderboardMe(
    skilientrankingv1ranking.LeaderboardMeRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.leaderboardMe,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// LeaderboardFilters lists the departments (as people's department hashes) and batches of the reader's
  /// university, for the board's filters.
  Future<skilientrankingv1ranking.LeaderboardFiltersResponse> leaderboardFilters(
    skilientrankingv1ranking.LeaderboardFiltersRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.leaderboardFilters,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// MyScore is the score page: the published components (JSON), the change since the last snapshot, decay, the
  /// exam pause, a held gain and what the next tier needs.
  Future<skilientrankingv1ranking.MyScoreResponse> myScore(
    skilientrankingv1ranking.MyScoreRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.myScore,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// TiersFor is the tier of each person on a page of cards (at most 200), for a signed-in reader; blocked people
  /// and those without a tier are left out. One call per page.
  Future<skilientrankingv1ranking.TiersForResponse> tiersFor(
    skilientrankingv1ranking.TiersForRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.tiersFor,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// TiersOf is the published tier of each person for services that show it without a reader (the CV, talent
  /// search, /ops). At most 500.
  Future<skilientrankingv1ranking.TiersOfResponse> tiersOf(
    skilientrankingv1ranking.TiersOfRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.tiersOf,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RankingFlagQueue lists open flags, oldest first, or those reviewed in the last 30 days ("reviewed").
  Future<skilientrankingv1ranking.RankingFlagQueueResponse> rankingFlagQueue(
    skilientrankingv1ranking.RankingFlagQueueRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.rankingFlagQueue,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RankingFlagCase is one flag with its members' published scores and the endorsements behind it.
  Future<skilientrankingv1ranking.RankingFlagCaseResponse> rankingFlagCase(
    skilientrankingv1ranking.RankingFlagCaseRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.rankingFlagCase,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ClaimRankingFlag claims (or releases) a flag to review; never one about yourself.
  Future<skilientrankingv1ranking.ClaimRankingFlagResponse> claimRankingFlag(
    skilientrankingv1ranking.ClaimRankingFlagRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.claimRankingFlag,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ReviewRankingFlag clears or upholds a claimed flag. An upheld rapid gain becomes a negative adjustment.
  Future<skilientrankingv1ranking.ReviewRankingFlagResponse> reviewRankingFlag(
    skilientrankingv1ranking.ReviewRankingFlagRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.reviewRankingFlag,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientrankingv1ranking.ExamPeriodListResponse> examPeriodList(
    skilientrankingv1ranking.ExamPeriodListRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.examPeriodList,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// AddExamPeriod adds a university's exam period: at most 45 days, no overlap.
  Future<skilientrankingv1ranking.AddExamPeriodResponse> addExamPeriod(
    skilientrankingv1ranking.AddExamPeriodRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.addExamPeriod,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientrankingv1ranking.RemoveExamPeriodResponse> removeExamPeriod(
    skilientrankingv1ranking.RemoveExamPeriodRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.removeExamPeriod,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientrankingv1ranking.UniExamPeriodsResponse> uniExamPeriods(
    skilientrankingv1ranking.UniExamPeriodsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.uniExamPeriods,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// UniAddExamPeriod: at most 45 days, no overlap, at most 90 exam days a calendar year.
  Future<skilientrankingv1ranking.UniAddExamPeriodResponse> uniAddExamPeriod(
    skilientrankingv1ranking.UniAddExamPeriodRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.uniAddExamPeriod,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientrankingv1ranking.UniRemoveExamPeriodResponse> uniRemoveExamPeriod(
    skilientrankingv1ranking.UniRemoveExamPeriodRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.uniRemoveExamPeriod,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ScoredStudents: students with a published score, by user id, a page at a time (notify's formula notice, W9).
  Future<skilientrankingv1ranking.ScoredStudentsResponse> scoredStudents(
    skilientrankingv1ranking.ScoredStudentsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.RankingService.scoredStudents,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
