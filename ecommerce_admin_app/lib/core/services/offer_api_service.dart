import 'dart:io';
import 'dart:convert';
import '../../models/offer_model.dart';
import '../config/env_config.dart';
import 'api_service.dart';
import 'multipart_api_service.dart';

class OfferApiService {
  static OfferApiService? _instance;
  late ApiService _apiService;
  late MultipartApiService _multipartApiService;

  factory OfferApiService() {
    return _instance ??= OfferApiService._internal();
  }

  OfferApiService._internal() {
    _apiService = ApiService();
    _multipartApiService = MultipartApiService();
  }

  /// Get all offers
  Future<List<OfferModel>> getOffers() async {
    try {
      final response = await _apiService.get<Map<String, dynamic>>(
        '${EnvConfig.apiBaseUrl}/offer/list',
        (json) => json,
      );

      return response
          .map((item) => OfferModel.fromJson(item))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Create a new offer
  Future<OfferModel> addOffer({
    required String heading,
    required String description,
    required List<String> productIds,
    required bool isActive,
    String? discount,
    String? code,
    DateTime? validTill,
    File? imageFile,
  }) async {
    try {
      final url = '${EnvConfig.apiBaseUrl}/offer/create';
      final response = await _multipartApiService.uploadImage(
        url,
        imageFile,
        'image',
        {
          'offerHeading': heading,
          'description': description,
          'offerProducts': jsonEncode(productIds),
          'isActive': isActive.toString(),
          if (discount != null) 'discount': discount,
          if (code != null) 'code': code,
          if (validTill != null) 'validTill': validTill.toIso8601String(),
        },
      );

      final data = response.containsKey('data') ? response['data'] : response;
      return OfferModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  /// Update an existing offer
  Future<OfferModel> updateOffer({
    required String id,
    required String heading,
    required String description,
    required List<String> productIds,
    required bool isActive,
    String? discount,
    String? code,
    DateTime? validTill,
    File? imageFile,
  }) async {
    try {
      final url = '${EnvConfig.apiBaseUrl}/offer/update/$id';
      final response = await _multipartApiService.uploadImage(
        url,
        imageFile,
        'image',
        {
          'offerHeading': heading,
          'description': description,
          'offerProducts': jsonEncode(productIds),
          'isActive': isActive.toString(),
          'discount': discount ?? '',
          'code': code ?? '',
          'validTill': validTill != null ? validTill.toIso8601String() : '',
        },
        method: 'PUT',
      );

      final data = response.containsKey('data') ? response['data'] : response;
      return OfferModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  /// Delete offer
  Future<bool> deleteOffer(String id) async {
    try {
      await _apiService.delete<Map<String, dynamic>>(
        '${EnvConfig.apiBaseUrl}/offer/delete/$id',
        (json) => json,
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }
}
