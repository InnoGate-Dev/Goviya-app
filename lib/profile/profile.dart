import 'package:flutter/material.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import 'package:goviya_app/profile/profile_screen.dart';
import '../util/util.dart';
import 'accountdelete.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isLoading = true;
  String? userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    try {
      String? id = await getUserId();
      setState(() {
        userId = id;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading user data: $e')));
    }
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
            "Profile",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.settings, color: Colors.black),
            onSelected: (value) {
              if (value == 1) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const DeleteAccountScreen(),
                  ),
                );
              }
            },
            itemBuilder:
                (BuildContext context) => <PopupMenuEntry<int>>[
                  const PopupMenuItem<int>(
                    value: 1,
                    child: ListTile(
                      leading: Icon(Icons.delete, color: Colors.red),
                      title: Text('Delete Account'),
                    ),
                  ),
                ],
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            bottom: 80,
            child:
                isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : userId != null
                    ? ProfileScreen(uid: userId!)
                    : const Center(
                      child: Text(
                        'Unable to load profile',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
          ),

          NavBar(currentIndex: 4),
        ],
      ),
    );
  }
}
