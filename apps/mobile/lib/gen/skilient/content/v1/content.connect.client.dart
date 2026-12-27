//
//  Generated code. Do not modify.
//  source: skilient/content/v1/content.proto
//

import "package:connectrpc/connect.dart" as connect;
import "content.pb.dart" as skilientcontentv1content;
import "content.connect.spec.dart" as specs;

/// content: posts, comments, polls, post RSVPs, hides, link previews, the micro-survey, views and stats, the
/// ranked feed, and the post side of sharing (docs/azure/prd.md, service catalogue;
/// docs/azure/content-function-bins.md maps every ported SQL function to a method here).
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/content/src/refusals.ts lists
/// each with today's wording for web). Times are RFC 3339 strings; an empty string means none.
/// Post types: general | invite | announcement | event | poll | shipped. Audiences: university | global.
/// Stages: seed | limited | full | global_boost | demoted | held. Feed filters: all | ventures | events |
/// announcements | shipped | societies.
/// ---- Posts ----
extension type ContentServiceClient (connect.Transport _transport) {
  /// CreatePost writes a post with its images, event or poll (create_post). Returns the new id.
  Future<skilientcontentv1content.CreatePostResponse> createPost(
    skilientcontentv1content.CreatePostRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.createPost,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// EditPost changes a post's text within 15 minutes of posting.
  Future<skilientcontentv1content.EditPostResponse> editPost(
    skilientcontentv1content.EditPostRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.editPost,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeletePost removes the viewer's own post; returns its image paths for the browser's cache.
  Future<skilientcontentv1content.DeletePostResponse> deletePost(
    skilientcontentv1content.DeletePostRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.deletePost,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VotePoll records the viewer's one vote on an open poll.
  Future<skilientcontentv1content.VotePollResponse> votePoll(
    skilientcontentv1content.VotePollRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.votePoll,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RsvpEvent sets or clears the viewer's RSVP on an event post.
  Future<skilientcontentv1content.RsvpEventResponse> rsvpEvent(
    skilientcontentv1content.RsvpEventRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.rsvpEvent,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PostCards is everything a card needs for the ids given, in their order, skipping any the viewer can't see.
  Future<skilientcontentv1content.PostCardsResponse> postCards(
    skilientcontentv1content.PostCardsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.postCards,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PublicPost returns a post for a signed-out share preview: a global post in full with its first three comments, a
  /// university-only post as a teaser, or nothing when it is hidden or missing.
  Future<skilientcontentv1content.PublicPostResponse> publicPost(
    skilientcontentv1content.PublicPostRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.publicPost,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ListPosts is the newest-first list for a profile's Activity tab (scope author) or a chronological feed.
  Future<skilientcontentv1content.ListPostsResponse> listPosts(
    skilientcontentv1content.ListPostsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.listPosts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PinnedAnnouncement is the platform announcement pinned above the feed, if any.
  Future<skilientcontentv1content.PinnedAnnouncementResponse> pinnedAnnouncement(
    skilientcontentv1content.PinnedAnnouncementRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.pinnedAnnouncement,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PinnedUniversityAnnouncement is the viewer's university's pinned announcement, if any.
  Future<skilientcontentv1content.PinnedUniversityAnnouncementResponse> pinnedUniversityAnnouncement(
    skilientcontentv1content.PinnedUniversityAnnouncementRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.pinnedUniversityAnnouncement,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// AddComment comments on a post, or replies one level deep. Returns the new id.
  Future<skilientcontentv1content.AddCommentResponse> addComment(
    skilientcontentv1content.AddCommentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.addComment,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// DeleteComment blanks a comment: its author or the post's author.
  Future<skilientcontentv1content.DeleteCommentResponse> deleteComment(
    skilientcontentv1content.DeleteCommentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.deleteComment,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PinComment pins (or unpins) one top-level comment; the post's author only.
  Future<skilientcontentv1content.PinCommentResponse> pinComment(
    skilientcontentv1content.PinCommentRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.pinComment,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// HidePost hides (or shows again) a post from the viewer's feed.
  Future<skilientcontentv1content.HidePostResponse> hidePost(
    skilientcontentv1content.HidePostRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.hidePost,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PostComments is a post's comments in display order.
  Future<skilientcontentv1content.PostCommentsResponse> postComments(
    skilientcontentv1content.PostCommentsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.postComments,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// SurveyForPosts assigns (once) and returns the viewer's question on each post. Assigning writes, so this
  /// is not side-effect free.
  Future<skilientcontentv1content.SurveyForPostsResponse> surveyForPosts(
    skilientcontentv1content.SurveyForPostsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.surveyForPosts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// AnswerSurvey records a tick or a cross; it can change for 10 minutes.
  Future<skilientcontentv1content.AnswerSurveyResponse> answerSurvey(
    skilientcontentv1content.AnswerSurveyRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.answerSurvey,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// RecordViews records qualified views, batched by the browser (at most 100 ids).
  Future<skilientcontentv1content.RecordViewsResponse> recordViews(
    skilientcontentv1content.RecordViewsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.recordViews,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// PostInsights is the author's per-dimension results (a paid feature).
  Future<skilientcontentv1content.PostInsightsResponse> postInsights(
    skilientcontentv1content.PostInsightsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.postInsights,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// FeedPage is one page of the viewer's ranked feed and its cards. The first page builds and keeps the
  /// session's ranked list (feed_sessions), so this is not side-effect free.
  Future<skilientcontentv1content.FeedPageResponse> feedPage(
    skilientcontentv1content.FeedPageRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.feedPage,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// VisiblePosts says which posts a user may see, with each post's author (share, notifications, reports).
  Future<skilientcontentv1content.VisiblePostsResponse> visiblePosts(
    skilientcontentv1content.VisiblePostsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.visiblePosts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// LinkPreviews is the cached preview for each URL that has one (links in chat messages; W4).
  Future<skilientcontentv1content.LinkPreviewsResponse> linkPreviews(
    skilientcontentv1content.LinkPreviewsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.linkPreviews,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// QueueLinkPreviews asks for previews of links not fetched in the last 7 days (links in chat messages; W4).
  Future<skilientcontentv1content.QueueLinkPreviewsResponse> queueLinkPreviews(
    skilientcontentv1content.QueueLinkPreviewsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.queueLinkPreviews,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CanListenFeed says whether a user may listen to a feed's live topic: their university's, or the Global
  /// Feed (the all-zero id) for anyone signed in (realtime asks; the new-posts pill; W4).
  Future<skilientcontentv1content.CanListenFeedResponse> canListenFeed(
    skilientcontentv1content.CanListenFeedRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.canListenFeed,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// CommentExcerpts: the first 120 characters of comments, for notify's comment, reply and mention notices (W9).
  /// At most 200.
  Future<skilientcontentv1content.CommentExcerptsResponse> commentExcerpts(
    skilientcontentv1content.CommentExcerptsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.commentExcerpts,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  Future<skilientcontentv1content.ReportTargetsResponse> reportTargets(
    skilientcontentv1content.ReportTargetsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.reportTargets,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcontentv1content.PostUniversityAnnouncementResponse> postUniversityAnnouncement(
    skilientcontentv1content.PostUniversityAnnouncementRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.postUniversityAnnouncement,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcontentv1content.EndUniversityAnnouncementResponse> endUniversityAnnouncement(
    skilientcontentv1content.EndUniversityAnnouncementRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.endUniversityAnnouncement,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcontentv1content.UniversityAnnouncementsResponse> universityAnnouncements(
    skilientcontentv1content.UniversityAnnouncementsRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.universityAnnouncements,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<skilientcontentv1content.UniversityHideTargetResponse> universityHideTarget(
    skilientcontentv1content.UniversityHideTargetRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.ContentService.universityHideTarget,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
