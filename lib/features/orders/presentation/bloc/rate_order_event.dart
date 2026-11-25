sealed class RateOrderEvent {
  const RateOrderEvent();
}

final class RestaurantRatingChanged extends RateOrderEvent {
  const RestaurantRatingChanged(this.rating);

  final int rating;
}

final class RiderRatingChanged extends RateOrderEvent {
  const RiderRatingChanged(this.rating);

  final int rating;
}

final class ReviewTagToggled extends RateOrderEvent {
  const ReviewTagToggled(this.tag);

  final String tag;
}

final class ReviewCommentChanged extends RateOrderEvent {
  const ReviewCommentChanged(this.comment);

  final String comment;
}

/// The customer sent the review. Repeated taps are ignored.
final class ReviewSubmitted extends RateOrderEvent {
  const ReviewSubmitted({required this.orderId, required this.hasRider});

  final String orderId;
  final bool hasRider;
}
