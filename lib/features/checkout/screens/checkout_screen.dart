import 'package:flutter/material.dart';
import 'package:flutter_project_final/controllers/address_controller.dart';
import 'package:flutter_project_final/features/shipping/shipping_address_screen.dart';
import 'package:flutter_project_final/features/shipping/widgets/address_card.dart';
import 'package:flutter_project_final/utils/app_textstyles.dart';
import 'package:flutter_project_final/features/checkout/widgets/checkout_button_nav.dart';
import 'package:flutter_project_final/features/order_confirmation/screens/order_confirmation_screenn.dart';
import 'package:flutter_project_final/features/checkout/widgets/order_summary_card.dart';
import 'package:flutter_project_final/features/checkout/widgets/payment_method_card.dart';
import 'package:get/get.dart';

class CheckoutScreen extends StatelessWidget {
  CheckoutScreen({super.key});

  final AddressController controller =
      Get.find<AddressController>();
  

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back_ios,
            color:
                isDark ? Colors.white : Colors.black,
          ),
        ),
        title: Text(
          'Checkout',
          style: AppTextStyles.withColor(
            AppTextStyles.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            _buildSelectionTitle(
              context,
              'Shipping Address',
            ),

            const SizedBox(height: 16),

            GetBuilder<AddressController>(
              builder: (controller) {
                if (controller.isLoading) {
                  return const Center(
                    child:
                        CircularProgressIndicator(),
                  );
                }

                // Find default/current address
                final currentAddress = controller
                        .addresses
                        .isNotEmpty
                    ? controller.addresses.firstWhere(
                        (address) =>
                            address.isDefault,
                        orElse: () =>
                            controller.addresses
                                .first,
                      )
                    : null;

                if (currentAddress == null) {
                  return Card(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text(
                            "No address found",
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          ElevatedButton(
                            onPressed: () {
                              Get.to(
                                () =>
                                    const ShippingAddressScreen(),
                              );
                            },
                            child: const Text(
                              "Add Address",
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return AddressCard(
                  address: currentAddress,

                  onEdit: () {
                    Get.to(
                      () => const ShippingAddressScreen(),
                    );
                  },

                  onDelete: () async {
                    await controller
                        .deleteAddress(
                      currentAddress.id,
                    );
                  },

                  onSetDefault: () async {
                    await controller
                        .setDefaultAddress(
                      currentAddress.id,
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 16),

            _buildSelectionTitle(
              context,
              'Payment Method',
            ),

            const SizedBox(height: 16),

            const PaymentMethodCard(),

            const SizedBox(height: 16),

            _buildSelectionTitle(
              context,
              'Order Summary',
            ),

            const SizedBox(height: 16),

            const OrderSummaryCard(),
          ],
        ),
      ),

      bottomNavigationBar: CheckoutButtonNav(
        totalAmount: 5500.00,

        onPlaceOrder: () {
          final orderNumber =
              'Rs${DateTime.now().microsecondsSinceEpoch.toString().substring(7)}';

          Get.to(
            () => OrderConfirmationScreen(
              orderNumber: orderNumber,
              totalAmount: 5500,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSelectionTitle(
    BuildContext context,
    String title,
  ) {
    return Text(
      title,
      style: AppTextStyles.withColor(
        AppTextStyles.h3,
        Theme.of(context)
            .textTheme
            .bodyLarge!
            .color!,
      ),
    );
  }
}