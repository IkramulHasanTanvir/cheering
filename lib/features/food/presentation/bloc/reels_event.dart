import 'package:cheering/features/food/domain/entities/reels_query.dart';

sealed class ReelsEvent {
  const ReelsEvent();
}

/// Load the first page, or refresh it. Defaults to the current query.
final class ReelsRequested extends ReelsEvent {
  const ReelsRequested({this.query});

  final ReelsQuery? query;
}

/// The user scrolled near the end; append the next page.
final class MoreReelsRequested extends ReelsEvent {
  const MoreReelsRequested();
}
