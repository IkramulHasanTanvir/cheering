import '../entities/in_app_message_entity.dart';
import '../repositories/i_in_app_message_repository.dart';

class GetInAppMessagesUseCase {
  final IInAppMessageRepository _repository;

  GetInAppMessagesUseCase(this._repository);

  Future<List<InAppMessageEntity>> call() => _repository.getMessages();
}
