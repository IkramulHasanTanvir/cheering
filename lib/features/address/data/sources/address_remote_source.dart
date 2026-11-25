import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/address/data/codecs/address_codecs.dart';
import 'package:cheering/features/address/domain/entities/address.dart';

final class AddressRemoteSource {
  const AddressRemoteSource(this._client);

  final IApiClient _client;

  Future<ApiResult<List<Address>>> getAddresses() =>
      _client.get(ApiEndpoints.addresses, fromJson: AddressCodecs.listFrom);

  Future<ApiResult<Address>> create(AddressDraft draft) => _client.post(
    ApiEndpoints.addresses,
    body: AddressCodecs.draftJson(draft),
    fromJson: AddressCodecs.from,
  );

  Future<ApiResult<Address>> update(String id, AddressDraft draft) =>
      _client.put(
        '${ApiEndpoints.addresses}/$id',
        body: AddressCodecs.draftJson(draft),
        fromJson: AddressCodecs.from,
      );

  Future<ApiResult<void>> delete(String id) =>
      _client.delete('${ApiEndpoints.addresses}/$id', fromJson: (_) {});

  Future<ApiResult<Address>> setDefault(String id) => _client.patch(
    '${ApiEndpoints.addresses}/$id/default',
    fromJson: AddressCodecs.from,
  );
}
