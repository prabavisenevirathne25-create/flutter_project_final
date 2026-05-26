import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_project_final/controllers/cart_controller.dart';
import 'package:flutter_project_final/models/cart_item.dart';
import 'package:flutter_project_final/utils/app_textstyles.dart';
import 'package:flutter_project_final/features/checkout/screens/checkout_screen.dart';
import 'package:flutter_project_final/services/order_firestore_service.dart';

import 'package:get/get.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        title: Text(
          'My Cart',
          style: AppTextStyles.withColor(
            AppTextStyles.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
      ),
      body: GetBuilder<CartController>(
        builder: (cartController) {
          if (cartController.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (cartController.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    cartController.errorMessage,
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => cartController.refreshCart(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (cartController.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your cart is empty',
                    style: AppTextStyles.withColor(
                      AppTextStyles.h3,
                      Colors.grey[600]!,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add some products to your cart',
                    style: AppTextStyles.withColor(
                      AppTextStyles.bodyMedium,
                      Colors.grey[500]!,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartController.cartItems.length,
                  itemBuilder: (context, index) {
                    return _buildCardItems(
                      context,
                      cartController,
                      cartController.cartItems[index],
                    );
                  },
                ),
              ),
              _buildCartSummery(context, cartController),
            ],
          );
        },
      ),
    );
  }

  // ================= FIXED CART ITEM UI =================
  Widget _buildCardItems(
    BuildContext context,
    CartController cartController,
    CartItem cartItem,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final product = cartItem.product;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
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

      // added missing child + structure fixed
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(16),
            ),
            child: Center(
              child: product.primaryImage.startsWith('http')
                  ? Image.network(
                      product.primaryImage,
                      width: 100,
                      height: 100,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;

                        return const SizedBox(
                          width: 100,
                          height: 100,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox(
                          width: 100,
                          height: 100,
                          child: Icon(
                            Icons.image_not_supported,
                            size: 30,
                            color: Colors.grey,
                          ),
                        );
                      },
                    )
                  : Image.asset(
                      product.primaryImage,
                      width: 100,
                      height: 100,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox(
                          width: 100,
                          height: 100,
                          child: Icon(
                            Icons.image_not_supported,
                            size: 30,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: AppTextStyles.withColor(
                            AppTextStyles.bodyLarge,
                            Theme.of(context).textTheme.bodyLarge!.color!,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showDeleteConfirmationDialog(
                          context,
                          cartController,
                          cartItem,
                        ),
                        icon: Icon(
                          Icons.delete_outlined,
                          color: Colors.red[400],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      /// PRICE + DISCOUNT (STACKED)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rs${product.price}',
                            style: AppTextStyles.withColor(
                              AppTextStyles.h3,
                              Theme.of(context).primaryColor,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${product.discountPercentage}% OFF',
                              style: AppTextStyles.withColor(
                                AppTextStyles.bodySmall,
                                Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),

                      /// QUANTITY CONTROLLER
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: cartItem.quantity > 1
                                  ? () => _updateQuantity(
                                      cartItem,
                                      cartItem.quantity - 1,
                                    )
                                  : null,
                              icon: Icon(
                                Icons.remove,
                                size: 20,
                                color: cartItem.quantity > 1
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey,
                              ),
                            ),
                            Text(
                              '${cartItem.quantity}',
                              style: AppTextStyles.withColor(
                                AppTextStyles.bodyLarge,
                                Theme.of(context).primaryColor,
                              ),
                            ),
                            IconButton(
                              onPressed: cartItem.quantity < product.stock
                                  ? () => _updateQuantity(
                                      cartItem,
                                      cartItem.quantity + 1,
                                    )
                                  : null,
                              icon: Icon(
                                Icons.add,
                                size: 20,
                                color: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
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

  // ================= FIXED DELETE DIALOG =================
  void _showDeleteConfirmationDialog(
    BuildContext context,
    CartController cartController,
    CartItem cartItem,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Get.dialog(
      AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline, color: Colors.red[400], size: 32),
            const SizedBox(height: 24),
            Text(
              'Remove Item',
              style: AppTextStyles.withColor(
                AppTextStyles.h3,
                Theme.of(context).textTheme.bodyLarge!.color!,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Are you sure you want to remove ${cartItem.product.name} from your cart?',
              textAlign: TextAlign.center,
              style: AppTextStyles.withColor(
                AppTextStyles.bodyMedium,
                isDark ? Colors.grey[400]! : Colors.grey[600]!,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      cartController.removeFromCart(cartItem.id);
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[400],
                    ),
                    child: const Text('Remove'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateQuantity(CartItem cartItem, int newQuantity) async {
    final cartController = Get.find<CartController>();
    await cartController.updateQuantity(cartItem.id, newQuantity);
  }

  Widget _buildCartSummery(
    BuildContext context,
    CartController cartController,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total (${cartController.itemCount} items)',
                style: AppTextStyles.withColor(
                  AppTextStyles.bodyMedium,
                  Theme.of(context).textTheme.bodyLarge!.color!,
                ),
              ),
              Text(
                'Rs.${cartController.total.toStringAsFixed(2)}',
                style: AppTextStyles.withColor(
                  AppTextStyles.h2,
                  Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final user = FirebaseAuth.instance.currentUser;

                if (user == null) {
                  Get.snackbar('Error', 'User not logged in');
                  return;
                }

                final String userId = user.uid;

                // Calculate total amount
                double totalAmount = cartController.cartItems.fold(
                  0.0,
                  (sum, item) =>
                      sum +
                      ((item.product.price as num).toDouble() * item.quantity),
                );

                // Call Firestore service
                bool success = await OrderFirestoreService.createOrder(
                  userId: userId,
                  cartItems: cartController.cartItems, // ✅ FIXED NAME
                  totalAmount: totalAmount,
                );

                if (success) {
                  Get.snackbar('Success', 'Order placed successfully');

                  // Optional: clear cart after order
                  cartController.clearCart();

                  // Navigate to checkout / confirmation
                  Get.to(() => CheckoutScreen());
                } else {
                  Get.snackbar('Error', 'Failed to create order');
                }
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),

              child: const Text('Proceed to Checkout'),
            ),
          ),
        ],
      ),
    );
  }
}
