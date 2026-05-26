import 'package:flutter/material.dart ';
import 'package:flutter_project_final/utils/app_textstyles.dart';
import 'package:flutter_project_final/view/widgets/category_chips.dart';
import 'package:flutter_project_final/view/widgets/filter_bottom_sheet.dart';
import 'package:flutter_project_final/view/widgets/product_grid.dart';
import 'package:flutter_project_final/view/widgets/search_result_screen.dart';
import 'package:get/get.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          "Shopping",
          style: AppTextStyles.withColor(AppTextStyles.h3,
          isDark ? Colors.white :  Colors.black,
          ),
        ),
         actions: [
          //search icon
          IconButton(
            onPressed: () {
              Get.to(() => const SearchResultsScreen(searchQuery: ''));
            },
            icon: Icon(
              Icons.search,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          //filter icon
           IconButton(
            onPressed: () => FilterBottomSheet.show(context),
            icon: Icon(
              Icons.filter_list,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
      body: const Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 16),
            child: CategoryChips(),
            ),
            Expanded(
              child: ProductGrid(),
              ),
          ],
        ),
      );
  }
}
