import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter_project_final/controllers/auth_controller.dart';
import 'package:flutter_project_final/services/confirmed_firestore_service.dart';

class ConfirmController extends GetxController {
  final ConfirmedFirestoreService _confirmedService =
      ConfirmedFirestoreService();

  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  /// SAFE USER ID
  String? get _userId {
    if (!Get.isRegistered<AuthController>()) return null;

    final authController = Get.find<AuthController>();
    final user = authController.user;

    return user?.uid;
  }

  /// PLACE ORDER
  Future<bool> placeOrder({
    required double totalAmount,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      isLoading.value = true;
      hasError.value = false;

      final userId = _userId;

      if (userId == null) {
        Get.snackbar(
          "Login Required",
          "Please sign in first",
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      if (items.isEmpty) {
        Get.snackbar(
          "Cart Empty",
          "Please add items before placing order",
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      final orderId = "ORD_${DateTime.now().millisecondsSinceEpoch}";

      await _confirmedService.saveConfirmedOrder(
        orderId: orderId,
        userId: userId,
        totalAmount: totalAmount,
        items: items,
      );

      Get.snackbar(
        "Success",
        "Order placed successfully",
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();

      Get.snackbar(
        "Error",
        "Failed to place order",
        snackPosition: SnackPosition.BOTTOM,
      );

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// UPDATE STATUS
  Future<void> updateStatus({
    required String orderId,
    required String status,
  }) async {
    try {
      await _confirmedService.updateOrderStatus(
        orderId: orderId,
        status: status,
      );

      Get.snackbar("Updated", "Order status updated");
    } catch (e) {
      Get.snackbar("Error", "Status update failed");
    }
  }

  /// STREAM ORDERS
  Stream<QuerySnapshot<Map<String, dynamic>>>? getUserOrdersStream() {
    final userId = _userId;
    if (userId == null) return null;

    return _confirmedService.getUserOrders(userId);
  }

  /// REFRESH UI
  void refreshOrder() {
    update();
  }
}