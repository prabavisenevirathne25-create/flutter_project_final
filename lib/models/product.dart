import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final String? subCategory;
  final double price;
  final double? oldPrice;
  final String? currency;
  final String description;
  final List<String> images;
  final String primaryImage;
  final String? brand;
  final String? sku;
  final int stock;
  final bool isActive;
  final bool isFeatured;
  final bool isOnSale;
  final double rating;
  final int reviewCount;
  final List<String> tags;
  final Map<String, dynamic> specifications;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    this.subCategory,
    required this.price,
    this.oldPrice,
    this.currency = 'RS',
    required this.images,
    required this.primaryImage,
    required this.description,
    this.brand,
    this.sku,
    this.stock = 0,
    this.isActive = true,
    this.isFeatured = false,
    this.isOnSale = false,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.tags = const [],
    this.specifications = const {},
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    return Product(
      id: id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      subCategory: data['subCategory'],
      price: (data['price'] ?? 0.0).toDouble(),
      oldPrice: data['oldPrice']?.toDouble(),
      currency: data['currency'] ?? 'RS',
      images: List<String>.from(data['images'] ?? []),
      primaryImage: data['primaryImage'] ?? data['images']?[0] ?? '',
      description: data['description'] ?? '',
      brand: data['brand'],
      sku: data['sku'],
      stock: data['stock'] ?? 0,
      isActive: data['isActive'] ?? true,
      isFeatured: data['isFeatured'] ?? false,
      isOnSale: data['isOnSale'] ?? false,
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      tags: List<String>.from(data['tags'] ?? []),
      specifications: Map<String, dynamic>.from(data['specifications'] ?? {}),
      createdAt: data['createdAt']?.toDate(),
      updatedAt: data['updatedAt']?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'subCategory': subCategory,
      'price': price,
      'oldPrice': oldPrice,
      'currency': currency,
      'images': images,
      'primaryImage': primaryImage,
      'brand': brand,
      'sku': sku,
      'stock': stock,
      'isActive': isActive,
      'isFeatured': isFeatured,
      'isOnSale': isOnSale,
      'rating': rating,
      'reviewCount': reviewCount,
      'tags': tags,
      'specifications': specifications,
      'description': description,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  String get imageUrl => primaryImage;

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  int get discountPercentage {
    if (!hasDiscount) return 0;
    return ((oldPrice! - price) / oldPrice! * 100).round();
  }

  bool get isInStock => stock > 0;

  String? get formatedOldPrice =>
      oldPrice != null ? 'Rs${oldPrice!.toStringAsFixed(2)}' : null;
}

final List<Product> products = [
  const Product(
    id: '001',
    name: 'Modern Varsity Bomber',
    category: 'Clothing',
    price: 4800,
    images: ['assets/images/jacket.png'],
    primaryImage: 'assets/images/jacket.png',
    description:
        'Introducing the limited-edition Contrast Corduroy Jacket from Urban Threads. This rugged yet refined two-tone shacket is a modern classic, merging vintage textures with a bold, contemporary aesthetic. Crafted from premium wide-wale corduroy, it features a rich burnt-sienna body contrasted by olive-green sleeves and utility flap pockets. The soft charcoal inner lining ensures all-day comfort, while the snap-button closure adds a clean finish. Durable, multi-pocketed, and perfectly fitted, it’s the ultimate versatile layering piece for any season.',
  ),
  const Product(
    id: '002',
    name: 'Buckled Lace-Up Heeled Bootie',
    category: 'Footwear',
    price: 7000,
    images: ['assets/images/S4.png'],
    primaryImage: 'assets/images/S4.png',
    description:
        'This design is a Buckled Lace-Up Heeled Bootie. It features a rugged yet chic aesthetic, combining a high-top lace-up front with a side zipper for accessibility. A decorative side strap with a gold-tone buckle adds a refined detail, while the thick, lugged platform and chunky block heel provide stability and height. The interior is finished with a trendy leopard-print lining.The primary material is synthetic faux-suede (microsuede), offering a soft, matte texture. The outsole is made of durable thermoplastic rubber (TPR), providing excellent grip and impact resistance.',
  ),
  const Product(
    id: '003',
    name: 'Holiday A-Line Pleated Dress',
    category: 'Clothing',
    price: 2500,
    images: ['assets/images/Kids7.png'],
    primaryImage: 'assets/images/Kids7.png',
    description:
        'This design is a Plaid-Trimmed A-Line Dress. It features a classic, sleeveless A-line silhouette with a prominent central inverted box pleat that adds volume and structure. The hemline is uniquely embellished with four decorative bows crafted from a traditional dark navy and green plaid fabric, creating a sophisticated holiday or formal aesthetic.',
  ),
  const Product(
    id: '004',
    name: 'Toddler Sailor Romper Set',
    category: 'Clothing',
    price: 3000,
    images: ['assets/images/Kids2.png'],
    primaryImage: 'assets/images/Kids2.png',
    description:
        'This design is a Toddler Sailor Romper Set. It features a classic nautical aesthetic with a navy blue short-sleeved top, a traditional sailor collar with white striped piping, and a matching white necktie. The coordinating shorts include an elastic waistband and gold-tone anchor buttons. The ensemble is completed by a captain’s hat with an embroidered anchor emblem.The set is crafted from a cotton-polyester poplin, providing a crisp, structured look that remains breathable. This durable, woven fabric ensures the outfit maintains its sharp silhouette for formal events or photography.',
  ),
  const Product(
    id: '005',
    name: 'Cropped bomber jacket',
    category: 'Clothing',
    price: 5700,
    images: ['assets/images/wo3 - 1.png'],
    primaryImage: 'assets/images/wo3 - 1.png',
    description:
        'This teal-colored biker jacket is meticulously crafted from premium vegan leather, specifically high-density polyurethane (PU). This advanced synthetic material is designed to mimic the luxurious look and buttery-soft feel of genuine lambskin while remaining entirely cruelty-free. The fabric features a fine, pebbled texture that enhances its durability, making it naturally water-resistant and easy to maintain with a simple damp cloth. Lightweight yet structured, the material provides excellent wind protection, making it an ideal choice for transitional weather and versatile, high-fashion styling.',
  ),
  const Product(
    id: '006',
    name: 'Professional  Backpack',
    category: 'Bags',
    price: 6300,
    images: ['assets/images/backpack.png'],
    primaryImage: 'assets/images/backpack.png',
    description:
        'This design is a Professional Minimalist Backpack. It features a sleek, structured silhouette with a clean cream finish and contrasting brown leather accents on the top handle and zipper pulls. The design includes multiple organized compartments, a discrete gold-tone logo plate, and slim side pockets for a refined, modern aesthetic.',
  ),
];
