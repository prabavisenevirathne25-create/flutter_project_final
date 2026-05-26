import 'package:flutter/material.dart';
import 'package:flutter_project_final/controllers/cart_controller.dart';
import 'package:flutter_project_final/utils/app_textstyles.dart';
import 'package:get/get.dart';

class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cartController = Get.find<CartController>();

    const double shipping = 500.0;
    const double tax = 0.0;

    double subtotal = cartController.total;
    double total = subtotal + shipping + tax;

    return Container(
      padding: const EdgeInsets.all(16),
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

      child: Column(
        children: [
          _buildSummaryRow(
            context,
            'Subtotal',
            'Rs.${subtotal.toStringAsFixed(2)}',
          ),

          const SizedBox(height: 8),

          _buildSummaryRow(
            context,
            'Shipping',
            'Rs.${shipping.toStringAsFixed(2)}',
          ),

          const SizedBox(height: 8),

          _buildSummaryRow(context, 'Tax', 'Rs.${tax.toStringAsFixed(2)}'),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),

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
                'Rs.${total.toStringAsFixed(2)}',
                style: AppTextStyles.withColor(
                  AppTextStyles.h2,
                  Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTextStyles.withColor(
            AppTextStyles.bodyLarge,
            Theme.of(context).textTheme.bodyLarge!.color!,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.withColor(
            AppTextStyles.bodyLarge,
            Theme.of(context).textTheme.bodyLarge!.color!,
          ),
        ),
      ],
    );
  }
}
