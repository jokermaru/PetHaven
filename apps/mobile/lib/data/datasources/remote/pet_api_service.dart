import '../../../core/network/api_client.dart';
import '../../models/pet_model.dart';

class PetApiService {
  const PetApiService(this._client);

  final ApiClient _client;

  Future<List<PetModel>> getPets({int perPage = 15}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/pets',
      queryParameters: {'per_page': perPage},
    );

    final data = response.data!['data'] as List<dynamic>;

    return data
        .map((item) => PetModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<PetModel> getPet(int id) async {
    final response = await _client.get<Map<String, dynamic>>('/pets/$id');
    return PetModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<PetModel> createPet(Map<String, dynamic> data) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/pets',
      data: data,
    );
    return PetModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<PetModel> updatePet(int id, Map<String, dynamic> data) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/pets/$id',
      data: data,
    );
    return PetModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<void> deletePet(int id) => _client.delete<void>('/pets/$id');
}
