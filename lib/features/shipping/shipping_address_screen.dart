import 'package:flutter_project_final/controllers/address_controller.dart';
import 'package:flutter_project_final/features/shipping/widgets/address_card.dart';
import 'package:flutter_project_final/features/shipping/model/shipping.dart';
import 'package:flutter_project_final/utils/app_textstyles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ShippingAddressScreen extends StatefulWidget {
  const ShippingAddressScreen({super.key});

  @override
  State<ShippingAddressScreen> createState() =>
      _ShippingAddressScreenState();
}

class _ShippingAddressScreenState extends State<ShippingAddressScreen> {
  final _controller = Get.find<AddressController>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back_ios,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        title: Text(
          'Shipping Address',
          style: AppTextStyles.withColor(
            AppTextStyles.h3,
            isDark ? Colors.white : Colors.black,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _showAddressBottomSheet(context),
            icon: Icon(
              Icons.add_circle_outline,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),

      body: GetBuilder<AddressController>(
        builder: (controller) {
          if (controller.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (controller.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${controller.errorMessage}',
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () => controller.loadAddresses(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (controller.addresses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'No addresses found',
                    style: AppTextStyles.bodyMedium,
                  ),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: () =>
                        _showAddressBottomSheet(context),
                    child: const Text('Add Address'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _controller.addresses.length,
            itemBuilder: (context, index) =>
                _buildAddressCard(context, index),
          );
        },
      ),
    );
  }

  Widget _buildAddressCard(
    BuildContext context,
    int index,
  ) {
    final address = _controller.addresses[index];

    return AddressCard(
      address: address,

      onEdit: () =>
          _showEditAddressBottomSheet(context, address),

      onDelete: () =>
          _showDeleteConfirmation(context, address.id),

      onSetDefault: () async {
        final success =
            await _controller.setDefaultAddress(address.id);

        if (success) {
          Get.snackbar(
            'Success',
            'Default address updated',
          );
        } else {
          Get.snackbar(
            'Error',
            'Failed to update default address',
          );
        }
      },
    );
  }

  // ================= ADD ADDRESS =================

  void _showAddressBottomSheet(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final labelController = TextEditingController();
    final fullAddressController = TextEditingController();
    final cityController = TextEditingController();
    final stateController = TextEditingController();
    final zipCodeController = TextEditingController();

    final selectedType = AddressType.home.obs;

    final isDefault =
        (_controller.addresses.isEmpty).obs;

    Get.bottomSheet(
      SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),

          decoration: BoxDecoration(
            color:
                Theme.of(context).scaffoldBackgroundColor,

            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                children: [
                  Text(
                    'Add New Address',

                    style: AppTextStyles.withColor(
                      AppTextStyles.h3,
                      Theme.of(context)
                          .textTheme
                          .bodyLarge!
                          .color!,
                    ),
                  ),

                  IconButton(
                    onPressed: () => Get.back(),

                    icon: Icon(
                      Icons.close,
                      color: isDark
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              TextField(
                controller: labelController,

                decoration: InputDecoration(
                  labelText:
                      'Label (e.g., Home, Office)',

                  prefixIcon:
                      const Icon(Icons.label_outline),

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Address Type',
                style: AppTextStyles.bodyMedium,
              ),

              const SizedBox(height: 8),

              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,

                  children: [
                    _buildAddressTypeChip(
                      context,
                      'Home',
                      AddressType.home,
                      selectedType.value,
                      () {
                        selectedType.value =
                            AddressType.home;
                      },
                    ),

                    _buildAddressTypeChip(
                      context,
                      'Office',
                      AddressType.office,
                      selectedType.value,
                      () {
                        selectedType.value =
                            AddressType.office;
                      },
                    ),

                    _buildAddressTypeChip(
                      context,
                      'Other',
                      AddressType.other,
                      selectedType.value,
                      () {
                        selectedType.value =
                            AddressType.other;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Obx(
                () => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,

                  title: const Text(
                    'Set as default address',
                  ),

                  value: isDefault.value,

                  onChanged: (value) {
                    isDefault.value =
                        value ?? false;
                  },

                  controlAffinity:
                      ListTileControlAffinity.leading,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: fullAddressController,

                decoration: InputDecoration(
                  labelText: 'Full Address',

                  prefixIcon: const Icon(
                    Icons.location_on_outlined,
                  ),

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: cityController,

                decoration: InputDecoration(
                  labelText: 'City',

                  prefixIcon: const Icon(
                    Icons.location_city_outlined,
                  ),

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: stateController,

                      decoration: InputDecoration(
                        labelText: 'State',

                        prefixIcon: const Icon(
                          Icons.map_outlined,
                        ),

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: TextField(
                      controller: zipCodeController,

                      decoration: InputDecoration(
                        labelText: 'Zip Code',

                        prefixIcon: const Icon(
                          Icons.pin_outlined,
                        ),

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,

                child: Builder(
                  builder: (_) {
                    final isLoading =
                        RxBool(false);

                    return ElevatedButton(
                      onPressed: () {
                        if (labelController
                                .text.isEmpty ||
                            fullAddressController
                                .text.isEmpty ||
                            cityController
                                .text.isEmpty ||
                            stateController
                                .text.isEmpty ||
                            zipCodeController
                                .text.isEmpty) {
                          Get.snackbar(
                            'Error',
                            'Please fill all fields',
                          );

                          return;
                        }

                        final newAddress = Address(
                          id: '',
                          lable:
                              labelController.text,
                          fullAddress:
                              fullAddressController
                                  .text,
                          city: cityController.text,
                          state:
                              stateController.text,
                          zipcode:
                              zipCodeController.text,
                          type:
                              selectedType.value,
                          isDefault:
                              isDefault.value,
                        );

                        isLoading.value = true;

                        _controller
                            .addAddress(newAddress)
                            .then((success) {
                          isLoading.value = false;

                          if (success) {
                            Get.back();

                            Get.snackbar(
                              'Success',
                              'Address added successfully',
                            );
                          } else {
                            Get.snackbar(
                              'Error',
                              'Failed to add address',
                            );
                          }
                        });
                      },

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Theme.of(context)
                                .primaryColor,

                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 16,
                        ),

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),
                      ),

                      child: Obx(
                        () => isLoading.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Save Address',

                                style:
                                    AppTextStyles
                                        .withColor(
                                  AppTextStyles
                                      .buttonMedium,
                                  Colors.white,
                                ),
                              ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),

      isScrollControlled: true,
    );
  }

  // ================= ADDRESS TYPE CHIP =================

  Widget _buildAddressTypeChip(
    BuildContext context,
    String label,
    AddressType type,
    AddressType selectedType,
    VoidCallback onTap,
  ) {
    final isSelected = type == selectedType;

    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),

        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor
              : Colors.transparent,

          borderRadius:
              BorderRadius.circular(20),

          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.grey,
          ),
        ),

        child: Text(
          label,

          style: AppTextStyles.withColor(
            AppTextStyles.bodyMedium,
            isSelected
                ? Colors.white
                : Theme.of(context)
                    .textTheme
                    .bodyLarge!
                    .color!,
          ),
        ),
      ),
    );
  }

  // ================= EDIT ADDRESS =================

  void _showEditAddressBottomSheet(
    BuildContext context,
    Address address,
  ) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final labelController =
        TextEditingController(text: address.lable);

    final fullAddressController =
        TextEditingController(
      text: address.fullAddress,
    );

    final cityController =
        TextEditingController(text: address.city);

    final stateController =
        TextEditingController(text: address.state);

    final zipCodeController =
        TextEditingController(text: address.zipcode);

    final selectedType = address.type.obs;

    final isDefault = address.isDefault.obs;

    Get.bottomSheet(
      SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),

          decoration: BoxDecoration(
            color:
                Theme.of(context).scaffoldBackgroundColor,

            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                children: [
                  Text(
                    'Edit Address',

                    style: AppTextStyles.withColor(
                      AppTextStyles.h3,
                      isDark
                          ? Colors.white
                          : Colors.black,
                    ),
                  ),

                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              TextField(
                controller: labelController,

                decoration: InputDecoration(
                  labelText:
                      'Label (e.g., Home, Office)',

                  prefixIcon:
                      const Icon(Icons.label_outline),

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Address Type',
                style: AppTextStyles.bodyMedium,
              ),

              const SizedBox(height: 8),

              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,

                  children: [
                    _buildAddressTypeChip(
                      context,
                      'Home',
                      AddressType.home,
                      selectedType.value,
                      () {
                        selectedType.value =
                            AddressType.home;
                      },
                    ),

                    _buildAddressTypeChip(
                      context,
                      'Office',
                      AddressType.office,
                      selectedType.value,
                      () {
                        selectedType.value =
                            AddressType.office;
                      },
                    ),

                    _buildAddressTypeChip(
                      context,
                      'Other',
                      AddressType.other,
                      selectedType.value,
                      () {
                        selectedType.value =
                            AddressType.other;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Obx(
                () => CheckboxListTile(
                  title: Text(
                    'Set as default address',
                    style: AppTextStyles.bodyMedium,
                  ),

                  value: isDefault.value,

                  onChanged: (value) {
                    isDefault.value =
                        value ?? false;
                  },

                  controlAffinity:
                      ListTileControlAffinity.leading,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: fullAddressController,

                decoration: InputDecoration(
                  labelText: 'Full Address',

                  prefixIcon: const Icon(
                    Icons.location_on_outlined,
                  ),

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: cityController,

                decoration: InputDecoration(
                  labelText: 'City',

                  prefixIcon: const Icon(
                    Icons.location_city_outlined,
                  ),

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: stateController,

                      decoration: InputDecoration(
                        labelText: 'State',

                        prefixIcon: const Icon(
                          Icons.map_outlined,
                        ),

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: TextField(
                      controller: zipCodeController,

                      decoration: InputDecoration(
                        labelText: 'Zip Code',

                        prefixIcon: const Icon(
                          Icons.pin_outlined,
                        ),

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,

                child: Builder(
                  builder: (_) {
                    final isLoading =
                        RxBool(false);

                    return ElevatedButton(
                      onPressed: () {
                        if (labelController
                                .text.isEmpty ||
                            fullAddressController
                                .text.isEmpty ||
                            cityController
                                .text.isEmpty ||
                            stateController
                                .text.isEmpty ||
                            zipCodeController
                                .text.isEmpty) {
                          Get.snackbar(
                            'Error',
                            'Please fill all fields',
                          );

                          return;
                        }

                        final updateAddress =
                            Address(
                          id: address.id,
                          lable:
                              labelController.text,
                          fullAddress:
                              fullAddressController
                                  .text,
                          city: cityController.text,
                          state:
                              stateController.text,
                          zipcode:
                              zipCodeController.text,
                          type:
                              selectedType.value,
                          isDefault:
                              isDefault.value,
                        );

                        isLoading.value = true;

                        _controller
                            .updateAddress(
                          updateAddress,
                        )
                            .then((success) {
                          isLoading.value = false;

                          if (success) {
                            Get.back();

                            Get.snackbar(
                              'Success',
                              'Address updated successfully',
                            );
                          } else {
                            Get.snackbar(
                              'Error',
                              'Failed to update address',
                            );
                          }
                        });
                      },

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Theme.of(context)
                                .primaryColor,

                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 16,
                        ),

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),
                      ),

                      child: Obx(
                        () => isLoading.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Update Address',

                                style:
                                    AppTextStyles
                                        .withColor(
                                  AppTextStyles
                                      .buttonMedium,
                                  Colors.white,
                                ),
                              ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      isScrollControlled: true,
    );
  }

  // ================= DELETE DIALOG =================

  void _showDeleteConfirmation(
    BuildContext context,
    String addressId,
  ) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final isLoading = RxBool(false);

    Get.dialog(
      AlertDialog(
        backgroundColor:
            Theme.of(context).scaffoldBackgroundColor,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),

        contentPadding: const EdgeInsets.all(24),

        content: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Container(
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color:
                    Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: 32,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'Delete Address',

              style: AppTextStyles.withColor(
                AppTextStyles.h3,
                Theme.of(context)
                    .textTheme
                    .bodyLarge!
                    .color!,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'Are you sure you want to delete this address?',

              textAlign: TextAlign.center,

              style: AppTextStyles.withColor(
                AppTextStyles.bodyMedium,
                isDark
                    ? Colors.grey[400]!
                    : Colors.grey[600]!,
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                    },

                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,

                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 12,
                      ),

                      elevation: 0,

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          12,
                        ),
                      ),
                    ),

                    child: Text(
                      'Cancel',

                      style:
                          AppTextStyles.withColor(
                        AppTextStyles
                            .buttonMedium,
                        Colors.white,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Obx(
                    () => ElevatedButton(
                      onPressed:
                          isLoading.value
                              ? null
                              : () {
                                  isLoading.value =
                                      true;

                                  _controller
                                      .deleteAddress(
                                    addressId,
                                  )
                                      .then(
                                    (success) {
                                      isLoading
                                          .value = false;

                                      Get.back();

                                      if (success) {
                                        Get.snackbar(
                                          'Success',
                                          'Address deleted successfully',
                                        );
                                      } else {
                                        Get.snackbar(
                                          'Error',
                                          'Failed to delete address',
                                        );
                                      }
                                    },
                                  );
                                },

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.red,

                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 12,
                        ),

                        elevation: 0,

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),
                      ),

                      child: isLoading.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child:
                                  CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Delete',

                              style:
                                  AppTextStyles
                                      .withColor(
                                AppTextStyles
                                    .buttonMedium,
                                Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      barrierColor: Colors.black54,
    );
  }

  // ================= COMMON TEXT FIELD =================

  Widget _buildTextField(
    BuildContext context,
    String label,
    IconData icon, {
    String? initialValue,
  }) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return TextFormField(
      initialValue: initialValue,

      decoration: InputDecoration(
        labelText: label,

        prefixIcon: Icon(
          icon,
          color: Theme.of(context).primaryColor,
        ),

        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(12),

          borderSide: BorderSide(
            color: isDark
                ? Colors.grey[700]!
                : Colors.grey[300]!,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(12),

          borderSide: BorderSide(
            color: isDark
                ? Colors.grey[700]!
                : Colors.grey[300]!,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(12),

          borderSide: BorderSide(
            color: Theme.of(context).primaryColor,
          ),
        ),
      ),
    );
  }
}