import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/Getnotification.dart';

class NotificationScreen extends StatelessWidget {
  final String farmerId;
  final FireNotificationService _notificationService;

  NotificationScreen({
    required this.farmerId,
    FireNotificationService? notificationService,
    super.key,
  }) : _notificationService = notificationService ?? FireNotificationService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _notificationService.getNotificationsForFarmer(farmerId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            String errorMessage = 'Error loading notifications';
            if (snapshot.error.toString().contains('FAILED_PRECONDITION')) {
              errorMessage =
              'Unable to load notifications due to a database issue. Please try again later.';
            }
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(errorMessage),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Force refresh by rebuilding the widget
                      (context as Element).markNeedsBuild();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No notifications found'));
          }

          final notifications = snapshot.data!.docs;
          print('Notifications loaded: ${notifications.length}, fromCache: ${snapshot.data!.metadata.isFromCache}');

          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              final data = notification.data() as Map<String, dynamic>;
              final isRead = data['isRead'] ?? false;
              final timestamp = (data['timestamp'] as Timestamp?)?.toDate();

              return ListTile(
                title: Text(
                  data['title'] ?? 'No Title',
                  style: TextStyle(
                    fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data['body'] ?? 'No Body'),
                    if (timestamp != null)
                      Text(
                        _formatTimestamp(timestamp),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
                trailing: isRead
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.mark_email_read, color: Colors.blue),
                  onPressed: () async {
                    await _markAsRead(context, notification.id);
                  },
                ),
                onTap: () async {
                  if (!isRead) {
                    await _markAsRead(context, notification.id);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _markAsRead(BuildContext context, String notificationId) async {
    try {
      await _notificationService.markNotificationAsRead(notificationId);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error marking notification as read: $e')),
        );
      }
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}