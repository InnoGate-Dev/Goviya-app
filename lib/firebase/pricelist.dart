import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:goviya_app/models/priceListModel.dart';

class PriceListRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  PriceListRepository() {
    _firestore.settings = Settings(
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  Future<List<priceModel>> fetchPriceList() async {
    try {
      final snapshot = await _firestore.collection('product_data').get();
      return snapshot.docs.map((doc) => priceModel.fromSnapshot(doc)).toList();
    } catch (e) {
      print('Error fetching price list: $e');
      return [];
    }
  }
}
