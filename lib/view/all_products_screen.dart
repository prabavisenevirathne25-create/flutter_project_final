import 'package:flutter/material.dart';
import 'package:flutter_project_final/utils/app_textstyles.dart';
import 'package:flutter_project_final/view/widgets/filter_bottom_sheet.dart';
import 'package:flutter_project_final/view/widgets/product_grid.dart';
import 'package:flutter_project_final/view/widgets/search_result_screen.dart';
import 'package:get/get.dart';

class AllProductsScreen extends StatelessWidget {
  const AllProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        title: Text(
          "All Products",
          style: AppTextStyles.withColor(
            AppTextStyles.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
        actions: [
          // Search icon
          IconButton(
            icon: Icon(
              Icons.search,
              color: isDark ? Colors.white : Colors.black,
            ), // Icon
            onPressed: () {
              Get.to(() => const SearchResultsScreen(searchQuery: ''));
            },
          ), // IconButton
          // Filter icon
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: isDark ? Colors.white : Colors.black,
            ), // Icon
            onPressed: () => FilterBottomSheet.show(context),
          ), // IconButton
        ], // actions
      ), // AppBar
      body: const ProductGrid(),
    );
  }
}
