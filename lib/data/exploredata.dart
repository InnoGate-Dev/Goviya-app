import '../models/product.dart';

class PlantData {
  static List<Plant> getAllPlants() {
    return [
      Plant(
        id: '1',
        name: 'Bule face',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/bule_face.png',
      ),
      Plant(
        id: '2',
        name: 'Snake plant',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/snake_plant.png',
      ),
      Plant(
        id: '3',
        name: 'Split-leaf',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/split_leaf.png',
      ),
      Plant(
        id: '4',
        name: 'Philodendron',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/philodendron.png',
      ),
      Plant(
        id: '5',
        name: 'Bule face',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/bule_face.png',
      ),
      Plant(
        id: '6',
        name: 'Snake plant',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/snake_plant.png',
      ),
      Plant(
        id: '7',
        name: 'Split-leaf',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/split_leaf.png',
      ),
      Plant(
        id: '8',
        name: 'Philodendron',
        size: 'Small',
        description: 'Bule face is a species of flower in many countries...',
        imagePath: 'assets/images/philodendron.png',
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