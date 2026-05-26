import 'package:cloud_firestore/cloud_firestore.dart';

class ConfirmedFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String collectionName = 'confirmed_orders';

  /// SAVE ORDER
  Future<void> saveConfirmedOrder({
    required String orderId,
    required String userId,
    required double totalAmount,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      if (items.isEmpty) {
        throw Exception("Cart is empty");
      }

      await _firestore.collection(collectionName).doc(orderId).set({
        'orderId': orderId,
        'userId': userId,
        'totalAmount': totalAmount,
        'items': items,
        'status': 'Confirmed',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error saving order: $e');
    }
  }

  /// UPDATE STATUS
  Future<void> updateOrderStatus({
    required String orderId,
    required String status,
  }) async {
    try {
      await _firestore.collection(collectionName).doc(orderId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error updating order: $e');
    }
  }

  /// GET SINGLE ORDER
  Future<Map<String, dynamic>?> getOrder(String orderId) async {
    try {
      final snapshot =
          await _firestore.collection(collectionName).doc(orderId).get();

      if (!snapshot.exists) return null;
      return snapshot.data();
    } catch (e) {
      throw Exception('Error getting order: $e');
    }
  }

  /// GET USER ORDERS (SAFE - NO INDEX ERROR)
  Stream<QuerySnapshot<Map<String, dynamic>>> getUserOrders(String userId) {
    return _firestore
        .collection(collectionName)
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  /// DELETE ORDER
  Future<void> deleteOrder(String orderId) async {
    try {
      await _firestore.collection(collectionName).doc(orderId).delete();
    } catch (e) {
      throw Exception('Error deleting order: $e');
    }
  }
}