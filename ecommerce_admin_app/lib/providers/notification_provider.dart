import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../core/config/env_config.dart';
import '../core/services/api_service.dart';

class NotificationProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String _errorMessage = '';

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  List<NotificationModel> get notifications => _notifications;

  Future<void> loadNotifications({bool forceRefresh = false}) async {
    if (!forceRefresh && (_notifications.isNotEmpty || _isLoading)) return;

    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      _notifications = await _apiService.get<NotificationModel>(
        EnvConfig.listNotificationsEndpoint,
        NotificationModel.fromJson,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendNotification({
    required String title,
    required String body,
    required String type,
    required String targetGroup,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final created = await _apiService.post<NotificationModel>(
        '${EnvConfig.apiBaseUrl}/notification/send',
        {
          'title': title,
          'body': body,
          'type': type,
          'targetGroup': targetGroup,
        },
        NotificationModel.fromJson,
      );
      _notifications.insert(0, created);
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
