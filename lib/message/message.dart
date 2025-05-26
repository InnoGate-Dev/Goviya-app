import 'package:flutter/material.dart';
import 'package:goviya_app/authentication/login.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import 'package:goviya_app/message/nitifyharvest.dart';
import '../component/harvest_notify_card.dart';
import '../component/tab_button.dart';
import '../home/notification.dart';
import '../models/product.dart';
import '../data/exploredata.dart';
import '../component/explorecard.dart';
import '../constants/colors.dart';

enum PlantTab { myPlant, scheduled, favorite }

class InformPage extends StatefulWidget {
  const InformPage({Key? key}) : super(key: key);

  @override
  State<InformPage> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<InformPage> {
  PlantTab selectedTab = PlantTab.myPlant;
  List<Plant> plants = [];

  @override
  void initState() {
    super.initState();
    _loadPlants();
  }

  void _loadRequest() async {

  }

  void _loadPlants() {
    switch (selectedTab) {
      case PlantTab.myPlant:
        plants = PlantData.getMyPlants();
        break;
      case PlantTab.scheduled:
        plants = PlantData.getScheduledPlants();
        break;
      case PlantTab.favorite:
        plants = PlantData.getFavoritePlants();
        break;
    }
    setState(() {});
  }

  void _onTabChanged(PlantTab tab) {
    setState(() {
      selectedTab = tab;
    });
    _loadPlants();
  }

  void _onScheduleTap(Plant plant) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Schedule ${plant.name}'),
        duration: const Duration(seconds: 2),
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
            "Informed Messages",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content (tabs and plant list)
            Column(
              children: [
                // Tab buttons
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      TabButton(
                        text: 'All',
                        isSelected: selectedTab == PlantTab.myPlant,
                        onTap: () => _onTabChanged(PlantTab.myPlant),
                      ),
                      const SizedBox(width: 8),
                      TabButton(
                        text: 'Ongoing',
                        isSelected: selectedTab == PlantTab.scheduled,
                        onTap: () => _onTabChanged(PlantTab.scheduled),
                      ),
                      const SizedBox(width: 8),
                      TabButton(
                        text: 'Complete',
                        isSelected: selectedTab == PlantTab.favorite,
                        onTap: () => _onTabChanged(PlantTab.favorite),
                      ),
                    ],
                  ),
                ),
                // Plant list
                Expanded(
                  child: plants.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                    itemCount: plants.length,
                    itemBuilder: (context, index) {
                      return HarvestCard(
                        plant: plants[index],
                        onScheduleTap: () => _onScheduleTap(plants[index]),
                      );
                    },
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
                    MaterialPageRoute(builder: (context) => const NotifyHarvestScreen()),
                  );
                },
                label: const Text('Notify New harvest'),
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
    String message;
    IconData icon;

    switch (selectedTab) {
      case PlantTab.myPlant:
        message = 'No harvest notification';
        icon = Icons.add_circle_outline;
        break;
      case PlantTab.scheduled:
        message = 'No Ongoing tasks';
        icon = Icons.local_shipping;
        break;
      case PlantTab.favorite:
        message = 'No Completed tasks';
        icon = Icons.task_alt_sharp;
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: ExploreSection.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(
              fontSize: 18,
              color: ExploreSection.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}