import '../../../../core/config/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/i_api_client.dart';
import '../models/in_app_message_model.dart';

class InAppMessageRemoteSource {
  final IApiClient _apiClient;

  InAppMessageRemoteSource(this._apiClient);

  Future<ApiResult<List<InAppMessageModel>>> getMessages() {
    return _apiClient.get<List<InAppMessageModel>>(
      ApiEndpoints.inAppMessages,
      fromJson: (json) => (json['data'] as List<dynamic>? ?? [])
          .map((e) => InAppMessageModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      requiresAuth: false,
    );
  }
}
