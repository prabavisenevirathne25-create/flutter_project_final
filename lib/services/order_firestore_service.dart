import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_project_final/models/cart_item.dart';

class OrderFirestoreService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static const String _ordersCollection = 'orders';

  // Create Order
  static Future<bool> createOrder({
    required String userId,
    required List<CartItem> cartItems,
    required double totalAmount,
    String status = 'active', // optional default status
  }) async {
    try {
      final now = DateTime.now();

      // Convert cart items to Firestore format
      List<Map<String, dynamic>> items = cartItems.map((item) {
        return {
          'productId': item.product.id,
          'name': item.product.name,
          'price': (item.product.price as num).toDouble(),
          'quantity': item.quantity,
          'image': item.product.imageUrl,
        };
      }).toList();

      // Order Data
      final orderData = {
        'userId': userId,
        'items': items,

        'totalAmount': totalAmount,
        'status': status,

        // order time
        'orderTime': FieldValue.serverTimestamp(),
        'localOrderTime': now.toIso8601String(),
      };

      // Save to Firestore
      await _firestore.collection(_ordersCollection).add(orderData);

      return true;
    } catch (e) {
      print('Error creating order: $e');
      return false;
    }
  }
}