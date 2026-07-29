import 'dart:io';
import 'dart:convert';
import '../../models/combo_model.dart';
import '../config/env_config.dart';
import 'api_service.dart';
import 'multipart_api_service.dart';

class ComboApiService {
  static ComboApiService? _instance;
  late ApiService _apiService;
  late MultipartApiService _multipartApiService;

  factory ComboApiService() {
    return _instance ??= ComboApiService._internal();
  }

  ComboApiService._internal() {
    _apiService = ApiService();
    _multipartApiService = MultipartApiService();
  }

  /// Get all combo packs
  Future<List<ComboModel>> getComboPacks() async {
    try {
      final response = await _apiService.get<Map<String, dynamic>>(
        '${EnvConfig.apiBaseUrl}/combo/list',
        (json) => json,
      );

      return response
          .map((item) => ComboModel.fromJson(item))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Create a new combo pack
  Future<ComboModel> addComboPack({
    required String title,
    required String description,
    required List<String> productIds,
    required double price,
    double? originalPrice,
    required bool isActive,
    File? imageFile,
  }) async {
    try {
      final url = '${EnvConfig.apiBaseUrl}/combo/create';
      final response = await _multipartApiService.uploadImage(
        url,
        imageFile,
        'image',
        {
          'title': title,
          'description': description,
          'products': jsonEncode(productIds),
          'price': price.toString(),
          if (originalPrice != null) 'originalPrice': originalPrice.toString(),
          'isActive': isActive.toString(),
        },
      );

      final data = response.containsKey('data') ? response['data'] : response;
      return ComboModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  /// Update an existing combo pack
  Future<ComboModel> updateComboPack({
    required String id,
    required String title,
    required String description,
    required List<String> productIds,
    required double price,
    double? originalPrice,
    required bool isActive,
    File? imageFile,
  }) async {
    try {
      final url = '${EnvConfig.apiBaseUrl}/combo/update/$id';
      final response = await _multipartApiService.uploadImage(
        url,
        imageFile,
        'image',
        {
          'title': title,
          'description': description,
          'products': jsonEncode(productIds),
          'price': price.toString(),
          'originalPrice': originalPrice != null ? originalPrice.toString() : '',
          'isActive': isActive.toString(),
        },
        method: 'PUT',
      );

      final data = response.containsKey('data') ? response['data'] : response;
      return ComboModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  /// Delete combo pack
  Future<bool> deleteComboPack(String id) async {
    try {
      await _apiService.delete<Map<String, dynamic>>(
        '${EnvConfig.apiBaseUrl}/combo/delete/$id',
        (json) => json,
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }
}
