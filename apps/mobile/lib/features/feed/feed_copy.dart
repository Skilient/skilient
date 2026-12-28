import 'package:skilient/features/feed/feed_state.dart';

typedef FeedEmptyCopy = ({String title, String description, String action, String path});

/// What an empty feed says, for each filter (apps/web/lib/posts/feed-empty.ts). An empty `path` goes back to all posts.
FeedEmptyCopy feedEmpty(FeedKey key) => switch (key.filter) {
  FeedFilter.ventures => (
    title: 'No venture posts yet',
    description: 'Start a team project or browse active ventures looking for teammates.',
    action: 'Browse ventures',
    path: '/ventures',
  ),
  FeedFilter.events => (
    title: 'No events posted yet',
    description: 'Upcoming society workshops, talks and campus events will appear here.',
    action: 'Browse events',
    path: '/events',
  ),
  FeedFilter.societies => (
    title: 'No society posts yet',
    description: 'Follow campus societies to see their updates and induction rounds.',
    action: 'Browse societies',
    path: '/societies',
  ),
  FeedFilter.announcements => (
    title: 'No announcements yet',
    description: 'Official updates from your university and Skilient will show up here.',
    action: 'Back to all posts',
    path: '',
  ),
  FeedFilter.shipped => (
    title: 'No shipped projects yet',
    description: 'When students complete a venture and ship work, it shows up here.',
    action: 'Explore ventures',
    path: '/ventures',
  ),
  FeedFilter.all => (
    title: key.scope == FeedScope.university ? 'Your university feed is quiet' : 'Nothing in the Global Feed yet',
    description: 'Be the first to post, or find a venture to join and classmates to follow.',
    action: 'Browse ventures',
    path: '/ventures',
  ),
};

String feedAudienceNote(FeedScope scope) =>
    scope == FeedScope.university ? 'Posts from students, ventures and societies at your university.' : 'Public posts from students across every university on Skilient.';
