import 'package:flutter/material.dart';
import 'package:goviya_app/home/dashboard.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import 'package:goviya_app/home/notification.dart';

import '../component/bankdata_popup.dart';
import '../firebase/bankdetailService.dart';
import '../util/util.dart';
//

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}
final bankService = BankDetailService();
class _HomePageState extends State<HomePage> {
  bool isReady = false;
  String? userId;
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    _loadUserId();
    // Ensure widgets depending on context are initialized after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        isReady = true;
      });
    });
  }
  Future<void> _loadUserId() async {
    try {
      String? id = await getUserId();
      setState(() {
        userId = id;
        isLoading = false;
      });
      final result = await bankService.GetFarmerbankDetail(userId!);
      if (result == null) {
        BankDetailsPopupScreen();
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading user data: $e')),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    if (!isReady) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100], // Light background matching components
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
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.black),
            onPressed: () {
              // TODO: Implement notification action
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const NotifScreen()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Dashboard(), // Grid of stats
                //const RecentActivitiesSection(), // Recent activities
                const SizedBox(height: 80), // Extra space to avoid overlap with floating nav
              ],
            ),
          ),
          // Floating NavBar
          const NavBar(currentIndex: 0),
        ],
      ),
    );
  }
}