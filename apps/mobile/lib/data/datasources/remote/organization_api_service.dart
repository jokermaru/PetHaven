import '../../../core/network/api_client.dart';
import '../../models/organization_model.dart';

class OrganizationApiService {
  const OrganizationApiService(this._client);

  final ApiClient _client;

  Future<OrganizationModel?> getCurrent() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/organizations/current',
    );
    final data = response.data?['data'];
    if (data is! Map<String, dynamic>) {
      return null;
    }

    return OrganizationModel.fromJson(data);
  }

  Future<OrganizationModel> createOrganization({required String name}) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/organizations',
      data: {'name': name},
    );

    return OrganizationModel.fromJson(
      response.data!['data'] as Map<String, dynamic>,
    );
  }
}
