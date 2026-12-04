import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../models/order_model.dart';
import '../core/config/env_config.dart';
import '../core/services/api_service.dart';

class CustomerProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<CustomerModel> _customers = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _errorMessage = '';

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get errorMessage => _errorMessage;

  List<CustomerModel> get customers {
    if (_searchQuery.isEmpty) return _customers;
    final q = _searchQuery.toLowerCase();
    return _customers
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.email.toLowerCase().contains(q) ||
            c.phone.toLowerCase().contains(q))
        .toList();
  }

  Future<void> loadCustomers({bool forceRefresh = false}) async {
    if (!forceRefresh && (_customers.isNotEmpty || _isLoading)) return;

    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _customers = await _apiService.get<CustomerModel>(
        EnvConfig.listCustomersEndpoint,
        CustomerModel.fromJson,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<OrderModel> getCustomerOrderHistory(String email, List<OrderModel> allOrders) {
    return allOrders.where((order) => order.customerEmail.toLowerCase() == email.toLowerCase()).toList();
  }
}
