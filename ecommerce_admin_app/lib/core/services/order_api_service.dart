import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/order_model.dart';
import '../config/env_config.dart';
import 'session_guard.dart';
import 'token_store.dart';

/// Order API Service for managing order backend API requests
class OrderApiService {
  static OrderApiService? _instance;

  factory OrderApiService() {
    return _instance ??= OrderApiService._internal();
  }

  OrderApiService._internal();

  void _log(String message) {
    if (EnvConfig.enableLogging) {
      print('[OrderAPI] $message');
    }
  }

  /// Get all orders (Admin)
  /// GET: /api/order/admin/all
  Future<List<OrderModel>> getAllOrders({
    int page = 1,
    int limit = 50,
    String? status,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
        'sortBy': 'createdAt',
        'sortOrder': '-1',
      };
      if (status != null && status.isNotEmpty && status != 'all') {
        queryParams['status'] = status;
      }

      final uri = Uri.parse(EnvConfig.allOrdersEndpoint)
          .replace(queryParameters: queryParams);

      _log('GET Request to: $uri');

      final response = await http
          .get(
            uri,
            headers: TokenStore.authHeaders(),
          )
          .timeout(
            Duration(seconds: EnvConfig.apiTimeout),
            onTimeout: () => throw Exception('Request timeout'),
          );

      _log('Response Status: ${response.statusCode}');
      _log('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        if (jsonData['success'] == true && jsonData['orders'] is List) {
          final ordersList = jsonData['orders'] as List;
          return ordersList
              .map((o) => OrderModel.fromJson(o as Map<String, dynamic>))
              .toList();
        } else {
          throw Exception(jsonData['message'] ?? 'Failed to load orders');
        }
      } else {
        SessionGuard.handleUnauthorized(response.statusCode);
        throw Exception(
            'API Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      _log('Get All Orders Error: $e');
      rethrow;
    }
  }

  /// Update order status (Admin)
  /// PATCH: /api/order/admin/:orderId/status
  Future<OrderModel> updateOrderStatus(String orderId, String status) async {
    try {
      final url = '${EnvConfig.updateOrderStatusEndpoint}/$orderId/status';
      _log('PATCH Request to: $url');

      final response = await http
          .patch(
            Uri.parse(url),
            headers: TokenStore.authHeaders(),
            body: jsonEncode({'status': status}),
          )
          .timeout(
            Duration(seconds: EnvConfig.apiTimeout),
            onTimeout: () => throw Exception('Request timeout'),
          );

      _log('Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['success'] == true && jsonData['order'] != null) {
          return OrderModel.fromJson(jsonData['order'] as Map<String, dynamic>);
        }
        throw Exception(jsonData['message'] ?? 'Failed to update order status');
      } else {
        SessionGuard.handleUnauthorized(response.statusCode);
        throw Exception(
            'API Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      _log('Update Order Status Error: $e');
      rethrow;
    }
  }

  /// Update payment status (Admin)
  /// PATCH: /api/order/admin/:orderId/payment-status
  Future<OrderModel> updatePaymentStatus(
      String orderId, String paymentStatus) async {
    try {
      final url = '${EnvConfig.updateOrderStatusEndpoint}/$orderId/payment-status';
      _log('PATCH Request to: $url');

      final response = await http
          .patch(
            Uri.parse(url),
            headers: TokenStore.authHeaders(),
            body: jsonEncode({'paymentStatus': paymentStatus}),
          )
          .timeout(
            Duration(seconds: EnvConfig.apiTimeout),
            onTimeout: () => throw Exception('Request timeout'),
          );

      _log('Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['success'] == true && jsonData['order'] != null) {
          return OrderModel.fromJson(jsonData['order'] as Map<String, dynamic>);
        }
        throw Exception(
            jsonData['message'] ?? 'Failed to update payment status');
      } else {
        SessionGuard.handleUnauthorized(response.statusCode);
        throw Exception(
            'API Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } catch (e) {
      _log('Update Payment Status Error: $e');
      rethrow;
    }
  }
}
