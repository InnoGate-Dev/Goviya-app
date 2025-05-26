import 'package:flutter/material.dart';
import 'package:goviya_app/authentication/login.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import 'package:goviya_app/component/harvest_notify_popup.dart';
import 'package:goviya_app/message/nitifyharvest.dart';
import '../component/harvest_notify_card.dart';
import '../firebase/firestore_service.dart';
import '../home/notification.dart';
import '../models/harvestNotification.dart';
import '../constants/colors.dart';
import '../util/util.dart';

class InformPage extends StatefulWidget {
  final String uid;
  InformPage({required this.uid});

  @override
  State<InformPage> createState() => _InformPageState();
}

class _InformPageState extends State<InformPage> {
  final FirestoreService _firestoreService = FirestoreService();
  List<HarvestNotificationModel> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() async {
    if (!mounted) return;

    setState(() => isLoading = true);
    try {
      // FIX 1: Use widget.uid instead of getUserId() if this page should show notifications
      // for the specified user ID passed to the widget
      final userId = widget.uid;

      List<HarvestNotificationModel> fetchedNotifications =
      await _firestoreService.getHarvestNotificationsByUser(userId);

      // FIX 2: Safe null handling for createdAt
      fetchedNotifications.sort((a, b) {
        final aDate = a.createdAt ?? DateTime(1970);
        final bDate = b.createdAt ?? DateTime(1970);
        return bDate.compareTo(aDate);
      });

      if (!mounted) return;
      setState(() => notifications = fetchedNotifications);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading notifications: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _onNotificationTap(HarvestNotificationModel notificationMsg) {
    // Show the HarvestNotifyPopUp as a custom dialog
    showDialog(
      context: context,
      builder: (context) => Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Material(
              borderRadius: BorderRadius.circular(16),
              child: HarvestNotifyPopUp(notification: notificationMsg),
            ),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Padding(
          padding: EdgeInsets.only(left: 8.0),
          child: Text(
            "Harvest Notifications",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadNotifications,
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            Column(
              children: [
                // Notification list
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : notifications.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                    onRefresh: () async => _loadNotifications(),
                    child: ListView.builder(
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        return HarvestNotificationCard(
                          notification: notifications[index],
                          onTap: () => _onNotificationTap(notifications[index]),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 80), // Reserve space for NavBar
              ],
            ),
            // Floating Action Button
            Positioned(
              right: 16,
              bottom: 100, // Adjust based on NavBar height
              child: FloatingActionButton.extended(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const NotifyHarvestScreen(),
                    ),
                  ).then((_) => _loadNotifications()); // Refresh after adding new notification
                },
                label: const Text('Notify New Harvest'),
                icon: const Icon(Icons.add),
              ),
            ),
            // Floating NavBar
            const NavBar(currentIndex: 1),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No harvest notifications',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to add a new notification',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}