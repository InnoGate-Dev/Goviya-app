import '../models/product.dart';

class PlantData {
  static List<Plant> getAllPlants() {
    return [
      Plant(
        id: '1',
        name: 'Bule face',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/logo.png',
      ),
      Plant(
        id: '2',
        name: 'Snake plant',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/logo.png',
      ),
      Plant(
        id: '3',
        name: 'Split-leaf',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/logo.png',
      ),
      Plant(
        id: '4',
        name: 'Philodendron',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/logo.png',
      ),
      Plant(
        id: '5',
        name: 'Bule face',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/logo.png',
      ),
      Plant(
        id: '6',
        name: 'Snake plant',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/logo.png',
      ),
      Plant(
        id: '7',
        name: 'Split-leaf',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/logo.png',
      ),
      Plant(
        id: '8',
        name: 'Philodendron',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/logo.png',
      ),
    ];
  }

  static List<Plant> getMyPlants() {
    return getAllPlants();
  }

  static List<Plant> getScheduledPlants() {
    return getAllPlants().where((plant) => plant.isScheduled).toList();
  }

  static List<Plant> getFavoritePlants() {
    return getAllPlants().where((plant) => plant.isFavorite).toList();
  }
}