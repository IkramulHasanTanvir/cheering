import 'package:equatable/equatable.dart';

class OnboardingState extends Equatable {
  const OnboardingState({this.currentIndex = 0});
  final int currentIndex;

  OnboardingState copyWith({int? currentIndex}) {
    return OnboardingState(currentIndex: currentIndex ?? this.currentIndex);
  }

  @override
  List<Object?> get props => [currentIndex];
}
