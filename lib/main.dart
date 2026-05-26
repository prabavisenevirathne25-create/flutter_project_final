import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_project_final/controllers/address_controller.dart';
import 'package:flutter_project_final/controllers/auth_controller.dart';
import 'package:flutter_project_final/controllers/cart_controller.dart';
import 'package:flutter_project_final/controllers/navigation_controller.dart';
import 'package:flutter_project_final/controllers/order_confirmation_controller.dart';
import 'package:flutter_project_final/controllers/product_controller.dart';
import 'package:flutter_project_final/controllers/category_controller.dart';
import 'package:flutter_project_final/controllers/wishlist_controller.dart';
import 'package:flutter_project_final/firebase_options.dart';
import 'package:flutter_project_final/utils/firestore_data_sender.dart';
import 'package:flutter_project_final/view/first_screen.dart';
import 'package:flutter_project_final/utils/app_themestyles.dart';
import 'package:get_storage/get_storage.dart';
import 'package:get/get.dart';
import 'package:flutter_project_final/controllers/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GetStorage.init();

  Get.put(ThemeController());
  Get.put(AuthController());
  Get.put(NavigationController());
  Get.put(ProductController());
  Get.put(CategoryController());
  Get.put(WishlistController());
  Get.put(CartController());
  Get.put(AddressController());
  Get.put((ConfirmController));

  

  await FirestoreDataSeeder.seedAllData();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Fashion Store',

          // 1. You MUST provide both light and dark themes
          theme: AppThemes.light,
          darkTheme: AppThemes.dark,

          // 2. This now updates whenever themeController.update() is called
          themeMode: themeController.theme,

          defaultTransition: Transition.fade,
          home: const FirstScreen(),
        );
      },
    );
  }
}
