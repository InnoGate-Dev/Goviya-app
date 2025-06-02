import 'package:flutter/material.dart';
import 'package:goviya_app/home/dashboard.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import 'package:goviya_app/home/notification.dart';
import '../component/bankdata_popup.dart';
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

  // Initialize BankDetailService within the State class to allow dependency injection if needed
  final BankDetailService bankService = BankDetailService();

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
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.black),
            // Disable button if userId is null
            onPressed: userId == null
                ? null
                : () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => NotificationScreen(farmerId: userId!),
                ),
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