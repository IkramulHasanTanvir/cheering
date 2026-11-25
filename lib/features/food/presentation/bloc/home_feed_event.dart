sealed class HomeFeedEvent {
  const HomeFeedEvent();
}

/// Load (or refresh) the home feed for the current delivery location.
final class HomeFeedRequested extends HomeFeedEvent {
  const HomeFeedRequested();
}
