import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_project_final/models/product.dart';

class ProductFirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _productsCollection = 'products';

  //get all product
  static Future<List<Product>> getAllProducts() async {
    try {
      final querySnapshot = await _firestore
          .collection(_productsCollection)
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        print(doc.data());

        return Product.fromFirestore(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('Error fetching products: $e');
      return [];
    }
  }
  /// GET PRODUCTS BY CATEGORY
  static Future<List<Product>>
      getProductsByCategory(
    String category,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_productsCollection)
          .where(
            'isActive',
            isEqualTo: true,
          )
          .where(
            'category',
            isEqualTo: category,
          )
          .orderBy(
            'createdAt',
            descending: true,
          )
          .get();

      return querySnapshot.docs.map((doc) {
        return Product.fromFirestore(
          doc.data(),
          doc.id,
        );
      }).toList();

    } catch (e) {
      print(
        'Category error: $e',
      );
      return [];
    }
  }
  /// GET FEATURED PRODUCTS
  static Future<List<Product>>
      getFeaturedProducts() async {
    try {
      final querySnapshot = await _firestore
          .collection(_productsCollection)
          .where(
            'isActive',
            isEqualTo: true,
          )
          .where(
            'isFeatured',
            isEqualTo: true,
          )
          .orderBy(
            'createdAt',
            descending: true,
          )
          .limit(10)
          .get();

      return querySnapshot.docs.map((doc) {
        return Product.fromFirestore(
          doc.data(),
          doc.id,
        );
      }).toList();

    } catch (e) {
      print(
        'Featured error: $e',
      );
      return [];
    }
  }
  /// GET SALE PRODUCTS
  static Future<List<Product>>
      getSaleProducts() async {
    try {
      final querySnapshot = await _firestore
          .collection(_productsCollection)
          .where(
            'isActive',
            isEqualTo: true,
          )
          .where(
            'isOnSale',
            isEqualTo: true,
          )
          .orderBy(
            'createdAt',
            descending: true,
          )
          .get();

      return querySnapshot.docs.map((doc) {
        return Product.fromFirestore(
          doc.data(),
          doc.id,
        );
      }).toList();

    } catch (e) {
      print(
        'Sale products error: $e',
      );
      return [];
    }
  }
    /// SEARCH PRODUCTS
  static Future<List<Product>>
      searchProducts(
    String searchTerm,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_productsCollection)
          .where(
            'isActive',
            isEqualTo: true,
          )
          .where(
            'searchKeywords',
            arrayContains:
                searchTerm.toLowerCase(),
          )
          .get();

      return querySnapshot.docs.map((doc) {
        return Product.fromFirestore(
          doc.data(),
          doc.id,
        );
      }).toList();

    } catch (e) {
      print(
        'Search error: $e',
      );
      return [];
    }
  }

  /// GET PRODUCT BY ID
  static Future<Product?>
      getProductById(
    String productId,
  ) async {
    try {
      final doc = await _firestore
          .collection(
            _productsCollection,
          )
          .doc(productId)
          .get();

      if (doc.exists){
        return Product.fromFirestore(
          doc.data()!,
          doc.id,
        );
      }

      return null;

    } catch (e) {
      print(
        'Product ID error: $e',
      );
      return null;
    }
  }

  /// PRODUCT STREAM
  static Stream<List<Product>>
      getProductsStream() {
    return _firestore
        .collection(
          _productsCollection,
        )
        .where(
          'isActive',
          isEqualTo: true,
        )
        .orderBy(
          'createdAt',
          descending: true,
        )
        .snapshots()
        .map((snapshot) {

      return snapshot.docs.map((doc) {
        return Product.fromFirestore(
          doc.data(),
          doc.id,
        );
      }).toList();

    });
  }

  /// FILTER BY PRICE
  static Future<List<Product>>
      getProductsByPriceRange({
    required double minPrice,
    required double maxPrice,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection(
            _productsCollection,
          )
          .where(
            'isActive',
            isEqualTo: true,
          )
          .where(
            'price',
            isGreaterThanOrEqualTo:
                minPrice,
          )
          .where(
            'price',
            isLessThanOrEqualTo:
                maxPrice,
          )
          .orderBy('price')
          .get();

      return querySnapshot.docs.map((doc) {
        return Product.fromFirestore(
          doc.data(),
          doc.id,
        );
      }).toList();

    } catch (e) {
      print(
        'Price range error: $e',
      );
      return [];
    }
  }

  /// GET CATEGORIES
  static Future<List<String>>
      getAllCategories() async {
    try {
      final querySnapshot = await _firestore
          .collection(
            _productsCollection,
          )
          .where(
            'isActive',
            isEqualTo: true,
          )
          .get();

      final categories = <String>{};

      for (var doc
          in querySnapshot.docs) {

        var data = doc.data();

        if (data['category'] != null){
          categories.add(
            data['category'] as String);
        }
      }

      return categories.toList()..sort();

    } catch (e) {
      print(
        'Category list error: $e',
      );
      return [];
    }
  }




}
