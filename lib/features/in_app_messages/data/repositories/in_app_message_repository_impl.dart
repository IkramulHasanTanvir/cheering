import '../../../../core/network/api_result.dart';
import '../../domain/entities/in_app_message_entity.dart';
import '../../domain/repositories/i_in_app_message_repository.dart';
import '../datasources/in_app_message_remote_source.dart';

class InAppMessageRepositoryImpl implements IInAppMessageRepository {
  final InAppMessageRemoteSource _remoteSource;

  InAppMessageRepositoryImpl(this._remoteSource);

  @override
  Future<List<InAppMessageEntity>> getMessages() async {
    final result = await _remoteSource.getMessages();
    return result.fold(onSuccess: (data) => data, onFailure: (e) => throw e);
  }
}
