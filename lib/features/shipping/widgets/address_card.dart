import 'package:flutter/material.dart';
import 'package:flutter_project_final/features/shipping/model/shipping.dart';
import 'package:flutter_project_final/utils/app_textstyles.dart';

class AddressCard extends StatelessWidget {
  final Address address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onSetDefault;

  const AddressCard({
    super.key,
    required this.address,
    required this.onEdit,
    required this.onDelete,
    this.onSetDefault,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor =
        isDark ? Colors.grey[400]! : Colors.grey[600]!;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TOP ROW (ICON + DETAILS)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .primaryColor
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.location_on,
                  color: Theme.of(context).primaryColor,
                ),
              ),

              const SizedBox(width: 12),

              /// ADDRESS DETAILS
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// LABEL + DEFAULT TAG
                    Row(
                      children: [
                        Text(
                          address.lable, // (consider renaming to label)
                          style: AppTextStyles.withColor(
                            AppTextStyles.h3,
                            Theme.of(context)
                                .textTheme
                                .bodyLarge!
                                .color!,
                          ),
                        ),

                        if (address.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .primaryColor
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              "Default",
                              style: AppTextStyles.withColor(
                                AppTextStyles.bodySmall,
                                Theme.of(context).primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 6),

                    /// FULL ADDRESS (AUTO DISPLAY)
                    Text(
                      address.fullAddress,
                      style: AppTextStyles.withColor(
                        AppTextStyles.bodyMedium,
                        textColor,
                      ),
                    ),

                    const SizedBox(height: 4),

                    /// CITY + STATE + ZIP
                    Text(
                      "${address.city}, ${address.state} ${address.zipcode}",
                      style: AppTextStyles.withColor(
                        AppTextStyles.bodySmall,
                        textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(height: 1),

          /// ACTION ROW
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onEdit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Edit",
                          style: AppTextStyles.withColor(
                            AppTextStyles.buttonMedium,
                            Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Container(width: 1, height: 24, color: Colors.grey.shade300),

              Expanded(
                child: InkWell(
                  onTap: onDelete,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: Colors.red,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Delete",
                          style: AppTextStyles.withColor(
                            AppTextStyles.buttonMedium,
                            Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              if (!address.isDefault && onSetDefault != null) ...[
                Container(
                  width: 1,
                  height: 24,
                  color: Colors.grey.shade300,
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onSetDefault,
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text("Set Default"),
                    style: TextButton.styleFrom(
                      foregroundColor:
                          Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}