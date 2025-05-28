import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/exploredata.dart';

class ExploreAdRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'explore_ads'; // Change this to match your collection name

  // Get all ads
  Future<List<ExploreAdModel>> getAllAds() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .orderBy('dateTime', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ExploreAdModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch ads: $e');
    }
  }

  // Get ads by availability
  Future<List<ExploreAdModel>> getAvailableAds() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('isAvailable', isEqualTo: 'Available')
          .orderBy('dateTime', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ExploreAdModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch available ads: $e');
    }
  }

  // Get ad by ID
  Future<ExploreAdModel?> getAdById(String id) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection(_collection)
          .doc(id)
          .get();

      if (doc.exists) {
        return ExploreAdModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch ad: $e');
    }
  }

  // Search ads by title or description
  Future<List<ExploreAdModel>> searchAds(String query) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .orderBy('dateTime', descending: true)
          .get();

      final List<ExploreAdModel> allAds = snapshot.docs
          .map((doc) => ExploreAdModel.fromFirestore(doc))
          .toList();

      // Filter ads based on query
      return allAds.where((ad) {
        return ad.title.toLowerCase().contains(query.toLowerCase()) ||
            ad.description.toLowerCase().contains(query.toLowerCase()) ||
            ad.expectQual.toLowerCase().contains(query.toLowerCase());
      }).toList();
    } catch (e) {
      throw Exception('Failed to search ads: $e');
    }
  }

  // Add new ad (if you need this functionality)
  Future<String> addAd(ExploreAdModel ad) async {
    try {
      final DocumentReference docRef = await _firestore
          .collection(_collection)
          .add(ad.toMap());

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add ad: $e');
    }
  }

  // Update ad (if you need this functionality)
  Future<void> updateAd(String id, Map<String, dynamic> updates) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(id)
          .update(updates);
    } catch (e) {
      throw Exception('Failed to update ad: $e');
    }
  }

  // Delete ad (if you need this functionality)
  Future<void> deleteAd(String id) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(id)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete ad: $e');
    }
  }

  // Get real-time stream of ads (useful for live updates)
  Stream<List<ExploreAdModel>> getAdsStream() {
    return _firestore
        .collection(_collection)
        .orderBy('dateTime', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => ExploreAdModel.fromFirestore(doc))
        .toList());
  }

  // Send message (you might want to create a separate messages collection)
  Future<void> sendMessage({
    required String adId,
    required String senderName,
    required String senderPhone,
    required String message,
  }) async {
    try {
      await _firestore.collection('messages').add({
        'adId': adId,
        'senderName': senderName,
        'senderPhone': senderPhone,
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'sent',
      });
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }
}