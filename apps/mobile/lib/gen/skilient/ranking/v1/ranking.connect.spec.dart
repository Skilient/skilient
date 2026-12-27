//
//  Generated code. Do not modify.
//  source: skilient/ranking/v1/ranking.proto
//

import "package:connectrpc/connect.dart" as connect;
import "ranking.pb.dart" as skilientrankingv1ranking;

/// ranking: the score formula, the nightly run, tiers, leaderboards, the score page, anti-gaming flags,
/// adjustments, snapshots and exam periods (docs/azure/prd.md, service catalogue; docs/azure/ranking-function-bins.md
/// maps every ported SQL function to a method here).
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/ranking/src/refusals.ts lists each
/// with today's wording for web). Times are RFC 3339 strings and dates YYYY-MM-DD; an empty string means none.
/// Names, usernames, avatars and university names are people's: methods return ids, and web asks people's
/// ProfileCards for the faces. Tiers: raw | spark | flare | shine | radiant | luminary ("" for none).
/// Others see rank, tier and weekly change, never points; the owner sees every component on the score page.
/// ---- Students ----
abstract final class RankingService {
  /// Fully-qualified name of the RankingService service.
  static const name = 'skilient.ranking.v1.RankingService';

  /// Leaderboard is one page of a board (50 after a position): the reader's university (optionally one
  /// department and one batch) or global. Opted-out, unranked and deleting students are left out, and blocked
  /// people skipped (ranks keep their gaps).
  static const leaderboard = connect.Spec(
    '/$name/Leaderboard',
    connect.StreamType.unary,
    skilientrankingv1ranking.LeaderboardRequest.new,
    skilientrankingv1ranking.LeaderboardResponse.new,
  );

  /// LeaderboardMe is the reader's own place on a board, pinned above it.
  static const leaderboardMe = connect.Spec(
    '/$name/LeaderboardMe',
    connect.StreamType.unary,
    skilientrankingv1ranking.LeaderboardMeRequest.new,
    skilientrankingv1ranking.LeaderboardMeResponse.new,
  );

  /// LeaderboardFilters lists the departments (as people's department hashes) and batches of the reader's
  /// university, for the board's filters.
  static const leaderboardFilters = connect.Spec(
    '/$name/LeaderboardFilters',
    connect.StreamType.unary,
    skilientrankingv1ranking.LeaderboardFiltersRequest.new,
    skilientrankingv1ranking.LeaderboardFiltersResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// MyScore is the score page: the published components (JSON), the change since the last snapshot, decay, the
  /// exam pause, a held gain and what the next tier needs.
  static const myScore = connect.Spec(
    '/$name/MyScore',
    connect.StreamType.unary,
    skilientrankingv1ranking.MyScoreRequest.new,
    skilientrankingv1ranking.MyScoreResponse.new,
  );

  /// TiersFor is the tier of each person on a page of cards (at most 200), for a signed-in reader; blocked people
  /// and those without a tier are left out. One call per page.
  static const tiersFor = connect.Spec(
    '/$name/TiersFor',
    connect.StreamType.unary,
    skilientrankingv1ranking.TiersForRequest.new,
    skilientrankingv1ranking.TiersForResponse.new,
  );

  /// TiersOf is the published tier of each person for services that show it without a reader (the CV, talent
  /// search, /ops). At most 500.
  static const tiersOf = connect.Spec(
    '/$name/TiersOf',
    connect.StreamType.unary,
    skilientrankingv1ranking.TiersOfRequest.new,
    skilientrankingv1ranking.TiersOfResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// RankingFlagQueue lists open flags, oldest first, or those reviewed in the last 30 days ("reviewed").
  static const rankingFlagQueue = connect.Spec(
    '/$name/RankingFlagQueue',
    connect.StreamType.unary,
    skilientrankingv1ranking.RankingFlagQueueRequest.new,
    skilientrankingv1ranking.RankingFlagQueueResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// RankingFlagCase is one flag with its members' published scores and the endorsements behind it.
  static const rankingFlagCase = connect.Spec(
    '/$name/RankingFlagCase',
    connect.StreamType.unary,
    skilientrankingv1ranking.RankingFlagCaseRequest.new,
    skilientrankingv1ranking.RankingFlagCaseResponse.new,
  );

  /// ClaimRankingFlag claims (or releases) a flag to review; never one about yourself.
  static const claimRankingFlag = connect.Spec(
    '/$name/ClaimRankingFlag',
    connect.StreamType.unary,
    skilientrankingv1ranking.ClaimRankingFlagRequest.new,
    skilientrankingv1ranking.ClaimRankingFlagResponse.new,
  );

  /// ReviewRankingFlag clears or upholds a claimed flag. An upheld rapid gain becomes a negative adjustment.
  static const reviewRankingFlag = connect.Spec(
    '/$name/ReviewRankingFlag',
    connect.StreamType.unary,
    skilientrankingv1ranking.ReviewRankingFlagRequest.new,
    skilientrankingv1ranking.ReviewRankingFlagResponse.new,
  );

  static const examPeriodList = connect.Spec(
    '/$name/ExamPeriodList',
    connect.StreamType.unary,
    skilientrankingv1ranking.ExamPeriodListRequest.new,
    skilientrankingv1ranking.ExamPeriodListResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// AddExamPeriod adds a university's exam period: at most 45 days, no overlap.
  static const addExamPeriod = connect.Spec(
    '/$name/AddExamPeriod',
    connect.StreamType.unary,
    skilientrankingv1ranking.AddExamPeriodRequest.new,
    skilientrankingv1ranking.AddExamPeriodResponse.new,
  );

  static const removeExamPeriod = connect.Spec(
    '/$name/RemoveExamPeriod',
    connect.StreamType.unary,
    skilientrankingv1ranking.RemoveExamPeriodRequest.new,
    skilientrankingv1ranking.RemoveExamPeriodResponse.new,
  );

  static const uniExamPeriods = connect.Spec(
    '/$name/UniExamPeriods',
    connect.StreamType.unary,
    skilientrankingv1ranking.UniExamPeriodsRequest.new,
    skilientrankingv1ranking.UniExamPeriodsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// UniAddExamPeriod: at most 45 days, no overlap, at most 90 exam days a calendar year.
  static const uniAddExamPeriod = connect.Spec(
    '/$name/UniAddExamPeriod',
    connect.StreamType.unary,
    skilientrankingv1ranking.UniAddExamPeriodRequest.new,
    skilientrankingv1ranking.UniAddExamPeriodResponse.new,
  );

  static const uniRemoveExamPeriod = connect.Spec(
    '/$name/UniRemoveExamPeriod',
    connect.StreamType.unary,
    skilientrankingv1ranking.UniRemoveExamPeriodRequest.new,
    skilientrankingv1ranking.UniRemoveExamPeriodResponse.new,
  );

  /// ScoredStudents: students with a published score, by user id, a page at a time (notify's formula notice, W9).
  static const scoredStudents = connect.Spec(
    '/$name/ScoredStudents',
    connect.StreamType.unary,
    skilientrankingv1ranking.ScoredStudentsRequest.new,
    skilientrankingv1ranking.ScoredStudentsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );
}
