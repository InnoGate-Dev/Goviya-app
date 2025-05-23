import 'package:flutter/material.dart';
import 'package:goviya_app/component/floatnavbar.dart';
import '../models/product.dart';
import '../data/exploredata.dart';
import '../component/explorecard.dart';
import '../constants/colors.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({Key? key}) : super(key: key);

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  List<Plant> plants = [];

  @override
  void initState() {
    super.initState();
    _loadAllPlants();
  }

  void _loadAllPlants() {
    plants = [
      ...PlantData.getMyPlants(),
      ...PlantData.getScheduledPlants(),
      ...PlantData.getFavoritePlants(),
    ];
    setState(() {});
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
            "Explore",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: plants.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                        itemCount: plants.length,
                        itemBuilder: (context, index) {
                          return PlantCard(
                            plant: plants[index],
                            onScheduleTap: () => _onScheduleTap(plants[index]),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 80), // Extra space to avoid overlap with floating nav
                  ],
                ),
                const NavBar(currentIndex: 2),
              ],
            ),
          ),
        ],
      )
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.local_florist_outlined,
            size: 64,
            color: ExploreSection.textSecondary,
          ),
          SizedBox(height: 16),
          Text(
            'No plants available',
            style: TextStyle(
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