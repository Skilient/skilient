//
//  Generated code. Do not modify.
//  source: skilient/content/v1/content.proto
//

import "package:connectrpc/connect.dart" as connect;
import "content.pb.dart" as skilientcontentv1content;

/// content: posts, comments, polls, post RSVPs, hides, link previews, the micro-survey, views and stats, the
/// ranked feed, and the post side of sharing (docs/azure/prd.md, service catalogue;
/// docs/azure/content-function-bins.md maps every ported SQL function to a method here).
/// Refusals carry a short snake_case reason in the x-refusal metadata (services/content/src/refusals.ts lists
/// each with today's wording for web). Times are RFC 3339 strings; an empty string means none.
/// Post types: general | invite | announcement | event | poll | shipped. Audiences: university | global.
/// Stages: seed | limited | full | global_boost | demoted | held. Feed filters: all | ventures | events |
/// announcements | shipped | societies.
/// ---- Posts ----
abstract final class ContentService {
  /// Fully-qualified name of the ContentService service.
  static const name = 'skilient.content.v1.ContentService';

  /// CreatePost writes a post with its images, event or poll (create_post). Returns the new id.
  static const createPost = connect.Spec(
    '/$name/CreatePost',
    connect.StreamType.unary,
    skilientcontentv1content.CreatePostRequest.new,
    skilientcontentv1content.CreatePostResponse.new,
  );

  /// EditPost changes a post's text within 15 minutes of posting.
  static const editPost = connect.Spec(
    '/$name/EditPost',
    connect.StreamType.unary,
    skilientcontentv1content.EditPostRequest.new,
    skilientcontentv1content.EditPostResponse.new,
  );

  /// DeletePost removes the viewer's own post; returns its image paths for the browser's cache.
  static const deletePost = connect.Spec(
    '/$name/DeletePost',
    connect.StreamType.unary,
    skilientcontentv1content.DeletePostRequest.new,
    skilientcontentv1content.DeletePostResponse.new,
  );

  /// VotePoll records the viewer's one vote on an open poll.
  static const votePoll = connect.Spec(
    '/$name/VotePoll',
    connect.StreamType.unary,
    skilientcontentv1content.VotePollRequest.new,
    skilientcontentv1content.VotePollResponse.new,
  );

  /// RsvpEvent sets or clears the viewer's RSVP on an event post.
  static const rsvpEvent = connect.Spec(
    '/$name/RsvpEvent',
    connect.StreamType.unary,
    skilientcontentv1content.RsvpEventRequest.new,
    skilientcontentv1content.RsvpEventResponse.new,
  );

  /// PostCards is everything a card needs for the ids given, in their order, skipping any the viewer can't see.
  static const postCards = connect.Spec(
    '/$name/PostCards',
    connect.StreamType.unary,
    skilientcontentv1content.PostCardsRequest.new,
    skilientcontentv1content.PostCardsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// PublicPost returns a post for a signed-out share preview: a global post in full with its first three comments, a
  /// university-only post as a teaser, or nothing when it is hidden or missing.
  static const publicPost = connect.Spec(
    '/$name/PublicPost',
    connect.StreamType.unary,
    skilientcontentv1content.PublicPostRequest.new,
    skilientcontentv1content.PublicPostResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ListPosts is the newest-first list for a profile's Activity tab (scope author) or a chronological feed.
  static const listPosts = connect.Spec(
    '/$name/ListPosts',
    connect.StreamType.unary,
    skilientcontentv1content.ListPostsRequest.new,
    skilientcontentv1content.ListPostsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// PinnedAnnouncement is the platform announcement pinned above the feed, if any.
  static const pinnedAnnouncement = connect.Spec(
    '/$name/PinnedAnnouncement',
    connect.StreamType.unary,
    skilientcontentv1content.PinnedAnnouncementRequest.new,
    skilientcontentv1content.PinnedAnnouncementResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// PinnedUniversityAnnouncement is the viewer's university's pinned announcement, if any.
  static const pinnedUniversityAnnouncement = connect.Spec(
    '/$name/PinnedUniversityAnnouncement',
    connect.StreamType.unary,
    skilientcontentv1content.PinnedUniversityAnnouncementRequest.new,
    skilientcontentv1content.PinnedUniversityAnnouncementResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// AddComment comments on a post, or replies one level deep. Returns the new id.
  static const addComment = connect.Spec(
    '/$name/AddComment',
    connect.StreamType.unary,
    skilientcontentv1content.AddCommentRequest.new,
    skilientcontentv1content.AddCommentResponse.new,
  );

  /// DeleteComment blanks a comment: its author or the post's author.
  static const deleteComment = connect.Spec(
    '/$name/DeleteComment',
    connect.StreamType.unary,
    skilientcontentv1content.DeleteCommentRequest.new,
    skilientcontentv1content.DeleteCommentResponse.new,
  );

  /// PinComment pins (or unpins) one top-level comment; the post's author only.
  static const pinComment = connect.Spec(
    '/$name/PinComment',
    connect.StreamType.unary,
    skilientcontentv1content.PinCommentRequest.new,
    skilientcontentv1content.PinCommentResponse.new,
  );

  /// HidePost hides (or shows again) a post from the viewer's feed.
  static const hidePost = connect.Spec(
    '/$name/HidePost',
    connect.StreamType.unary,
    skilientcontentv1content.HidePostRequest.new,
    skilientcontentv1content.HidePostResponse.new,
  );

  /// PostComments is a post's comments in display order.
  static const postComments = connect.Spec(
    '/$name/PostComments',
    connect.StreamType.unary,
    skilientcontentv1content.PostCommentsRequest.new,
    skilientcontentv1content.PostCommentsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// SurveyForPosts assigns (once) and returns the viewer's question on each post. Assigning writes, so this
  /// is not side-effect free.
  static const surveyForPosts = connect.Spec(
    '/$name/SurveyForPosts',
    connect.StreamType.unary,
    skilientcontentv1content.SurveyForPostsRequest.new,
    skilientcontentv1content.SurveyForPostsResponse.new,
  );

  /// AnswerSurvey records a tick or a cross; it can change for 10 minutes.
  static const answerSurvey = connect.Spec(
    '/$name/AnswerSurvey',
    connect.StreamType.unary,
    skilientcontentv1content.AnswerSurveyRequest.new,
    skilientcontentv1content.AnswerSurveyResponse.new,
  );

  /// RecordViews records qualified views, batched by the browser (at most 100 ids).
  static const recordViews = connect.Spec(
    '/$name/RecordViews',
    connect.StreamType.unary,
    skilientcontentv1content.RecordViewsRequest.new,
    skilientcontentv1content.RecordViewsResponse.new,
  );

  /// PostInsights is the author's per-dimension results (a paid feature).
  static const postInsights = connect.Spec(
    '/$name/PostInsights',
    connect.StreamType.unary,
    skilientcontentv1content.PostInsightsRequest.new,
    skilientcontentv1content.PostInsightsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// FeedPage is one page of the viewer's ranked feed and its cards. The first page builds and keeps the
  /// session's ranked list (feed_sessions), so this is not side-effect free.
  static const feedPage = connect.Spec(
    '/$name/FeedPage',
    connect.StreamType.unary,
    skilientcontentv1content.FeedPageRequest.new,
    skilientcontentv1content.FeedPageResponse.new,
  );

  /// VisiblePosts says which posts a user may see, with each post's author (share, notifications, reports).
  static const visiblePosts = connect.Spec(
    '/$name/VisiblePosts',
    connect.StreamType.unary,
    skilientcontentv1content.VisiblePostsRequest.new,
    skilientcontentv1content.VisiblePostsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// LinkPreviews is the cached preview for each URL that has one (links in chat messages; W4).
  static const linkPreviews = connect.Spec(
    '/$name/LinkPreviews',
    connect.StreamType.unary,
    skilientcontentv1content.LinkPreviewsRequest.new,
    skilientcontentv1content.LinkPreviewsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// QueueLinkPreviews asks for previews of links not fetched in the last 7 days (links in chat messages; W4).
  static const queueLinkPreviews = connect.Spec(
    '/$name/QueueLinkPreviews',
    connect.StreamType.unary,
    skilientcontentv1content.QueueLinkPreviewsRequest.new,
    skilientcontentv1content.QueueLinkPreviewsResponse.new,
  );

  /// CanListenFeed says whether a user may listen to a feed's live topic: their university's, or the Global
  /// Feed (the all-zero id) for anyone signed in (realtime asks; the new-posts pill; W4).
  static const canListenFeed = connect.Spec(
    '/$name/CanListenFeed',
    connect.StreamType.unary,
    skilientcontentv1content.CanListenFeedRequest.new,
    skilientcontentv1content.CanListenFeedResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// CommentExcerpts: the first 120 characters of comments, for notify's comment, reply and mention notices (W9).
  /// At most 200.
  static const commentExcerpts = connect.Spec(
    '/$name/CommentExcerpts',
    connect.StreamType.unary,
    skilientcontentv1content.CommentExcerptsRequest.new,
    skilientcontentv1content.CommentExcerptsResponse.new,
    idempotency: connect.Idempotency.noSideEffects,
  );

  /// ReportTargets: whether the viewer may report each target, its owner and its snapshot (trust's SubmitReport).
  static const reportTargets = connect.Spec(
    '/$name/ReportTargets',
    connect.StreamType.unary,
    skilientcontentv1content.ReportTargetsRequest.new,
    skilientcontentv1content.ReportTargetsResponse.new,
  );

  static const postUniversityAnnouncement = connect.Spec(
    '/$name/PostUniversityAnnouncement',
    connect.StreamType.unary,
    skilientcontentv1content.PostUniversityAnnouncementRequest.new,
    skilientcontentv1content.PostUniversityAnnouncementResponse.new,
  );

  static const endUniversityAnnouncement = connect.Spec(
    '/$name/EndUniversityAnnouncement',
    connect.StreamType.unary,
    skilientcontentv1content.EndUniversityAnnouncementRequest.new,
    skilientcontentv1content.EndUniversityAnnouncementResponse.new,
  );

  static const universityAnnouncements = connect.Spec(
    '/$name/UniversityAnnouncements',
    connect.StreamType.unary,
    skilientcontentv1content.UniversityAnnouncementsRequest.new,
    skilientcontentv1content.UniversityAnnouncementsResponse.new,
  );

  static const universityHideTarget = connect.Spec(
    '/$name/UniversityHideTarget',
    connect.StreamType.unary,
    skilientcontentv1content.UniversityHideTargetRequest.new,
    skilientcontentv1content.UniversityHideTargetResponse.new,
  );
}
