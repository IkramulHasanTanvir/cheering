import '../../domain/entities/in_app_message_entity.dart';

class InAppMessageModel extends InAppMessageEntity {
  const InAppMessageModel({
    required super.id,
    required super.title,
    super.body,
    super.imageUrl,
    super.buttonLabel,
    required super.actionType,
    super.actionValue,
    required super.frequency,
    super.endsAt,
  });

  factory InAppMessageModel.fromJson(Map<String, dynamic> json) {
    return InAppMessageModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String?,
      imageUrl: json['image_url'] as String?,
      buttonLabel: json['button_label'] as String?,
      actionType: json['action_type'] as String? ?? 'NONE',
      actionValue: json['action_value'] as String?,
      frequency: switch (json['frequency']) {
        'ONCE' => InAppMessageFrequency.once,
        'DAILY' => InAppMessageFrequency.daily,
        _ => InAppMessageFrequency.everyLaunch,
      },
      endsAt: DateTime.tryParse(json['ends_at'] as String? ?? ''),
    );
  }
}
