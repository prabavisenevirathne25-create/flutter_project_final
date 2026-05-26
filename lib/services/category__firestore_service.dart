import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_project_final/models/category.dart';

class CategoryFirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'categories';

  // =========================
  // GET ALL CATEGORIES
  // =========================
  static Future<List<Category>> getAllCategories() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: true)
          .orderBy('sortOrder', descending: false)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        return Category.fromFirestore(data, doc.id);
      }).toList();
    } catch (e) {
      print('🔥 Error fetching categories: $e');
      return [];
    }
  }

  // =========================
  // GET CATEGORY BY ID
  // =========================
  static Future<Category?> getCategoryById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();

      if (!doc.exists) return null;

      final data = doc.data();
      if (data == null) return null;

      return Category.fromFirestore(data, doc.id);
    } catch (e) {
      print("🔥 Error fetching category by ID: $e");
      return null;
    }
  }

  // =========================
  // GET BY NAME
  // =========================
  static Future<Category?> getCategoryByName(String name) async {
    try {
      final query = await _firestore
          .collection(_collection)
          .where('name', isEqualTo: name)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (query.docs.isEmpty) return null;

      final doc = query.docs.first;
      return Category.fromFirestore(doc.data(), doc.id);
    } catch (e) {
      print('🔥 Error fetching category by name: $e');
      return null;
    }
  }

  // =========================
  // STREAM (REAL-TIME)
  // =========================
  static Stream<List<Category>> getCategoriesStream() {
    try {
      return _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: true)
          .orderBy('sortOrder')
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return Category.fromFirestore(doc.data(), doc.id);
        }).toList();
      });
    } catch (e) {
      print("🔥 Stream error: $e");
      return const Stream.empty();
    }
  }

  // =========================
  // CREATE CATEGORY
  // =========================
  static Future<bool> createCategory(Category category) async {
    try {
      await _firestore.collection(_collection).doc(category.id).set({
        ...category.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      print('🔥 Error creating category: $e');
      return false;
    }
  }

  // =========================
  // UPDATE CATEGORY
  // =========================
  static Future<bool> updateCategory(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      print('🔥 Error updating category: $e');
      return false;
    }
  }

  // =========================
  // SOFT DELETE
  // =========================
  static Future<bool> deleteCategory(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).update({
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      print('🔥 Error deleting category: $e');
      return false;
    }
  }

  // =========================
  // EXISTS CHECK
  // =========================
  static Future<bool> categoryExists(String name) async {
    try {
      final query = await _firestore
          .collection(_collection)
          .where('name', isEqualTo: name)
          .limit(1)
          .get();

      return query.docs.isNotEmpty;
    } catch (e) {
      print('🔥 Error checking category: $e');
      return false;
    }
  }
}