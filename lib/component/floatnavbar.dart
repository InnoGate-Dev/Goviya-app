import 'package:flutter/material.dart';
import 'package:goviya_app/explore/explore.dart';
import '../home/home.dart';
import '../message/message.dart';
import '../profile/profile.dart';

class NavBar extends StatefulWidget {
  final int currentIndex;

  const NavBar({
    Key? key,
    this.currentIndex = 0,
  }) : super(key: key);

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.currentIndex;
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;

    setState(() {
      _selectedIndex = index;
    });

    Widget destination;

    switch (index) {
      case 0:
        destination = const HomePage();
        break;
      case 1:
        destination = const InformPage();
        break;
      case 2:
        destination = const ExplorePage();
        break;
      case 3:
        destination = const ProfilePage();
        break;
      default:
        destination = const HomePage();
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => destination),
    );
  }

  Widget _buildNavItem(int index, IconData icon) {
    final isSelected = _selectedIndex == index;

    return InkWell(
      onTap: () => _onItemTapped(index),
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
          size: 24,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 16, // Adjust this value to control the distance from the bottom
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF5C8D69),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -2), // Adds shadow above to enhance floating effect
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home),
              _buildNavItem(1, Icons.eco),
              _buildNavItem(2, Icons.explore),
              _buildNavItem(3, Icons.person),
            ],
          ),
        ),
      ),
    );
  }
}