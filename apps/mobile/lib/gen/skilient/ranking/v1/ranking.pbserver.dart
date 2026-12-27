// This is a generated file - do not edit.
//
// Generated from skilient/ranking/v1/ranking.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'ranking.pb.dart' as $0;
import 'ranking.pbjson.dart';

export 'ranking.pb.dart';

abstract class RankingServiceBase extends $pb.GeneratedService {
  $async.Future<$0.LeaderboardResponse> leaderboard(
      $pb.ServerContext ctx, $0.LeaderboardRequest request);
  $async.Future<$0.LeaderboardMeResponse> leaderboardMe(
      $pb.ServerContext ctx, $0.LeaderboardMeRequest request);
  $async.Future<$0.LeaderboardFiltersResponse> leaderboardFilters(
      $pb.ServerContext ctx, $0.LeaderboardFiltersRequest request);
  $async.Future<$0.MyScoreResponse> myScore(
      $pb.ServerContext ctx, $0.MyScoreRequest request);
  $async.Future<$0.TiersForResponse> tiersFor(
      $pb.ServerContext ctx, $0.TiersForRequest request);
  $async.Future<$0.TiersOfResponse> tiersOf(
      $pb.ServerContext ctx, $0.TiersOfRequest request);
  $async.Future<$0.RankingFlagQueueResponse> rankingFlagQueue(
      $pb.ServerContext ctx, $0.RankingFlagQueueRequest request);
  $async.Future<$0.RankingFlagCaseResponse> rankingFlagCase(
      $pb.ServerContext ctx, $0.RankingFlagCaseRequest request);
  $async.Future<$0.ClaimRankingFlagResponse> claimRankingFlag(
      $pb.ServerContext ctx, $0.ClaimRankingFlagRequest request);
  $async.Future<$0.ReviewRankingFlagResponse> reviewRankingFlag(
      $pb.ServerContext ctx, $0.ReviewRankingFlagRequest request);
  $async.Future<$0.ExamPeriodListResponse> examPeriodList(
      $pb.ServerContext ctx, $0.ExamPeriodListRequest request);
  $async.Future<$0.AddExamPeriodResponse> addExamPeriod(
      $pb.ServerContext ctx, $0.AddExamPeriodRequest request);
  $async.Future<$0.RemoveExamPeriodResponse> removeExamPeriod(
      $pb.ServerContext ctx, $0.RemoveExamPeriodRequest request);
  $async.Future<$0.UniExamPeriodsResponse> uniExamPeriods(
      $pb.ServerContext ctx, $0.UniExamPeriodsRequest request);
  $async.Future<$0.UniAddExamPeriodResponse> uniAddExamPeriod(
      $pb.ServerContext ctx, $0.UniAddExamPeriodRequest request);
  $async.Future<$0.UniRemoveExamPeriodResponse> uniRemoveExamPeriod(
      $pb.ServerContext ctx, $0.UniRemoveExamPeriodRequest request);
  $async.Future<$0.ScoredStudentsResponse> scoredStudents(
      $pb.ServerContext ctx, $0.ScoredStudentsRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'Leaderboard':
        return $0.LeaderboardRequest();
      case 'LeaderboardMe':
        return $0.LeaderboardMeRequest();
      case 'LeaderboardFilters':
        return $0.LeaderboardFiltersRequest();
      case 'MyScore':
        return $0.MyScoreRequest();
      case 'TiersFor':
        return $0.TiersForRequest();
      case 'TiersOf':
        return $0.TiersOfRequest();
      case 'RankingFlagQueue':
        return $0.RankingFlagQueueRequest();
      case 'RankingFlagCase':
        return $0.RankingFlagCaseRequest();
      case 'ClaimRankingFlag':
        return $0.ClaimRankingFlagRequest();
      case 'ReviewRankingFlag':
        return $0.ReviewRankingFlagRequest();
      case 'ExamPeriodList':
        return $0.ExamPeriodListRequest();
      case 'AddExamPeriod':
        return $0.AddExamPeriodRequest();
      case 'RemoveExamPeriod':
        return $0.RemoveExamPeriodRequest();
      case 'UniExamPeriods':
        return $0.UniExamPeriodsRequest();
      case 'UniAddExamPeriod':
        return $0.UniAddExamPeriodRequest();
      case 'UniRemoveExamPeriod':
        return $0.UniRemoveExamPeriodRequest();
      case 'ScoredStudents':
        return $0.ScoredStudentsRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'Leaderboard':
        return leaderboard(ctx, request as $0.LeaderboardRequest);
      case 'LeaderboardMe':
        return leaderboardMe(ctx, request as $0.LeaderboardMeRequest);
      case 'LeaderboardFilters':
        return leaderboardFilters(ctx, request as $0.LeaderboardFiltersRequest);
      case 'MyScore':
        return myScore(ctx, request as $0.MyScoreRequest);
      case 'TiersFor':
        return tiersFor(ctx, request as $0.TiersForRequest);
      case 'TiersOf':
        return tiersOf(ctx, request as $0.TiersOfRequest);
      case 'RankingFlagQueue':
        return rankingFlagQueue(ctx, request as $0.RankingFlagQueueRequest);
      case 'RankingFlagCase':
        return rankingFlagCase(ctx, request as $0.RankingFlagCaseRequest);
      case 'ClaimRankingFlag':
        return claimRankingFlag(ctx, request as $0.ClaimRankingFlagRequest);
      case 'ReviewRankingFlag':
        return reviewRankingFlag(ctx, request as $0.ReviewRankingFlagRequest);
      case 'ExamPeriodList':
        return examPeriodList(ctx, request as $0.ExamPeriodListRequest);
      case 'AddExamPeriod':
        return addExamPeriod(ctx, request as $0.AddExamPeriodRequest);
      case 'RemoveExamPeriod':
        return removeExamPeriod(ctx, request as $0.RemoveExamPeriodRequest);
      case 'UniExamPeriods':
        return uniExamPeriods(ctx, request as $0.UniExamPeriodsRequest);
      case 'UniAddExamPeriod':
        return uniAddExamPeriod(ctx, request as $0.UniAddExamPeriodRequest);
      case 'UniRemoveExamPeriod':
        return uniRemoveExamPeriod(
            ctx, request as $0.UniRemoveExamPeriodRequest);
      case 'ScoredStudents':
        return scoredStudents(ctx, request as $0.ScoredStudentsRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => RankingServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => RankingServiceBase$messageJson;
}
