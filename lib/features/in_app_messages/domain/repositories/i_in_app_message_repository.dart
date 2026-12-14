import '../entities/in_app_message_entity.dart';

abstract class IInAppMessageRepository {
  Future<List<InAppMessageEntity>> getMessages();
}
