import 'package:flutter/material.dart';
import 'dart:io';
import '../models/deal_model.dart';
import '../core/services/deal_api_service.dart';

class DealProvider extends ChangeNotifier {
  List<DealModel> _deals = [];
  bool _isLoading = false;
  String _errorMessage = '';

  DealApiService? _apiService;

  DealApiService get apiService {
    _apiService ??= DealApiService();
    return _apiService!;
  }

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  List<DealModel> get deals => _deals;

  Future<void> loadDeals() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _deals = await apiService.getDeals();
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error loading deals: $e');
    }
    notifyListeners();
  }

  Future<void> addDeal({
    required String title,
    required String description,
    required List<String> productIds,
    String? discount,
    required bool isActive,
    File? imageFile,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final newDeal = await apiService.addDeal(
        title: title,
        description: description,
        productIds: productIds,
        discount: discount,
        isActive: isActive,
        imageFile: imageFile,
      );
      _deals.add(newDeal);
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error adding deal: $e');
      rethrow;
    }
    notifyListeners();
  }

  Future<void> editDeal({
    required String id,
    required String title,
    required String description,
    required List<String> productIds,
    String? discount,
    required bool isActive,
    File? imageFile,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final updatedDeal = await apiService.updateDeal(
        id: id,
        title: title,
        description: description,
        productIds: productIds,
        discount: discount,
        isActive: isActive,
        imageFile: imageFile,
      );

      final index = _deals.indexWhere((d) => d.id == id);
      if (index != -1) {
        _deals[index] = updatedDeal;
      }
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error editing deal: $e');
      rethrow;
    }
    notifyListeners();
  }

  Future<void> deleteDeal(String id) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await apiService.deleteDeal(id);
      _deals.removeWhere((d) => d.id == id);
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error deleting deal: $e');
      rethrow;
    }
    notifyListeners();
  }
}
