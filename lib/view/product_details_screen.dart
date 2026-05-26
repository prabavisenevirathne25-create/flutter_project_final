import 'package:flutter/material.dart';
import 'package:flutter_project_final/controllers/cart_controller.dart';
import 'package:flutter_project_final/models/product.dart';
import 'package:flutter_project_final/utils/app_textstyles.dart';
import 'package:flutter_project_final/view/widgets/size_selector.dart';
import 'package:share_plus/share_plus.dart';
import 'package:get/get.dart';
import 'package:flutter_project_final/controllers/wishlist_controller.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  String? selectedSize;

  @override
  void initState() {
    super.initState();

    final availableSizes = _getAvailableSizes();

    if (availableSizes.isNotEmpty) {
      selectedSize = availableSizes.first;
    }
  }

  /// GET SIZES FROM FIREBASE
  List<String> _getAvailableSizes() {
    final sizes = widget.product.specifications['sizes'];

    if (sizes is List) {
      return List<String>.from(sizes);
    }

    return [];
  }

  /// CHECK IMAGE TYPE
  bool _isNetworkImage(String path) {
    return path.startsWith('http');
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    final size = MediaQuery.of(context).size;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final sizes = _getAvailableSizes();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xff111111) : Colors.grey.shade100,

      body: Stack(
        children: [
          /// TOP IMAGE SECTION
          Container(
            height: size.height * 0.45,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? const [Color(0xff1F1F1F), Color(0xff2A2A2A)]
                    : [Colors.white, Colors.grey.shade200],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Hero(
              tag: product.primaryImage,
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: _isNetworkImage(product.primaryImage)
                    ? Image.network(
                        product.primaryImage,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;

                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.broken_image, size: 70);
                        },
                      )
                    : Image.asset(
                        product.primaryImage,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.broken_image, size: 70);
                        },
                      ),
              ),
            ),
          ),

          /// APPBAR
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circleButton(
                    context,
                    icon: Icons.arrow_back_ios_new,
                    onTap: () => Navigator.pop(context),
                  ),

                  Row(
                    children: [
                      GetBuilder<WishlistController>(
                        id: 'wishlist_${product.id}',
                        builder: (wishlistController) {
                          final isInWishlist = wishlistController
                              .isProductInWishlist(product.id);

                          return IconButton(
                            icon: Icon(
                              isInWishlist
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isInWishlist
                                  ? Theme.of(context).primaryColor
                                  : (isDark ? Colors.white : Colors.black),
                            ),
                            onPressed: () {
                              wishlistController.toggleWishlist(product);
                            },
                          );
                        },
                      ),

                      const SizedBox(width: 10),

                      _circleButton(
                        context,
                        icon: Icons.share,
                        onTap: () => _shareProduct(
                          context,
                          product.name,
                          product.description,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          /// DETAILS PANEL
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: size.height * 0.62,
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xff1A1A1A) : Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(35),
                  topRight: Radius.circular(35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// CATEGORY
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      product.category,
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  /// NAME
                  Text(
                    product.name,
                    style: AppTextStyles.withColor(
                      AppTextStyles.h1,
                      isDark ? Colors.white : Colors.black,
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// PRICE + RATING
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rs. ${product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.star, color: Colors.orange, size: 18),
                            SizedBox(width: 4),
                            Text(
                              "4.9",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  /// SIZE
                  Text(
                    "Choose Size",
                    style: AppTextStyles.withColor(
                      AppTextStyles.labelMedium,
                      isDark ? Colors.white : Colors.black,
                    ),
                  ),

                  const SizedBox(height: 15),

                  SizeSelector(
                    sizes: sizes.isNotEmpty
                        ? sizes
                        : ["S", "M", "L", "XL", "XXL"],
                    onSizeSelected: (size) {
                      setState(() {
                        selectedSize = size;
                      });

                      debugPrint("Selected Size: $size");
                    },
                  ),

                  const SizedBox(height: 20),

                  /// DESCRIPTION
                  Text(
                    "Description",
                    style: AppTextStyles.withColor(
                      AppTextStyles.labelMedium,
                      isDark ? Colors.white : Colors.black,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        product.description,
                        style: TextStyle(
                          height: 1.7,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// BUTTONS
                  Row(
                    children: [
                      /// CART BUTTON
                      Container(
                        height: 58,
                        width: 58,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: GetBuilder<CartController>(
                          builder: (cartController) {
                            return IconButton(
                              onPressed: widget.product.stock > 0
                                  ? () => _addToCart(cartController)
                                  : null,
                              icon: const Icon(
                                Icons.shopping_cart_outlined,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 15),

                      /// BUY NOW BUTTON
                      Expanded(
                        child: SizedBox(
                          height: 58,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              side: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            onPressed: () {},
                            child: Text(
                              "Buy Now",
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ADD TO CART
  Future<void> _addToCart(CartController cartController) async {
    final availableSizes = _getAvailableSizes();

    if (availableSizes.isNotEmpty && selectedSize == null) {
      Get.snackbar(
        'Size Required',
        'Please select a size before adding to cart',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );

      return;
    }

    await cartController.addToCart(
      product: widget.product,
      quantity: 1,
      selectedSize: selectedSize,
    );
  }

  /// CIRCLE BUTTON
  Widget _circleButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: IconButton(onPressed: onTap, icon: Icon(icon)),
    );
  }

  /// SHARE PRODUCT
  Future<void> _shareProduct(
    BuildContext context,
    String name,
    String description,
  ) async {
    final box = context.findRenderObject() as RenderBox?;

    await Share.share(
      '$name\n\n$description',
      subject: name,
      sharePositionOrigin: box != null
          ? box.localToGlobal(Offset.zero) & box.size
          : null,
    );
  }
}
