import 'package:flutter/material.dart';
import 'package:flutter_project_final/controllers/product_controller.dart';
import 'package:flutter_project_final/view/product_details_screen.dart';
import 'package:flutter_project_final/view/widgets/product_card.dart';
import 'package:get/get.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();

    return Obx(() {
      // Loading state
      if (productController.isLoading) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      // Error state
      if (productController.hasError) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.grey,
              ),

              const SizedBox(height: 16),

              Text(
                productController.errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () {
                  productController.loadProducts();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      final displayProducts = productController.filteredProducts;

      // Empty state
      if (displayProducts.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                size: 64,
                color: Colors.grey,
              ),

              const SizedBox(height: 16),

              const Text(
                'No products available',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () {
                  productController.clearFilters();
                },
                child: const Text('Show All'),
              ),
            ],
          ),
        );
      }

      // Product Grid
      return GridView.builder(
        padding: const EdgeInsets.all(16),

        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.58,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),

        itemCount: displayProducts.length,

        itemBuilder: (context, index) {
          final product = displayProducts[index];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ProductDetailsScreen(product: product),
                ),
              );
            },

            child: ProductCard(product: product),
          );
        },
      );
    });
  }
}