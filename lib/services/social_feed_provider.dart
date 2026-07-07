import '../models/social_feed_item.dart';

/// Abstract interface for social feed data.
///
/// Swap [MockSocialFeedProvider] for a real API implementation
/// without touching any UI code.
abstract class SocialFeedProvider {
  /// Fetch the latest social feed items, optionally paginated.
  Future<List<SocialFeedItem>> getFeed({int page = 0, int limit = 20});

  /// Toggle a fire reaction on a feed item.
  Future<void> toggleFireReaction(String itemId);

  /// Toggle a clap reaction on a feed item.
  Future<void> toggleClapReaction(String itemId);

  /// Refresh the feed (pull-to-refresh).
  Future<List<SocialFeedItem>> refreshFeed();
}
