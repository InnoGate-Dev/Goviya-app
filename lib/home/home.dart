import 'package:flutter/material.dart';
import 'package:goviya_app/home/dashboard.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import 'package:goviya_app/home/notification.dart';
import '../component/bankdata_popup.dart';
import '../firebase/Getnotification.dart';
import '../firebase/bankdetailService.dart';
import '../util/util.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isReady = false;
  String? userId;
  bool isLoading = true;
  int unreadNotificationCount = 0;
  // Initialize BankDetailService within the State class to allow dependency injection if needed
  final BankDetailService bankService = BankDetailService();
  final FireNotificationService notificationService = FireNotificationService();

  @override
  void initState() {
    super.initState();
    // Load user ID and check bank details after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserId();
      setState(() {
        isReady = true;
      });
    });
  }

  Future<void> _loadUserId() async {
    try {
      setState(() {
        isLoading = true;
      });

      final id = await getUserId();
      if (id == null) {
        throw Exception('User ID could not be retrieved');
      }

      setState(() {
        userId = id;
      });

      // Fetch bank details
      final result = await bankService.GetFarmerbankDetail(id);
      if (result == null && mounted) {
        // Show bank details popup as a dialog
        showDialog(
          context: context,
          builder: (context) => const BankDetailsPopupScreen(),
        );
      }

      await _loadUnreadNotificationCount();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading user data: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _loadUnreadNotificationCount() async {
    if (userId != null) {
      try {
        final count = await notificationService.getUnreadNotificationCount(userId!);
        if (mounted) {
          setState(() {
            unreadNotificationCount = count;
          });
        }
      } catch (e) {
        print('Error loading unread notification count: $e');
      }
    }
  }

  Future<void> _refreshNotificationCount() async {
    await _loadUnreadNotificationCount();
  }

  @override
  Widget build(BuildContext context) {
    // Show loading indicator while userId is being fetched
    if (isLoading || !isReady) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Padding(
          padding: EdgeInsets.only(left: 8.0),
          child: Text(
            "Dashboard",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.black),
                // Disable button if userId is null
                onPressed: userId == null
                    ? null
                    : () async {
                  // Navigate to notification screen
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => NotificationScreen(farmerId: userId!),
                    ),
                  );
                  // Refresh notification count when returning
                  _refreshNotificationCount();
                },
              ),
              // Notification badge
              if (unreadNotificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      unreadNotificationCount > 99 ? '99+' : '$unreadNotificationCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Dashboard(),
                const SizedBox(height: 80), // Space for floating navbar
              ],
            ),
          ),
          const NavBar(currentIndex: 0),
        ],
      ),
    );
  }
}