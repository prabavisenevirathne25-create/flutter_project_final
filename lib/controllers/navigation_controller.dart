import 'package:flutter_project_final/controllers/product_controller.dart';
import 'package:get/get.dart';

class NavigationController extends GetxController {
  final RxInt currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();

    //listen to changes in the current index
    ever(currentIndex, (index) {
      //reset filters when navigating to any tab other than shoppingScreen
      if (index != 1) {
        final productController = Get.find<ProductController>();
        productController.resetFilters();
      }
    });
  }

  void changeIndex(int index) {
    currentIndex.value = index;
  }
}
