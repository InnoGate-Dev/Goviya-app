import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/harvestNotification.dart'; // Adjust path to your HarvestNotify, PickupLocation, and Product models

class HarvestNotifyData {
  // Returns a list of all harvest notifications for testing
  static List<HarvestNotify> getAllNotifications() {
    const String userId = 'Mn8O0cOWRAeYwWPXmXTbFHfJFOb2';
    return [
      HarvestNotify(
        farmerId: userId,
        pickupLocation: PickupLocation(
          type: 'both',
          address: '123 Farm Road, Colombo',
          latitude: 6.9271,
          longitude: 79.8612,
          accuracy: 10.5,
        ),
        products: [
          Product(
            amount: '50 kg',
            productName: 'Rice',
          ),
          Product(
            amount: '20 kg',
            productName: 'Vegetables',
          ),
        ],
        notes: 'Ready for pickup by tomorrow morning.',
        createdAt: DateTime(2025, 5, 25, 10, 30),
        status: 'Pending',
        isCompleted: 'False',
      ),
      HarvestNotify(
        farmerId: userId,
        pickupLocation: PickupLocation(
          type: 'address',
          address: '456 Warehouse Lane, Kandy',
        ),
        products: [
          Product(
            amount: '100 kg',
            productName: 'Corn',
          ),
        ],
        notes: 'Urgent pickup required.',
        createdAt: DateTime(2025, 5, 24, 15, 45),
        status: 'Approved',
        isCompleted: 'False',
      ),
      HarvestNotify(
        farmerId: userId,
        pickupLocation: PickupLocation(
          type: 'coordinates',
          latitude: 6.0535,
          longitude: 80.2200,
          accuracy: 15.2,
        ),
        products: [
          Product(
            amount: '30 kg',
            productName: 'Tomatoes',
          ),
          Product(
            amount: '10 kg',
            productName: 'Cucumbers',
          ),
        ],
        notes: null,
        createdAt: DateTime(2025, 5, 23, 9, 0),
        status: 'Completed',
        isCompleted: 'True',
      ),
      HarvestNotify(
        farmerId: userId,
        pickupLocation: PickupLocation(
          type: 'both',
          address: '789 Market Street, Colombo',
          latitude: 6.9271,
          longitude: 79.8612,
          accuracy: 9.8,
        ),
        products: [
          Product(
            amount: '200 kg',
            productName: 'Potatoes',
          ),
        ],
        notes: 'Contact farmer before pickup.',
        createdAt: DateTime(2025, 5, 22, 14, 20),
        status: 'Pending',
        isCompleted: 'False',
      ),
      HarvestNotify(
        farmerId: userId,
        pickupLocation: PickupLocation(
          type: 'coordinates',
          latitude: 8.5874,
          longitude: 81.2152,
          accuracy: 11.0,
        ),
        products: [
          Product(
            amount: '80 kg',
            productName: 'Carrots',
          ),
          Product(
            amount: '40 kg',
            productName: 'Onions',
          ),
        ],
        notes: 'Available next week.',
        createdAt: DateTime(2025, 5, 21, 11, 15),
        status: 'Approved',
        isCompleted: 'True',
      ),
    ];
  }

  // Returns notifications filtered by userId to simulate Firestore query
  static List<HarvestNotify> getUserNotifications(String userId) {
    return getAllNotifications().where((notification) {
      return notification.farmerId == userId;
    }).toList();
  }

  // Returns notifications filtered by userId and status
  static List<HarvestNotify> getNotificationsByStatus(String userId, String status) {
    return getUserNotifications(userId).where((notification) {
      return notification.status == status;
    }).toList();
  }

  // Returns notifications filtered by userId and isCompleted
  static List<HarvestNotify> getNotificationsByCompletion(String userId, String isCompleted) {
    return getUserNotifications(userId).where((notification) {
      return notification.isCompleted == isCompleted;
    }).toList();
  }

  //Returns notifications filtered by userId, sorted by createdAt (descending)
  static List<HarvestNotify> getSortedNotifications(String userId) {
    final notifications = getUserNotifications(userId);
    notifications.sort((a, b) {
      if (a.createdAt == null || b.createdAt == null) {
        return 0; // Handle null cases, if any
      }
      return b.createdAt!.compareTo(a.createdAt!); // Descending order
    });
    return notifications;
  }

  // // Returns notifications filtered by userId and status, sorted by createdAt (descending)
  static List<HarvestNotify> getSortedNotificationsByStatus(String userId, String status) {
    final notifications = getNotificationsByStatus(userId, status);
    notifications.sort((a, b) {
      if (a.createdAt == null || b.createdAt == null) {
        return 0;
      }
      return b.createdAt!.compareTo(a.createdAt!);
    });
    return notifications;
  }

  // // Returns notifications filtered by userId and isCompleted, sorted by createdAt (descending)
  static List<HarvestNotify> getSortedNotificationsByCompletion(String userId, String isCompleted) {
    final notifications = getNotificationsByCompletion(userId, isCompleted);
    notifications.sort((a, b) {
      if (a.createdAt == null || b.createdAt == null) {
        return 0;
      }
      return b.createdAt!.compareTo(a.createdAt!);
    });
    return notifications;
  }
}