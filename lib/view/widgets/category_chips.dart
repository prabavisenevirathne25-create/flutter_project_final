import 'package:flutter/material.dart';
import 'package:flutter_project_final/controllers/category_controller.dart';
import 'package:flutter_project_final/controllers/product_controller.dart';
import 'package:get/get.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();
    final categoryController = Get.find<CategoryController>();

    final primaryColor = Theme.of(context).primaryColor;
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      final categories =
          categoryController.getCategoriesWithFallback();

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),

        child: Row(
          children: categories.map((category) {
            final isSelected =
                productController.selectedCategory ==
                    category;

            return GestureDetector(
              onTap: () {
                productController.filterByCategory(
                  category,
                );
              },

              child: AnimatedContainer(
                duration: const Duration(
                  milliseconds: 250,
                ),

                curve: Curves.easeInOut,

                margin: const EdgeInsets.only(right: 10),

                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),

                decoration: BoxDecoration(
                  color: isSelected
                      ? primaryColor
                      : (isDark
                          ? Colors.grey[850]
                          : Colors.white),

                  borderRadius: BorderRadius.circular(14),

                  border: Border.all(
                    color: isSelected
                        ? primaryColor
                        : Colors.grey.shade300,
                  ),

                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: primaryColor
                                .withOpacity(0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [],
                ),

                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : Colors.grey,

                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}