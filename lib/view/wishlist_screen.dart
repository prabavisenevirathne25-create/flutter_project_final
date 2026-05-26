import 'package:flutter/material.dart';
import 'package:flutter_project_final/controllers/cart_controller.dart';
import 'package:get/get.dart';
import 'package:flutter_project_final/utils/app_textstyles.dart';
import 'package:flutter_project_final/controllers/wishlist_controller.dart';
import 'package:flutter_project_final/models/product.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'My Wishlist',
          style: AppTextStyles.withColor(
            AppTextStyles.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.search,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
      body: GetBuilder<WishlistController>(
        builder: (wishlistController) {
          if (wishlistController.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (wishlistController.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    wishlistController.errorMessage,
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => wishlistController.refreshWishlist(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (wishlistController.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your Wishlist is Empty',
                    style: AppTextStyles.withColor(
                      AppTextStyles.h3,
                      Colors.grey[500]!,
                    ),
                  ),
                ],
              ),
            );
          }
          return CustomScrollView(
            slivers: [
              //summary selection
              SliverToBoxAdapter(
                child: _buildSummerySelection(
                  context,
                  wishlistController.itemCount,
                ),
              ),
              //wishlist items
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildWishlistItem(
                      context,
                      wishlistController.wishlistProducts[index],
                    ),
                    childCount: wishlistController.wishlistProducts.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummerySelection(BuildContext context, int itemCount) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.grey[100],
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$itemCount Items',
                style: AppTextStyles.withColor(
                  AppTextStyles.h2,
                  Theme.of(context).textTheme.bodyLarge!.color!,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'in your wishlist',
                style: AppTextStyles.withColor(
                  AppTextStyles.bodyMedium,
                  isDark ? Colors.grey[400]! : Colors.grey[600]!,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () => _addAllToCart(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(
              'Add All to Card',
              style: AppTextStyles.withColor(
                AppTextStyles.buttonMedium,
                Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  //Add All wishlist items to cart
  Future<void> _addAllToCart() async {
    final wishlistController = Get.find<WishlistController>();
    final cartController = Get.find<CartController>();

    if (wishlistController.isEmpty) {
      Get.snackbar(
        'Empty Wishlist',
        'Your wishlist is empty',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      return;
    }
    final confirmed = await _showAddAllConfirmationDialog();
    if (!confirmed) return;

    //show loading dialog
    Get.dialog(
      const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
      barrierDismissible: false,
    );
    int successCount = 0;
    int failureCount = 0;
    List<String> failedProducts = [];

    //add each wishlist item to cart
    for (var wishlistItem in wishlistController.wishlistItems) {
      final product = wishlistItem.product;

    
      try {
        final success = await cartController.addToCart(
          product: product,
          quantity: 1,
          showNotification: false,
        );

        if (success) {
          successCount++;
        } else {
          failureCount++;
          failedProducts.add(product.name);
        }
      } catch (e) {
        failureCount++;
        failedProducts.add(product.name);
        print('Error adding ${product.name} to cart: $e');
      }
    }

    //close loading dialog
    try {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    } catch (e) {
      while (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
    // Small delay to ensure dialog is closed before showing snackbar
    await Future.delayed(const Duration(milliseconds: 200));

    // show result notification
    if (successCount > 0 && failureCount == 0) {
      Get.snackbar(
        'Success!',
        '$successCount items added to cart',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else if (successCount > 0 && failureCount > 0) {
      Get.snackbar(
        'Partially Added',
        '$successCount items added, $failureCount failed',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'Failed',
        'Failed to add items to cart. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // show confirmation dialog for adding all items to cart
  Future<bool> _showAddAllConfirmationDialog() async {
    final wishlistController = Get.find<WishlistController>();
    final itemCount = wishlistController.itemCount;

    return await Get.dialog<bool>(
          AlertDialog(
            backgroundColor: Theme.of(Get.context!).cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ), // RoundedRectangleBorder
            title: Text(
              'Add All to Cart',
              style: AppTextStyles.withColor(
                AppTextStyles.h3,
                Theme.of(Get.context!).textTheme.headlineMedium!.color!,
              ),
            ),
            content: Text(
              'Add all $itemCount items from your wishlist to cart?\n\nProducts with sizes will use the first available size.',
              style: AppTextStyles.withColor(
                AppTextStyles.bodyMedium,
                Theme.of(Get.context!).textTheme.bodyMedium!.color!,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: Text(
                  'Cancel',
                  style: AppTextStyles.withColor(
                    AppTextStyles.buttonMedium,
                    Colors.grey[600]!,
                  ), // AppTextStyle.withColor
                ), // Text
              ), // TextButton
              ElevatedButton(
                onPressed: () => Get.back(result: true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(Get.context!).primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Add All',
                  style: AppTextStyles.withColor(
                    AppTextStyles.buttonMedium,
                    Colors.white,
                  ),
                ), // Text
              ), // ElevatedButton
            ],
          ), // AlertDialog
        ) ??
        false;
  }

  Widget _buildWishlistItem(BuildContext context, Product product) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.2)
                : Colors.grey.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          /// PRODUCT IMAGE (FIXED)
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(12),
            ),

            child: product.primaryImage.startsWith('http')
                ? Image.network(
                    product.primaryImage,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.image_not_supported,
                        size: 40,
                        color: Colors.grey,
                      );
                    },
                  )
                : Image.asset(
                    product.primaryImage,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.image_not_supported,
                        size: 40,
                        color: Colors.grey,
                      );
                    },
                  ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTextStyles.withColor(
                      AppTextStyles.bodyLarge,
                      Theme.of(context).textTheme.bodyLarge!.color!,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.category,
                    style: AppTextStyles.withColor(
                      AppTextStyles.bodySmall,
                      isDark ? Colors.grey[400]! : Colors.grey[600]!,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rs.${product.price.toStringAsFixed(2)}',
                        style: AppTextStyles.withColor(
                          AppTextStyles.h3,
                          Theme.of(context).textTheme.bodyLarge!.color!,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => _addToCartFromWishlist(product),
                            icon: Icon(
                              Icons.shopping_cart_outlined,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                _showDeleteConfirmationDialog(context, product),
                            icon: Icon(
                              Icons.delete_outlined,
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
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

  //Add product to cart from wishlist
 Future<void> _addToCartFromWishlist(Product product) async {
  final cartController = Get.find<CartController>();

  await cartController.addToCart(
    product: product,
    quantity: 1,
  );
}

   
  //show delete confirmation dialog
  void _showDeleteConfirmationDialog(BuildContext context, Product product) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Remove from Wishlist',
            style: AppTextStyles.withColor(
              AppTextStyles.h3,
              Theme.of(context).textTheme.headlineMedium!.color!,
            ),
          ),
          content: Text(
            'Are you sure you want to remove this item from your wishlist?',
            style: AppTextStyles.withColor(
              AppTextStyles.bodyMedium,
              Theme.of(context).textTheme.bodyMedium!.color!,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text(
                'Cancel',
                style: AppTextStyles.withColor(
                  AppTextStyles.buttonMedium,
                  isDark ? Colors.grey[400]! : Colors.grey[600]!,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final wishlistController = Get.find<WishlistController>();
                wishlistController.removeFromWishlist(product.id);
                Get.back();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Remove',
                style: AppTextStyles.withColor(
                  AppTextStyles.buttonMedium,
                  Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
