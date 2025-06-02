// lib/providers/notification_provider.dart
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // Make sure this is imported
import 'package:goviya_app/notification_service.dart';

import '../models/notification.dart'; // Adjust path

class NotificationProvider with ChangeNotifier {
  static final NotificationProvider _instance = NotificationProvider._internal();

  factory NotificationProvider() {
    return _instance;
  }

  NotificationProvider._internal() {
    NotificationService.setOnMessageCallback((messageData) {
      _addNotificationFromMap(messageData);
    });
  }

  final List<AppNotification> _notifications = [];

  List<AppNotification> get notifications => _notifications.reversed.toList();

  void addNotification(AppNotification notification) {
    _notifications.add(notification);
    notifyListeners();
  }

  void _addNotificationFromMap(Map<String, dynamic> messageData) {
    final notificationMap = messageData['notification'] as Map<String, dynamic>;
    final dataMap = messageData['data'] as Map<String, dynamic>;

    final appNotification = AppNotification(
      title: notificationMap['title'] ?? 'New Notification',
      body: notificationMap['body'] ?? 'You have a new message.',
      data: dataMap,
      timestamp: DateTime.now(),
    );
    addNotification(appNotification);
  }

  void clearAllNotifications() {
    _notifications.clear();
    notifyListeners();
  }
}