import 'package:equatable/equatable.dart';

enum InAppMessageFrequency { once, daily, everyLaunch }

class InAppMessageEntity extends Equatable {
  final String id;
  final String title;
  final String? body;
  final String? imageUrl;
  final String? buttonLabel;
  final String actionType;
  final String? actionValue;
  final InAppMessageFrequency frequency;
  final DateTime? endsAt;

  const InAppMessageEntity({
    required this.id,
    required this.title,
    this.body,
    this.imageUrl,
    this.buttonLabel,
    required this.actionType,
    this.actionValue,
    required this.frequency,
    this.endsAt,
  });

  bool get hasButton => buttonLabel != null && buttonLabel!.trim().isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    imageUrl,
    buttonLabel,
    actionType,
    actionValue,
    frequency,
    endsAt,
  ];
}
