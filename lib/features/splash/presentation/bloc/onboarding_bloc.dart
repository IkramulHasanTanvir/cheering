import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cheering/features/splash/presentation/bloc/onboarding_event.dart';
import 'package:cheering/features/splash/presentation/bloc/onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(const OnboardingState()) {
    on<OnboardingPageChanged>(_onPageChanged);
  }

  void _onPageChanged(
    OnboardingPageChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(currentIndex: event.pageIndex));
  }
}
