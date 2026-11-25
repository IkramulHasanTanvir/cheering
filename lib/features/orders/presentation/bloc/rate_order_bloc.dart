import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/orders/domain/repositories/orders_repository.dart';
import 'package:cheering/features/orders/domain/entities/order_requests.dart';
import 'package:cheering/features/orders/presentation/bloc/rate_order_event.dart';
import 'package:cheering/features/orders/presentation/bloc/rate_order_state.dart';

final class RateOrderBloc extends Bloc<RateOrderEvent, RateOrderState> {
  RateOrderBloc(this._orders) : super(const RateOrderState()) {
    on<RestaurantRatingChanged>(
      (event, emit) => emit(state.copyWith(restaurantRating: event.rating)),
    );
    on<RiderRatingChanged>(
      (event, emit) => emit(state.copyWith(riderRating: event.rating)),
    );
    on<ReviewTagToggled>(
      (event, emit) => emit(
        state.copyWith(
          selectedTags: state.selectedTags.contains(event.tag)
              ? ({...state.selectedTags}..remove(event.tag))
              : {...state.selectedTags, event.tag},
        ),
      ),
    );
    on<ReviewCommentChanged>(
      (event, emit) => emit(state.copyWith(comment: event.comment)),
    );
    on<ReviewSubmitted>(_onSubmitted, transformer: droppable());
  }

  final OrdersRepository _orders;

  Future<void> _onSubmitted(
    ReviewSubmitted event,
    Emitter<RateOrderState> emit,
  ) async {
    final problem = state.restaurantRating == 0
        ? ReviewProblem.restaurantRatingMissing
        : event.hasRider && state.riderRating == 0
        ? ReviewProblem.riderRatingMissing
        : null;
    if (problem != null) {
      emit(state.copyWith(status: RateOrderStatus.failure, problem: problem));
      return;
    }

    emit(state.copyWith(status: RateOrderStatus.loading));
    try {
      final comment = state.comment.trim();
      await _orders.review(
        OrderReview(
          orderId: event.orderId,
          restaurantRating: state.restaurantRating,
          riderRating: event.hasRider ? state.riderRating : null,
          comment: comment.isEmpty ? null : comment,
        ),
      );
      emit(state.copyWith(status: RateOrderStatus.success));
    } catch (error) {
      emit(
        state.copyWith(
          status: RateOrderStatus.failure,
          failure: AppException.from(error),
        ),
      );
    }
  }
}
