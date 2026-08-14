import 'package:flutter/material.dart';

enum NotificationUrgency { important, today, thisWeek }

class NotificationAction {
  final String label;
  final String actionId; // e.g., 'track_order', 'add_to_cart'
  final Map<String, dynamic> payload;

  NotificationAction({
    required this.label,
    required this.actionId,
    this.payload = const {},
  });
}

class SmartNotification {
  final String id;
  final String title;
  final String message;
  final NotificationUrgency urgency;
  final DateTime timestamp;
  final List<NotificationAction> actions;
  final bool isRead;

  SmartNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.urgency,
    required this.timestamp,
    this.actions = const [],
    this.isRead = false,
  });
}

class SmartNotificationService {
  // In a real app, this would merge local push history with backend notification store

  Future<List<SmartNotification>> getNotifications() async {
    return [
      SmartNotification(
        id: '1',
        title: 'Payment failed',
        message: 'Your payment for Order #12345 could not be processed.',
        urgency: NotificationUrgency.important,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        actions: [
          NotificationAction(
            label: 'Retry Payment',
            actionId: 'retry_payment',
            payload: {'orderId': '12345'},
          ),
          NotificationAction(label: 'Contact Support', actionId: 'support'),
        ],
      ),
      SmartNotification(
        id: '2',
        title: 'Order out for delivery',
        message:
            'Your order #SV9821 is arriving today. Driver is 5 minutes away.',
        urgency: NotificationUrgency.today,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        actions: [
          NotificationAction(
            label: 'Track',
            actionId: 'track_order',
            payload: {'orderId': 'SV9821'},
          ),
        ],
      ),
      SmartNotification(
        id: '3',
        title: 'Price dropped 12%',
        message: 'Example Smartphone dropped from ₹24,999 to ₹21,999.',
        urgency: NotificationUrgency.today,
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        actions: [
          NotificationAction(
            label: 'View Product',
            actionId: 'view_product',
            payload: {'productId': 'prod_001'},
          ),
          NotificationAction(
            label: 'Add to Cart',
            actionId: 'add_to_cart',
            payload: {'productId': 'prod_001'},
          ),
        ],
      ),
      SmartNotification(
        id: '4',
        title: 'Back in stock',
        message: 'The ergonomic office chair you were looking at is back.',
        urgency: NotificationUrgency.thisWeek,
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        actions: [
          NotificationAction(
            label: 'Shop Now',
            actionId: 'view_product',
            payload: {'productId': 'prod_chair_1'},
          ),
        ],
      ),
    ];
  }

  void handleAction(NotificationAction action) {
    // Navigate or trigger logic based on actionId
    debugPrint(
      'Action triggered: ${action.actionId} with payload ${action.payload}',
    );
  }
}
