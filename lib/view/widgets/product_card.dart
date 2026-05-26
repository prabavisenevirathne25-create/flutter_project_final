import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_project_final/controllers/wishlist_controller.dart';
import 'package:flutter_project_final/models/product.dart';
import 'package:flutter_project_final/utils/app_textstyles.dart';
import 'package:flutter_project_final/view/product_details_screen.dart';

class ProductCard extends StatefulWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool isFavorite = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        /// MAIN CARD
        Container(
          width: 170,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,

            children: [
              /// IMAGE AREA
              Container(
                height: 140,
                margin: const EdgeInsets.all(8),

                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,

                  borderRadius: BorderRadius.circular(20),
                ),

                child: Stack(
                  children: [
                    /// PRODUCT IMAGE
                    Center(
                      child: product.primaryImage.startsWith('http')
                          /// NETWORK IMAGE
                          ? Image.network(
                              product.primaryImage,
                              height: 100,
                              fit: BoxFit.contain,

                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) {
                                      return child;
                                    }

                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  },

                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.image_not_supported,
                                  size: 30,
                                  color: Colors.grey,
                                );
                              },
                            )
                          /// ASSET IMAGE
                          : Image.asset(
                              product.primaryImage,
                              height: 100,
                              fit: BoxFit.contain,

                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.image_not_supported,
                                  size: 30,
                                  color: Colors.grey,
                                );
                              },
                            ),
                    ),

                    /// DISCOUNT TAG
                    if (product.oldPrice != null) _buildDiscountTag(product),

                    /// FAVORITE BUTTON
                    Positioned(
                      top: 8,
                      right: 8,

                      child: GetBuilder<WishlistController>(
                        id: 'wishlist_${product.id}',
                        builder: (wishlistController) {
                          final isWishlist = wishlistController
                              .isProductInWishlist(product.id);
                          return IconButton(
                            icon: Icon(
                              isWishlist
                                  ? Icons.favorite
                                  : Icons.favorite_border,

                              color: isWishlist
                                  ? Theme.of(context).primaryColor
                                  : isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),

                            onPressed: () {
                              wishlistController.toggleWishlist(product);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              /// PRODUCT INFO
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    /// PRODUCT NAME
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    /// CATEGORY
                    Text(
                      product.category,

                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 8),

                    /// PRICE
                    _buildPriceRow(context, product),
                  ],
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),

        /// CART BUTTON
        Positioned(
          bottom: -12,
          right: 12,

          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailsScreen(product: product),
                ),
              );
            },

            child: Container(
              padding: const EdgeInsets.all(10),

              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.add_shopping_cart,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// DISCOUNT TAG
  Widget _buildDiscountTag(Product product) {
    final discount =
        ((product.oldPrice! - product.price) / product.oldPrice! * 100).round();

    return Positioned(
      top: 10,
      left: 10,

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),

        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 117, 0, 204),
          borderRadius: BorderRadius.circular(10),
        ),

        child: Text(
          '$discount%',

          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// PRICE ROW
  Widget _buildPriceRow(BuildContext context, Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        /// OLD PRICE
        if (product.oldPrice != null)
          Text(
            'Rs. ${product.oldPrice!.toStringAsFixed(0)}',

            style: const TextStyle(
              decoration: TextDecoration.lineThrough,
              color: Colors.grey,
              fontSize: 10,
            ),
          ),

        /// CURRENT PRICE
        Text(
          'Rs. ${product.price.toStringAsFixed(0)}',

          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: Theme.of(context).primaryColor,
          ),
        ),
      ],
    );
  }
}
