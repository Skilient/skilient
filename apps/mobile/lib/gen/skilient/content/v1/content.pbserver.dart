// This is a generated file - do not edit.
//
// Generated from skilient/content/v1/content.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'content.pb.dart' as $0;
import 'content.pbjson.dart';

export 'content.pb.dart';

abstract class ContentServiceBase extends $pb.GeneratedService {
  $async.Future<$0.CreatePostResponse> createPost(
      $pb.ServerContext ctx, $0.CreatePostRequest request);
  $async.Future<$0.EditPostResponse> editPost(
      $pb.ServerContext ctx, $0.EditPostRequest request);
  $async.Future<$0.DeletePostResponse> deletePost(
      $pb.ServerContext ctx, $0.DeletePostRequest request);
  $async.Future<$0.VotePollResponse> votePoll(
      $pb.ServerContext ctx, $0.VotePollRequest request);
  $async.Future<$0.RsvpEventResponse> rsvpEvent(
      $pb.ServerContext ctx, $0.RsvpEventRequest request);
  $async.Future<$0.PostCardsResponse> postCards(
      $pb.ServerContext ctx, $0.PostCardsRequest request);
  $async.Future<$0.PublicPostResponse> publicPost(
      $pb.ServerContext ctx, $0.PublicPostRequest request);
  $async.Future<$0.ListPostsResponse> listPosts(
      $pb.ServerContext ctx, $0.ListPostsRequest request);
  $async.Future<$0.PinnedAnnouncementResponse> pinnedAnnouncement(
      $pb.ServerContext ctx, $0.PinnedAnnouncementRequest request);
  $async.Future<$0.PinnedUniversityAnnouncementResponse>
      pinnedUniversityAnnouncement($pb.ServerContext ctx,
          $0.PinnedUniversityAnnouncementRequest request);
  $async.Future<$0.AddCommentResponse> addComment(
      $pb.ServerContext ctx, $0.AddCommentRequest request);
  $async.Future<$0.DeleteCommentResponse> deleteComment(
      $pb.ServerContext ctx, $0.DeleteCommentRequest request);
  $async.Future<$0.PinCommentResponse> pinComment(
      $pb.ServerContext ctx, $0.PinCommentRequest request);
  $async.Future<$0.HidePostResponse> hidePost(
      $pb.ServerContext ctx, $0.HidePostRequest request);
  $async.Future<$0.PostCommentsResponse> postComments(
      $pb.ServerContext ctx, $0.PostCommentsRequest request);
  $async.Future<$0.SurveyForPostsResponse> surveyForPosts(
      $pb.ServerContext ctx, $0.SurveyForPostsRequest request);
  $async.Future<$0.AnswerSurveyResponse> answerSurvey(
      $pb.ServerContext ctx, $0.AnswerSurveyRequest request);
  $async.Future<$0.RecordViewsResponse> recordViews(
      $pb.ServerContext ctx, $0.RecordViewsRequest request);
  $async.Future<$0.PostInsightsResponse> postInsights(
      $pb.ServerContext ctx, $0.PostInsightsRequest request);
  $async.Future<$0.FeedPageResponse> feedPage(
      $pb.ServerContext ctx, $0.FeedPageRequest request);
  $async.Future<$0.VisiblePostsResponse> visiblePosts(
      $pb.ServerContext ctx, $0.VisiblePostsRequest request);
  $async.Future<$0.LinkPreviewsResponse> linkPreviews(
      $pb.ServerContext ctx, $0.LinkPreviewsRequest request);
  $async.Future<$0.QueueLinkPreviewsResponse> queueLinkPreviews(
      $pb.ServerContext ctx, $0.QueueLinkPreviewsRequest request);
  $async.Future<$0.CanListenFeedResponse> canListenFeed(
      $pb.ServerContext ctx, $0.CanListenFeedRequest request);
  $async.Future<$0.CommentExcerptsResponse> commentExcerpts(
      $pb.ServerContext ctx, $0.CommentExcerptsRequest request);
  $async.Future<$0.ReportTargetsResponse> reportTargets(
      $pb.ServerContext ctx, $0.ReportTargetsRequest request);
  $async.Future<$0.PostUniversityAnnouncementResponse>
      postUniversityAnnouncement(
          $pb.ServerContext ctx, $0.PostUniversityAnnouncementRequest request);
  $async.Future<$0.EndUniversityAnnouncementResponse> endUniversityAnnouncement(
      $pb.ServerContext ctx, $0.EndUniversityAnnouncementRequest request);
  $async.Future<$0.UniversityAnnouncementsResponse> universityAnnouncements(
      $pb.ServerContext ctx, $0.UniversityAnnouncementsRequest request);
  $async.Future<$0.UniversityHideTargetResponse> universityHideTarget(
      $pb.ServerContext ctx, $0.UniversityHideTargetRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'CreatePost':
        return $0.CreatePostRequest();
      case 'EditPost':
        return $0.EditPostRequest();
      case 'DeletePost':
        return $0.DeletePostRequest();
      case 'VotePoll':
        return $0.VotePollRequest();
      case 'RsvpEvent':
        return $0.RsvpEventRequest();
      case 'PostCards':
        return $0.PostCardsRequest();
      case 'PublicPost':
        return $0.PublicPostRequest();
      case 'ListPosts':
        return $0.ListPostsRequest();
      case 'PinnedAnnouncement':
        return $0.PinnedAnnouncementRequest();
      case 'PinnedUniversityAnnouncement':
        return $0.PinnedUniversityAnnouncementRequest();
      case 'AddComment':
        return $0.AddCommentRequest();
      case 'DeleteComment':
        return $0.DeleteCommentRequest();
      case 'PinComment':
        return $0.PinCommentRequest();
      case 'HidePost':
        return $0.HidePostRequest();
      case 'PostComments':
        return $0.PostCommentsRequest();
      case 'SurveyForPosts':
        return $0.SurveyForPostsRequest();
      case 'AnswerSurvey':
        return $0.AnswerSurveyRequest();
      case 'RecordViews':
        return $0.RecordViewsRequest();
      case 'PostInsights':
        return $0.PostInsightsRequest();
      case 'FeedPage':
        return $0.FeedPageRequest();
      case 'VisiblePosts':
        return $0.VisiblePostsRequest();
      case 'LinkPreviews':
        return $0.LinkPreviewsRequest();
      case 'QueueLinkPreviews':
        return $0.QueueLinkPreviewsRequest();
      case 'CanListenFeed':
        return $0.CanListenFeedRequest();
      case 'CommentExcerpts':
        return $0.CommentExcerptsRequest();
      case 'ReportTargets':
        return $0.ReportTargetsRequest();
      case 'PostUniversityAnnouncement':
        return $0.PostUniversityAnnouncementRequest();
      case 'EndUniversityAnnouncement':
        return $0.EndUniversityAnnouncementRequest();
      case 'UniversityAnnouncements':
        return $0.UniversityAnnouncementsRequest();
      case 'UniversityHideTarget':
        return $0.UniversityHideTargetRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'CreatePost':
        return createPost(ctx, request as $0.CreatePostRequest);
      case 'EditPost':
        return editPost(ctx, request as $0.EditPostRequest);
      case 'DeletePost':
        return deletePost(ctx, request as $0.DeletePostRequest);
      case 'VotePoll':
        return votePoll(ctx, request as $0.VotePollRequest);
      case 'RsvpEvent':
        return rsvpEvent(ctx, request as $0.RsvpEventRequest);
      case 'PostCards':
        return postCards(ctx, request as $0.PostCardsRequest);
      case 'PublicPost':
        return publicPost(ctx, request as $0.PublicPostRequest);
      case 'ListPosts':
        return listPosts(ctx, request as $0.ListPostsRequest);
      case 'PinnedAnnouncement':
        return pinnedAnnouncement(ctx, request as $0.PinnedAnnouncementRequest);
      case 'PinnedUniversityAnnouncement':
        return pinnedUniversityAnnouncement(
            ctx, request as $0.PinnedUniversityAnnouncementRequest);
      case 'AddComment':
        return addComment(ctx, request as $0.AddCommentRequest);
      case 'DeleteComment':
        return deleteComment(ctx, request as $0.DeleteCommentRequest);
      case 'PinComment':
        return pinComment(ctx, request as $0.PinCommentRequest);
      case 'HidePost':
        return hidePost(ctx, request as $0.HidePostRequest);
      case 'PostComments':
        return postComments(ctx, request as $0.PostCommentsRequest);
      case 'SurveyForPosts':
        return surveyForPosts(ctx, request as $0.SurveyForPostsRequest);
      case 'AnswerSurvey':
        return answerSurvey(ctx, request as $0.AnswerSurveyRequest);
      case 'RecordViews':
        return recordViews(ctx, request as $0.RecordViewsRequest);
      case 'PostInsights':
        return postInsights(ctx, request as $0.PostInsightsRequest);
      case 'FeedPage':
        return feedPage(ctx, request as $0.FeedPageRequest);
      case 'VisiblePosts':
        return visiblePosts(ctx, request as $0.VisiblePostsRequest);
      case 'LinkPreviews':
        return linkPreviews(ctx, request as $0.LinkPreviewsRequest);
      case 'QueueLinkPreviews':
        return queueLinkPreviews(ctx, request as $0.QueueLinkPreviewsRequest);
      case 'CanListenFeed':
        return canListenFeed(ctx, request as $0.CanListenFeedRequest);
      case 'CommentExcerpts':
        return commentExcerpts(ctx, request as $0.CommentExcerptsRequest);
      case 'ReportTargets':
        return reportTargets(ctx, request as $0.ReportTargetsRequest);
      case 'PostUniversityAnnouncement':
        return postUniversityAnnouncement(
            ctx, request as $0.PostUniversityAnnouncementRequest);
      case 'EndUniversityAnnouncement':
        return endUniversityAnnouncement(
            ctx, request as $0.EndUniversityAnnouncementRequest);
      case 'UniversityAnnouncements':
        return universityAnnouncements(
            ctx, request as $0.UniversityAnnouncementsRequest);
      case 'UniversityHideTarget':
        return universityHideTarget(
            ctx, request as $0.UniversityHideTargetRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => ContentServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => ContentServiceBase$messageJson;
}
