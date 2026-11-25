import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:cheering/core/errors/app_exception.dart';

enum RateOrderStatus { initial, loading, success, failure }

/// Why a review cannot be sent yet.
enum ReviewProblem { restaurantRatingMissing, riderRatingMissing }

@immutable
final class RateOrderState extends Equatable {
  const RateOrderState({
    this.restaurantRating = 0,
    this.riderRating = 0,
    this.selectedTags = const {},
    this.comment = '',
    this.status = RateOrderStatus.initial,
    this.failure,
    this.problem,
  });

  final int restaurantRating;
  final int riderRating;
  final Set<String> selectedTags;
  final String comment;
  final RateOrderStatus status;
  final AppException? failure;
  final ReviewProblem? problem;

  RateOrderState copyWith({
    int? restaurantRating,
    int? riderRating,
    Set<String>? selectedTags,
    String? comment,
    RateOrderStatus? status,
    AppException? failure,
    ReviewProblem? problem,
  }) => RateOrderState(
    restaurantRating: restaurantRating ?? this.restaurantRating,
    riderRating: riderRating ?? this.riderRating,
    selectedTags: selectedTags ?? this.selectedTags,
    comment: comment ?? this.comment,
    status: status ?? this.status,
    failure: failure ?? this.failure,
    problem: problem,
  );

  @override
  List<Object?> get props => [
    restaurantRating,
    riderRating,
    selectedTags,
    comment,
    status,
    failure,
    problem,
  ];
}
