import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../core/services/order_api_service.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _errorMessage = '';

  OrderApiService? _apiService;

  OrderApiService get apiService {
    _apiService ??= OrderApiService();
    return _apiService!;
  }

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get errorMessage => _errorMessage;

  List<OrderModel> get orders {
    if (_searchQuery.isEmpty) return _orders;
    return _orders.where((order) {
      return order.orderNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          order.customerName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          order.id.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  // Filtered by status getters
  List<OrderModel> get pendingOrders =>
      _orders.where((o) => o.status == 'Pending').toList();
  List<OrderModel> get packedOrders =>
      _orders.where((o) => o.status == 'Packed').toList();
  List<OrderModel> get shippedOrders =>
      _orders.where((o) => o.status == 'Shipped').toList();
  List<OrderModel> get deliveredOrders =>
      _orders.where((o) => o.status == 'Delivered').toList();
  List<OrderModel> get cancelledOrders =>
      _orders.where((o) => o.status == 'Cancelled').toList();

  // Metrics
  double get totalRevenue {
    return _orders
        .where((o) => o.status != 'Cancelled')
        .fold(0.0, (sum, o) => sum + o.total);
  }

  int get totalOrdersCount => _orders.length;

  /// Fetch all orders from the backend API
  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _orders = await apiService.getAllOrders();
      _isLoading = false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      print('Error loading orders: $e');
    }
    notifyListeners();
  }

  /// Force refresh orders from backend (ignores cache)
  Future<void> refreshOrders() async {
    _orders = [];
    await loadOrders();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Update order status via API, then update local state
  Future<void> updateOrderStatus(String id, String status) async {
    try {
      final updatedOrder = await apiService.updateOrderStatus(id, status);
      final index = _orders.indexWhere((o) => o.id == id);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(
          status: updatedOrder.status,
          deliveredAt: updatedOrder.deliveredAt,
          cancelledAt: updatedOrder.cancelledAt,
        );
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      print('Error updating order status: $e');
      // Fallback: update locally even if API fails
      final index = _orders.indexWhere((o) => o.id == id);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(status: status);
        notifyListeners();
      }
    }
  }

  /// Update payment status via API, then update local state
  Future<void> updatePaymentStatus(String id, String paymentStatus) async {
    try {
      final updatedOrder =
          await apiService.updatePaymentStatus(id, paymentStatus);
      final index = _orders.indexWhere((o) => o.id == id);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(
          paymentStatus: updatedOrder.paymentStatus,
        );
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      print('Error updating payment status: $e');
      // Fallback: update locally even if API fails
      final index = _orders.indexWhere((o) => o.id == id);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(paymentStatus: paymentStatus);
        notifyListeners();
      }
    }
  }
}
