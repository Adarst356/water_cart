import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:water_kart/core/utils/extensions.dart';
import 'package:water_kart/core/utils/spacing.dart';
import 'package:water_kart/modules/dashboard/saved_address/data/models/save_address_model.dart';
import 'package:water_kart/modules/dashboard/saved_address/saved_address_controller.dart';

import '../../../core/services/location_service.dart';
import '../../../core/theme/theme_extensions.dart';

/// @Created by Adarsh Tiwari on 6/27/2026
/// Refactored for responsiveness and overflow prevention.

class SavedAddressesScreen extends GetView<SavedAddressController> {
  const SavedAddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool selectMode = Get.arguments?['selectMode'] ?? false;
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: context.colorScheme.surfaceContainerLowest,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: context.colorScheme.onSurface,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          selectMode ? 'Select Delivery Address' : 'Saved Addresses',
          style: context.textStyle.titleLarge?.copyWith(
            color: context.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: InkWell(
                onTap: () => _openSheet(context, existing: null),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: context.colorScheme.primary.withOpacityX(0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: context.colorScheme.shadow.withOpacityX(0.02),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_location_alt_outlined,
                          color: context.colorScheme.primary,
                          size: 22,
                        ),
                        Spacing.w8,
                        Flexible(
                          child: Text(
                            'Add New Delivery Address',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.addresses.isEmpty) {
                  return Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_off_rounded,
                            size: 80,
                            color: context.colorScheme.outlineVariant
                                .withOpacityX(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Saved Addresses',
                            style: context.textStyle.titleMedium?.copyWith(
                              color: context.colorScheme.outline,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add an address to get started',
                            style: context.textStyle.bodySmall?.copyWith(
                              color: context.colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  physics: const BouncingScrollPhysics(),
                  itemCount: controller.addresses.length,
                  itemBuilder: (_, i) {
                    final item = controller.addresses[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Obx(
                        () => _AddressCard(
                          address: item,
                          selectMode: selectMode,
                          isSelected:
                              controller.selectedAddress.value?.id == item.id,
                          themeColor:
                              context.colorScheme.surfaceContainerLowest,
                          onSelect: () {
                            controller.selectAddress(item);
                            if (selectMode) {
                              Get.back();
                            }
                          },
                          onEdit: () => _openSheet(context, existing: item),
                          onDelete: () {
                            final id = item.id;
                            if (id != null) {
                              _confirmDelete(context, id);
                            }
                          },
                          context: context,
                        ),
                      ),
                    );
                  },
                );
              }),
            ),

            if (selectMode)
              Obx(() {
                if (controller.selectedAddress.value == null) {
                  return const SizedBox.shrink();
                }
                return Container(
                  color: context.colorScheme.surfaceContainerLowest,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.colorScheme.primary,
                        foregroundColor: context.colorScheme.onPrimary,
                        elevation: 4,
                        shadowColor: context.colorScheme.primary.withOpacityX(
                          0.3,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Deliver Here',
                        style: context.textStyle.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(
              'Cancel',
              style: TextStyle(color: context.colorScheme.outline),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteAddress(id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: context.colorScheme.error,
            ),
            child: Text(
              'Delete',
              style: TextStyle(color: context.colorScheme.onError),
            ),
          ),
        ],
      ),
    );
  }

  void _openSheet(BuildContext context, {AddressModel? existing}) {
    final isEdit = existing != null;

    final houseCtrl = TextEditingController(text: existing?.houseNo ?? '');
    final areaCtrl = TextEditingController(text: existing?.area ?? '');
    final landmarkCtrl = TextEditingController(text: existing?.landmark ?? '');
    final mobileCtrl = TextEditingController(text: existing?.mobile ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? '');
    final pincodeCtrl = TextEditingController(text: existing?.pincode ?? '');

    final typeOptions = [
      (icon: Icons.home_rounded, label: 'Home'),
      (icon: Icons.work_outline_rounded, label: 'Work'),
      (icon: Icons.location_on_outlined, label: 'Other'),
    ];
    final selectedType = RxInt(
      typeOptions
          .indexWhere((t) => t.label == (existing?.type ?? 'Home'))
          .clamp(0, 2),
    );

    final isDefault = RxBool(existing?.isDefault ?? false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Obx(
        () => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: context.colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: context.colorScheme.outlineVariant.withOpacityX(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                isEdit ? 'Edit Address' : 'Add New Address',
                                style: context.textStyle.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: context.colorScheme.primary,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(sheetContext),
                              child: Icon(
                                Icons.close,
                                color: context.colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // --- Smart GPS Auto-fill Button ---
                        OutlinedButton.icon(
                          onPressed: () async {
                            Get.dialog(
                              const Center(child: CircularProgressIndicator()),
                              barrierDismissible: false,
                            );
                            await LocationService.to.initLocation(
                              forceRefresh: true,
                            );
                            Get.back();
                            final loc =
                                LocationService.to.currentLocation.value;
                            if (loc != null) {
                              houseCtrl.text = loc.name ?? '';
                              areaCtrl.text = loc.subLocality ?? '';
                              cityCtrl.text = loc.locality ?? '';
                              pincodeCtrl.text = loc.postalCode ?? '';

                              Get.snackbar(
                                'Location Found! 📍',
                                'Fields have been automatically populated.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: context.customColors.success
                                    .withOpacityX(0.9),
                                colorText: Colors.white,
                                margin: const EdgeInsets.all(16),
                              );
                            } else {
                              Get.snackbar(
                                'Error',
                                'Could not detect your precise location. Please fill manually.',
                              );
                            }
                          },
                          icon: const Icon(Icons.my_location_rounded, size: 16),
                          label: Text(
                            'AUTO-FILL FROM CURRENT LOCATION',
                            style: context.textStyle.labelSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            minimumSize: const Size(double.infinity, 48),
                            side: BorderSide(
                              color: context.colorScheme.primary,
                              width: 1.5,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        _Field(
                          label: 'Phone Number',
                          controller: mobileCtrl,
                          icon: Icons.phone_android,
                          keyboardType: TextInputType.phone,
                          context: context,
                        ),
                        const SizedBox(height: 12),
                        _Field(
                          label: 'Flat / House No. / Building',
                          controller: houseCtrl,
                          icon: Icons.home_outlined,
                          context: context,
                        ),
                        const SizedBox(height: 12),
                        _Field(
                          label: 'Area / Street / Sector',
                          controller: areaCtrl,
                          icon: Icons.location_on_outlined,
                          context: context,
                        ),
                        const SizedBox(height: 12),
                        _Field(
                          label: 'Nearby Landmark (Optional)',
                          controller: landmarkCtrl,
                          icon: Icons.navigation_outlined,
                          context: context,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _Field(
                                label: 'City',
                                controller: cityCtrl,
                                icon: Icons.location_city_outlined,
                                context: context,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _Field(
                                label: 'Pin Code',
                                controller: pincodeCtrl,
                                icon: Icons.pin_drop_outlined,
                                keyboardType: TextInputType.number,
                                context: context,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // --- Default Address Toggle ---
                        CheckboxListTile(
                          value: isDefault.value,
                          onChanged: (v) => isDefault.value = v ?? false,
                          title: Text(
                            'Set as default address',
                            style: context.textStyle.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: context.colorScheme.primary,
                          dense: true,
                        ),

                        const SizedBox(height: 16),

                        Text(
                          'Save address as',
                          style: context.textStyle.labelSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: context.colorScheme.outline,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: List.generate(typeOptions.length, (i) {
                            final opt = typeOptions[i];
                            final isSelected = selectedType.value == i;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => selectedType.value = i,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: EdgeInsets.only(
                                    right: i < typeOptions.length - 1 ? 10 : 0,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? context.colorScheme.primary
                                        : context
                                              .colorScheme
                                              .surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.transparent
                                          : context.colorScheme.outlineVariant
                                                .withOpacityX(0.5),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        opt.icon,
                                        size: 16,
                                        color: isSelected
                                            ? context.colorScheme.onPrimary
                                            : context.colorScheme.outline,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        opt.label,
                                        style: context.textStyle.labelSmall?.copyWith(
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? context.colorScheme.onPrimary
                                              : context.colorScheme.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,
                          child: SafeArea(
                            child: ElevatedButton(
                              onPressed: () {
                                if (mobileCtrl.text.trim().isEmpty ||
                                    houseCtrl.text.trim().isEmpty ||
                                    areaCtrl.text.trim().isEmpty) {
                                  Get.snackbar(
                                    'Missing Details',
                                    'Phone, House No. and Area are required',
                                    backgroundColor:
                                        context.customColors.warning,
                                    colorText: context.customColors.onWarning,
                                  );
                                  return;
                                }

                                final fullAddress =
                                    '${houseCtrl.text.trim()}, ${areaCtrl.text.trim()}'
                                            '${landmarkCtrl.text.trim().isNotEmpty ? ', ${landmarkCtrl.text.trim()}' : ''}'
                                            ', ${cityCtrl.text.trim()} ${pincodeCtrl.text.trim()}'
                                        .trim();

                                final model = AddressModel(
                                  id: existing?.id,
                                  type: typeOptions[selectedType.value].label,
                                  houseNo: houseCtrl.text.trim(),
                                  area: areaCtrl.text.trim(),
                                  landmark: landmarkCtrl.text.trim(),
                                  city: cityCtrl.text.trim(),
                                  pincode: pincodeCtrl.text.trim(),
                                  mobile: mobileCtrl.text.trim(),
                                  fullAddress: fullAddress,
                                  isDefault: isDefault.value,
                                );

                                Navigator.pop(sheetContext);
                                if (isEdit) {
                                  controller.updateAddress(model);
                                } else {
                                  controller.addAddress(model);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: context.colorScheme.primary,
                                foregroundColor: context.colorScheme.onPrimary,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                ),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(
                                isEdit ? 'UPDATE ADDRESS' : 'SAVE ADDRESS',
                                style: context.textStyle.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                  color: context.colorScheme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType keyboardType;
  final BuildContext context;

  const _Field({
    required this.label,
    required this.controller,
    required this.icon,
    this.keyboardType = TextInputType.text,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: context.colorScheme.outlineVariant.withOpacityX(0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: context.colorScheme.primary,
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: context.textStyle.labelSmall,
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final AddressModel address;
  final bool selectMode;
  final bool isSelected;
  final Color themeColor;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final BuildContext context;

  const _AddressCard({
    required this.address,
    required this.selectMode,
    required this.isSelected,
    required this.themeColor,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
    required this.context,
  });

  IconData get _icon {
    switch (address.type.toLowerCase()) {
      case 'home':
        return Icons.home_rounded;
      case 'work':
        return Icons.work_rounded;
      default:
        return Icons.location_on_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: selectMode ? onSelect : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerLowest.withAlpha(255),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected && selectMode
                ? themeColor
                : context.colorScheme.surfaceContainerLowest.withAlpha(255),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: context.colorScheme.shadow.withOpacityX(.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: themeColor.withOpacityX(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_icon, color: themeColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              address.type,
                              style: context.textStyle.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (address.isDefault)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: themeColor.withOpacityX(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'DEFAULT',
                                  style: context.textStyle.labelSmall?.copyWith(
                                    color: themeColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          address.fullAddress,
                          style: context.textStyle.bodySmall?.copyWith(
                            color: Colors.blueGrey,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.phone_rounded,
                              size: 14,
                              color: context.colorScheme.outline,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                address.mobile,
                                style: context.textStyle.bodySmall?.copyWith(
                                  color: context.colorScheme.outline,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (address.isDefault) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: context.customColors.success.withOpacityX(
                                0.1,
                              ),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'PRIMARY ADDRESS',
                              style: context.textStyle.labelSmall?.copyWith(
                                color: context.customColors.success,
                                fontSize: 8,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (selectMode)
                    Radio<bool>(
                      value: true,
                      groupValue: isSelected,
                      activeColor: themeColor,
                      onChanged: (_) => onSelect(),
                    ),
                ],
              ),
            ),

            const Divider(height: 1, thickness: 1, color: Color(0xFFF1F3F6)),

            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onEdit,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.edit_rounded,
                            size: 16,
                            color: context.colorScheme.outline,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Edit',
                            style: context.textStyle.labelSmall?.copyWith(
                              color: context.colorScheme.outline,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  height: 20,
                  width: 1,
                  color: context.colorScheme.outlineVariant.withOpacityX(0.5),
                ),
                Expanded(
                  child: InkWell(
                    onTap: onDelete,
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.delete_rounded,
                            size: 16,
                            color: context.colorScheme.error,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Delete',
                            style: context.textStyle.labelSmall?.copyWith(
                              color: context.colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
