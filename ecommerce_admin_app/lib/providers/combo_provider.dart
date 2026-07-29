import 'package:flutter/material.dart';
import 'dart:io';
import '../models/combo_model.dart';
import '../core/services/combo_api_service.dart';

class ComboProvider extends ChangeNotifier {
  List<ComboModel> _combos = [];
  bool _isLoading = false;
  String _errorMessage = '';

  ComboApiService? _apiService;

  ComboApiService get apiService {
    _apiService ??= ComboApiService();
    return _apiService!;
  }

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  List<ComboModel> get combos => _combos;

  Future<void> loadCombos() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _combos = await apiService.getComboPacks();
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error loading combos: $e');
    }
    notifyListeners();
  }

  Future<void> addComboPack({
    required String title,
    required String description,
    required List<String> productIds,
    required double price,
    double? originalPrice,
    required bool isActive,
    File? imageFile,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final newCombo = await apiService.addComboPack(
        title: title,
        description: description,
        productIds: productIds,
        price: price,
        originalPrice: originalPrice,
        isActive: isActive,
        imageFile: imageFile,
      );
      _combos.add(newCombo);
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error adding combo pack: $e');
      rethrow;
    }
    notifyListeners();
  }

  Future<void> editComboPack({
    required String id,
    required String title,
    required String description,
    required List<String> productIds,
    required double price,
    double? originalPrice,
    required bool isActive,
    File? imageFile,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final updatedCombo = await apiService.updateComboPack(
        id: id,
        title: title,
        description: description,
        productIds: productIds,
        price: price,
        originalPrice: originalPrice,
        isActive: isActive,
        imageFile: imageFile,
      );

      final index = _combos.indexWhere((c) => c.id == id);
      if (index != -1) {
        _combos[index] = updatedCombo;
      }
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error editing combo pack: $e');
      rethrow;
    }
    notifyListeners();
  }

  Future<void> deleteComboPack(String id) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await apiService.deleteComboPack(id);
      _combos.removeWhere((c) => c.id == id);
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error deleting combo pack: $e');
      rethrow;
    }
    notifyListeners();
  }
}
