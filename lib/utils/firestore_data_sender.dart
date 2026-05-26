import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreDataSeeder {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> seedAllData() async {
    await seedCategories();
    await seedProducts();
  }

  static Future<void> seedCategories() async {
    final sampleCategories = [
      {
        'name': 'Clothing',
        'displayName': 'Clothing',
        'description': 'Trendy outfits, dresses, and jackets',
        'isActive': true,
        'sortOrder': 1,
        'subcategories': ['Jackets', 'Dress', 'Women Jackets'],
        'metadata': {'color': '#FF5722', 'icon': 'clothing'},
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Shoes',
        'displayName': 'Shoes',
        'description': 'Stylish boots, sneakers, and formal footwear',
        'isActive': true,
        'sortOrder': 2,
        'subcategories': ['Women Shoes'],
        'metadata': {'color': '#4CAF50', 'icon': 'shoes'},
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Kids',
        'displayName': 'Kids',
        'description': 'Cute apparel and essentials for children',
        'isActive': true,
        'sortOrder': 3,
        'subcategories': ['Baby Clothing'],
        'metadata': {'color': '#E91E63', 'icon': 'kids'},
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Bags',
        'displayName': 'Bags',
        'description': 'Professional, travel, and casual backpacks',
        'isActive': true,
        'sortOrder': 4,
        'subcategories': ['Laptop Backpack'],
        'metadata': {'color': '#9C27B0', 'icon': 'bags'},
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Electronics',
        'displayName': 'Electronics',
        'description': 'Electronic devices and gadgets',
        'isActive': true,
        'sortOrder': 5,
        'subcategories': [
          'Smartphones',
          'Laptops',
          'Tablets',
          'Wearables',
          'Audio',
        ],
        'metadata': {'color': '#2196F3', 'icon': 'electronics'},
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Home & Living',
        'displayName': 'Home & Living',
        'description': 'Furniture, kitchenware, and decor',
        'isActive': true,
        'sortOrder': 6,
        'subcategories': ['Furniture', 'Decor', 'Kitchen'],
        'metadata': {'color': '#FFC107', 'icon': 'home'},
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    ];

    try {
      final existingCategories = await _firestore
          .collection('categories')
          .limit(1)
          .get();

      if (existingCategories.docs.isEmpty) {
        for (var category in sampleCategories) {
          await _firestore.collection('categories').add(category);
        }
        print('Sample categories added successfully');
      } else {
        print('Categories already exist in Firestore');
      }
    } catch (e) {
      print('Error adding categories: $e');
    }
  }

  static Future<void> seedProducts() async {
    final sampleProducts = [
      {
        'name': 'Modern Varsity Bomber',
        'category': 'Clothing',
        'subCategory': 'Jackets',
        'price': 5000.0,
        'oldPrice': 6300.0,
        'currency': 'RS',
        'images': ['assets/images/jacket.png'],
        'primaryImage':
            'https://raw.githubusercontent.com/prabavisenevirathne25-create/my-images/27ab075472c4f1f1f9decb958e1ce3b9d34273aa/jacket.png',
        'description': 'Introducing the limited-edition Contrast Corduroy Jacket from Urban Threads. This rugged yet refined two-tone shacket is a modern classic, merging vintage textures with a bold, contemporary aesthetic. Crafted from premium wide-wale corduroy, it features a rich burnt-sienna body contrasted by olive-green sleeves and utility flap pockets. The soft charcoal inner lining ensures all-day comfort, while the snap-button closure adds a clean finish. Durable, multi-pocketed, and perfectly fitted, it’s the ultimate versatile layering piece for any season.',
        'brand': 'TACVASEN',
        'sku': 'TV-MBJ-01LG-M',
        'stock': 150,
        'isActive': true,
        'isFeatured': true,
        'isOnSale': true,
        'rating': 4.5,
        'reviewCount': 90,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },

      {
        'name': 'Buckled Lace-Up Heeled Bootie',
        'category': 'Shoes',
        'subCategory': 'Women Shoes',
        'price': 7000.0,
        'oldPrice': 10000.0,
        'currency': 'RS',
        'images': ['assets/images/S4.png'],
        'primaryImage':
            'https://raw.githubusercontent.com/prabavisenevirathne25-create/my-images/27ab075472c4f1f1f9decb958e1ce3b9d34273aa/S4.png',
        'description': 'This design is a Buckled Lace-Up Heeled Bootie. It features a rugged yet chic aesthetic, combining a high-top lace-up front with a side zipper for accessibility. A decorative side strap with a gold-tone buckle adds a refined detail, while the thick, lugged platform and chunky block heel provide stability and height. The interior is finished with a trendy leopard-print lining.The primary material is synthetic faux-suede (microsuede), offering a soft, matte texture. The outsole is made of durable thermoplastic rubber (TPR), providing excellent grip and impact resistance.',
        'brand': 'HOTRA',
        'sku': 'HT-WLB-002-BRN',
        'stock': 85,
        'isActive': true,
        'isFeatured': true,
        'isOnSale': true,
        'rating': 4.5,
        'reviewCount': 114,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },

      {
        'name': 'Holiday A-Line Pleated Dress',
        'category': 'Clothing',
        'subCategory': 'Dress',
        'price': 2500.0,
        'oldPrice': 3500.0,
        'currency': 'RS',
        'images': ['assets/images/Kids7.jpg'],
        'primaryImage':
            'https://raw.githubusercontent.com/prabavisenevirathne25-create/my-images/27ab075472c4f1f1f9decb958e1ce3b9d34273aa/Kids7.jpg',
        'description': 'This design is a Plaid-Trimmed A-Line Dress. It features a classic, sleeveless A-line silhouette with a prominent central inverted box pleat that adds volume and structure. The hemline is uniquely embellished with four decorative bows crafted from a traditional dark navy and green plaid fabric, creating a sophisticated holiday or formal aesthetic.',
        'brand': 'Balloon Chic',
        'sku': 'BC-GWD-24-GRN',
        'stock': 45,
        'isActive': true,
        'isFeatured': true,
        'isOnSale': true,
        'rating': 4.5,
        'reviewCount': 50,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },

      {
        'name': 'Toddler Sailor Romper Set',
        'category': 'Kids',
        'subCategory': 'Baby Clothing',
        'price': 3000.0,
        'oldPrice': 4000.0,
        'currency': 'RS',
        'images': ['assets/images/Kids2.png'],
        'primaryImage':
            'https://raw.githubusercontent.com/prabavisenevirathne25-create/my-images/27ab075472c4f1f1f9decb958e1ce3b9d34273aa/Kids2.png',
        'description': 'This design is a Toddler Sailor Romper Set. It features a classic nautical aesthetic with a navy blue short-sleeved top, a traditional sailor collar with white striped piping, and a matching white necktie. The coordinating shorts include an elastic waistband and gold-tone anchor buttons. The ensemble is completed by a captain’s hat with an embroidered anchor emblem.The set is crafted from a cotton-polyester poplin, providing a crisp, structured look that remains breathable. This durable, woven fabric ensures the outfit maintains its sharp silhouette for formal events or photography.',
        'brand': 'Spring Notion',
        'sku': 'SN-NSS-20-NAV',
        'stock': 58,
        'isActive': true,
        'isFeatured': true,
        'isOnSale': true,
        'rating': 4.5,
        'reviewCount': 84,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },

      {
        'name': 'Cropped Bomber Jacket',
        'category': 'Clothing',
        'subCategory': 'Women Jackets',
        'price': 5700.0,
        'oldPrice': 8800.0,
        'currency': 'RS',
        'images': ['assets/images/wo3 - 1.png'],
        'primaryImage':
            'https://raw.githubusercontent.com/prabavisenevirathne25-create/my-images/27ab075472c4f1f1f9decb958e1ce3b9d34273aa/wo3%20-%201.png',
        'description': 'This teal-colored biker jacket is meticulously crafted from premium vegan leather, specifically high-density polyurethane (PU). This advanced synthetic material is designed to mimic the luxurious look and buttery-soft feel of genuine lambskin while remaining entirely cruelty-free. The fabric features a fine, pebbled texture that enhances its durability, making it naturally water-resistant and easy to maintain with a simple damp cloth. Lightweight yet structured, the material provides excellent wind protection, making it an ideal choice for transitional weather and versatile, high-fashion styling.',
        'brand': 'Tanming',
        'sku': 'TM-WMB-08BL-M',
        'stock': 15,
        'isActive': true,
        'isFeatured': true,
        'isOnSale': true,
        'rating': 4.5,
        'reviewCount': 142,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },

      {
        'name': 'Professional Backpack',
        'category': 'Bags',
        'subCategory': 'Laptop Backpack',
        'price': 6300.0,
        'oldPrice': 9000.0,
        'currency': 'RS',
        'images': ['assets/images/backpack.png'],
        'primaryImage':
            'https://raw.githubusercontent.com/prabavisenevirathne25-create/my-images/27ab075472c4f1f1f9decb958e1ce3b9d34273aa/backpack.png',
        'description': 'This design is a Professional Minimalist Backpack. It features a sleek, structured silhouette with a clean cream finish and contrasting brown leather accents on the top handle and zipper pulls. The design includes multiple organized compartments, a discrete gold-tone logo plate, and slim side pockets for a refined, modern aesthetic.',
        'brand': 'GOLF SUPAGS',
        'sku': 'GS-WLB-14AP-02',
        'stock': 30,
        'isActive': true,
        'isFeatured': true,
        'isOnSale': true,
        'rating': 4.5,
        'reviewCount': 342,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    ];
    try {
      final existingProducts = await _firestore
          .collection('products')
          .limit(1)
          .get();

      if (existingProducts.docs.isEmpty) {
        for (var product in sampleProducts) {
          await _firestore.collection('products').add(product);
        }
        print('Sample products added successfully');
      } else {
        print('Products already exist in Firestore');
      }
    } catch (e) {
      print('Error adding products: $e');
    }
  }
}
