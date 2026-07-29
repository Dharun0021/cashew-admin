import 'dart:io';
import 'dart:convert';
import '../../models/deal_model.dart';
import '../config/env_config.dart';
import 'api_service.dart';
import 'multipart_api_service.dart';

class DealApiService {
  static DealApiService? _instance;
  late ApiService _apiService;
  late MultipartApiService _multipartApiService;

  factory DealApiService() {
    return _instance ??= DealApiService._internal();
  }

  DealApiService._internal() {
    _apiService = ApiService();
    _multipartApiService = MultipartApiService();
  }

  /// Get all deals
  Future<List<DealModel>> getDeals() async {
    try {
      final response = await _apiService.get<Map<String, dynamic>>(
        '${EnvConfig.apiBaseUrl}/deal/list',
        (json) => json,
      );

      return response
          .map((item) => DealModel.fromJson(item))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Create a new deal
  Future<DealModel> addDeal({
    required String title,
    required String description,
    required List<String> productIds,
    String? discount,
    required bool isActive,
    File? imageFile,
  }) async {
    try {
      final url = '${EnvConfig.apiBaseUrl}/deal/create';
      final response = await _multipartApiService.uploadImage(
        url,
        imageFile,
        'image',
        {
          'title': title,
          'description': description,
          'products': jsonEncode(productIds),
          if (discount != null) 'discount': discount,
          'isActive': isActive.toString(),
        },
      );

      final data = response.containsKey('data') ? response['data'] : response;
      return DealModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  /// Update an existing deal
  Future<DealModel> updateDeal({
    required String id,
    required String title,
    required String description,
    required List<String> productIds,
    String? discount,
    required bool isActive,
    File? imageFile,
  }) async {
    try {
      final url = '${EnvConfig.apiBaseUrl}/deal/update/$id';
      final response = await _multipartApiService.uploadImage(
        url,
        imageFile,
        'image',
        {
          'title': title,
          'description': description,
          'products': jsonEncode(productIds),
          'discount': discount ?? '',
          'isActive': isActive.toString(),
        },
        method: 'PUT',
      );

      final data = response.containsKey('data') ? response['data'] : response;
      return DealModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  /// Delete deal
  Future<bool> deleteDeal(String id) async {
    try {
      await _apiService.delete<Map<String, dynamic>>(
        '${EnvConfig.apiBaseUrl}/deal/delete/$id',
        (json) => json,
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }
}
