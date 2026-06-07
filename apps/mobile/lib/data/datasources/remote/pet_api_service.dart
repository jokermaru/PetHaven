import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../models/pet_model.dart';
import '../../models/pet_type_model.dart';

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

  Future<List<PetTypeModel>> getPetTypes() async {
    final response = await _client.get<Map<String, dynamic>>('/pet-types');
    final data = response.data!['data'] as List<dynamic>;

    return data
        .map((item) => PetTypeModel.fromJson(item as Map<String, dynamic>))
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

  Future<PetModel> uploadPetPhoto({
    required int id,
    required File file,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'photo': await MultipartFile.fromFile(
        file.path,
        filename: 'pet-photo.webp',
        contentType: DioMediaType('image', 'webp'),
      ),
    });

    final response = await _client.postMultipart<Map<String, dynamic>>(
      '/pets/$id/photo',
      data: formData,
      onSendProgress: onSendProgress,
    );

    return PetModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  Future<PetModel> deletePetPhoto(int id) async {
    final response = await _client.delete<Map<String, dynamic>>(
      '/pets/$id/photo',
    );

    return PetModel.fromJson(response.data!['data'] as Map<String, dynamic>);
  }
}
