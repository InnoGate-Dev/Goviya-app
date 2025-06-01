import 'package:cloud_firestore/cloud_firestore.dart';

class ExploreAdMessageService {
  final FirebaseFirestore _firestore;

  // Constructor that allows dependency injection for testing
  ExploreAdMessageService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<String> addExploreAdMessage(Map<String, dynamic> messageData) async {
    try {
      // Validate required fields
      if (messageData['adId'] == null ||
          messageData['senderId'] == null ||
          messageData['receiverId'] == null) {
        throw ArgumentError('Required fields (adId, senderId, receiverId) are missing');
      }

      // Add timestamp if not provided
      if (messageData['timestamp'] == null) {
        messageData['timestamp'] = FieldValue.serverTimestamp();
      }

      // Add the document and return its ID
      final docRef = await _firestore
          .collection('explore_ad_messages')
          .add(messageData);

      return docRef.id;
    } on FirebaseException catch (e) {
      throw Exception('Failed to add message: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  // Optional: Add methods to get messages
  Stream<QuerySnapshot> getMessagesForAd(String adId) {
    return _firestore
        .collection('explore_ad_messages')
        .where('adId', isEqualTo: adId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // Optional: Add method to mark message as read
  Future<void> markMessageAsRead(String messageId) async {
    await _firestore
        .collection('explore_ad_messages')
        .doc(messageId)
        .update({'isRead': true});
  }
}