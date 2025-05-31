// Example: Using notifications in any widget/screen
import 'package:flutter/material.dart';
import '../notification_service.dart';

class ExampleNotificationScreen extends StatefulWidget {
  @override
  _ExampleNotificationScreenState createState() => _ExampleNotificationScreenState();
}

class _ExampleNotificationScreenState extends State<ExampleNotificationScreen> {
  String _fcmToken = "Loading...";
  List<String> _receivedMessages = [];

  @override
  void initState() {
    super.initState();
    _setupNotifications();
  }

  void _setupNotifications() {
    // Get FCM token
    String? token = NotificationService.getToken();
    setState(() {
      _fcmToken = token ?? "Failed to get token";
    });

    // Listen for incoming messages
    NotificationService.setOnMessageCallback((message) {
      setState(() {
        _receivedMessages.insert(0,
            'Title: ${message['notification']['title']}\n'
                'Body: ${message['notification']['body']}'
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notification Examples'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // FCM Token Display
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FCM Token:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    SizedBox(height: 8),
                    SelectableText(_fcmToken, style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Notification Buttons
            Text('Send Notifications:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),

            // Basic notification
            ElevatedButton.icon(
              onPressed: () => _sendBasicNotification(),
              icon: Icon(Icons.notifications),
              label: Text('Send Basic Notification'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            ),

            SizedBox(height: 8),

            // Scheduled notification
            ElevatedButton.icon(
              onPressed: () => _sendScheduledNotification(),
              icon: Icon(Icons.schedule),
              label: Text('Schedule Notification (5 seconds)'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            ),

            SizedBox(height: 8),

            // Custom notification
            ElevatedButton.icon(
              onPressed: () => _sendCustomNotification(),
              icon: Icon(Icons.star),
              label: Text('Send Custom Notification'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            ),

            SizedBox(height: 8),

            // Topic subscription
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _subscribeToTopic(),
                    icon: Icon(Icons.add_circle),
                    label: Text('Subscribe to "news"'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _unsubscribeFromTopic(),
                    icon: Icon(Icons.remove_circle),
                    label: Text('Unsubscribe from "news"'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  ),
                ),
              ],
            ),

            SizedBox(height: 8),

            // Cancel notifications
            ElevatedButton.icon(
              onPressed: () => _cancelAllNotifications(),
              icon: Icon(Icons.clear_all),
              label: Text('Cancel All Notifications'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
            ),

            SizedBox(height: 20),

            // Received messages
            Text('Received Messages:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),

            Container(
              height: 200,
              child: _receivedMessages.isEmpty
                  ? Center(child: Text('No messages received yet'))
                  : ListView.builder(
                itemCount: _receivedMessages.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      leading: Icon(Icons.message, color: Colors.blue),
                      title: Text(_receivedMessages[index]),
                      subtitle: Text('Received: ${DateTime.now().toString().substring(11, 19)}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Example notification methods
  void _sendBasicNotification() {
    NotificationService.showLocalNotification(
      title: 'Hello!',
      body: 'This is a basic notification from your app!',
    );

    _showSnackBar('Basic notification sent!');
  }

  void _sendScheduledNotification() {
    final scheduledTime = DateTime.now().add(Duration(seconds: 5));

    NotificationService.showScheduledNotification(
      title: 'Scheduled Notification',
      body: 'This notification was scheduled 5 seconds ago!',
      scheduledTime: scheduledTime,
    );

    _showSnackBar('Notification scheduled for 5 seconds from now!');
  }

  void _sendCustomNotification() {
    NotificationService.showNotificationWithSound(
      title: '🌟 Custom Notification',
      body: 'This notification has custom styling and sound!',
      payload: 'custom_notification_data',
    );

    _showSnackBar('Custom notification sent!');
  }

  void _subscribeToTopic() {
    NotificationService.subscribeToTopic('news');
    _showSnackBar('Subscribed to "news" topic!');
  }

  void _unsubscribeFromTopic() {
    NotificationService.unsubscribeFromTopic('news');
    _showSnackBar('Unsubscribed from "news" topic!');
  }

  void _cancelAllNotifications() {
    NotificationService.cancelAllNotifications();
    _showSnackBar('All notifications cancelled!');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

// EXAMPLE: Using notifications from anywhere in your app
class AnyOtherWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      child: ElevatedButton(
        onPressed: () {
          // You can call notifications from ANYWHERE in your app!
          NotificationService.showLocalNotification(
            title: 'From Any Widget!',
            body: 'This notification was triggered from any widget in your app!',
          );
        },
        child: Text('Send Notification from Here'),
      ),
    );
  }
}

// EXAMPLE: Using notifications based on app logic
class BusinessLogicExample {
  // Example: Send notification when user completes a task
  static void onTaskCompleted(String taskName) {
    NotificationService.showLocalNotification(
      title: 'Task Completed! 🎉',
      body: 'You have successfully completed: $taskName',
    );
  }

  // Example: Send notification for reminders
  static void setReminder(String message, DateTime when) {
    NotificationService.showScheduledNotification(
      title: 'Reminder',
      body: message,
      scheduledTime: when,
    );
  }

  // Example: Send notification for updates
  static void notifyUpdate(String updateMessage) {
    NotificationService.showLocalNotification(
      title: 'App Update',
      body: updateMessage,
    );
  }
}