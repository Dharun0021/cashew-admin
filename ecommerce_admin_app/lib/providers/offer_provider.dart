import 'package:flutter/material.dart';
import 'dart:io';
import '../models/offer_model.dart';
import '../core/services/offer_api_service.dart';

class OfferProvider extends ChangeNotifier {
  List<OfferModel> _offers = [];
  bool _isLoading = false;
  String _errorMessage = '';

  OfferApiService? _apiService;

  OfferApiService get apiService {
    _apiService ??= OfferApiService();
    return _apiService!;
  }

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  List<OfferModel> get offers => _offers;

  Future<void> loadOffers() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _offers = await apiService.getOffers();
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error loading offers: $e');
    }
    notifyListeners();
  }

  Future<void> addOffer({
    required String heading,
    required String description,
    required List<String> productIds,
    required bool isActive,
    String? discount,
    String? code,
    DateTime? validTill,
    File? imageFile,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final newOffer = await apiService.addOffer(
        heading: heading,
        description: description,
        productIds: productIds,
        isActive: isActive,
        discount: discount,
        code: code,
        validTill: validTill,
        imageFile: imageFile,
      );
      _offers.add(newOffer);
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error adding offer: $e');
      rethrow;
    }
    notifyListeners();
  }

  Future<void> editOffer({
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
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final updatedOffer = await apiService.updateOffer(
        id: id,
        heading: heading,
        description: description,
        productIds: productIds,
        isActive: isActive,
        discount: discount,
        code: code,
        validTill: validTill,
        imageFile: imageFile,
      );

      final index = _offers.indexWhere((o) => o.id == id);
      if (index != -1) {
        _offers[index] = updatedOffer;
      }
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error editing offer: $e');
      rethrow;
    }
    notifyListeners();
  }

  Future<void> deleteOffer(String id) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await apiService.deleteOffer(id);
      _offers.removeWhere((o) => o.id == id);
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error deleting offer: $e');
      rethrow;
    }
    notifyListeners();
  }
}
