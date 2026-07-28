import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:water_kart/modules/dashboard/saved_address/data/models/save_address_model.dart';
import 'package:water_kart/modules/dashboard/saved_address/saved_address_controller.dart';

/// @Created by Adarsh Tiwari on 6/27/2026
class SavedAddressesScreen extends GetView<SavedAddressController> {
  final bool selectMode;
  final VoidCallback? onAddressSelected;

  const SavedAddressesScreen({
    super.key,
    this.selectMode = false,
    this.onAddressSelected,
  });

  static const Color _teal = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: const BackButton(color: Colors.black),
        title: Text(
          selectMode ? 'Select Delivery Address' : 'Saved Addresses',
          style: const TextStyle(color: _teal, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: InkWell(
              onTap: () => _openSheet(context, existing: null),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _teal.withOpacity(0.35)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_location_alt_outlined, color: _teal, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Add New Delivery Address',
                      style: TextStyle(
                        color: _teal,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_off_outlined,
                          size: 64, color: Colors.grey.shade300),
                      const SizedBox(height: 12),
                      const Text('No Saved Addresses',
                          style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                              fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      const Text('Add an address to get started',
                          style: TextStyle(fontSize: 13, color: Colors.black38)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: controller.addresses.length,
                itemBuilder: (_, i) {
                  final item = controller.addresses[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Obx(
                          () => _AddressCard(
                        address: item,
                        selectMode: selectMode,
                        isSelected: controller.selectedAddress.value?.id == item.id,
                        themeColor: _teal,
                        onSelect: () {
                          controller.selectAddress(item);
                          if (selectMode) {
                            onAddressSelected?.call();
                            Get.back();
                          }
                        },
                        onEdit: () => _openSheet(context, existing: item),
                        onDelete: () => _confirmDelete(context, item.id!),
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
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      onAddressSelected?.call();
                      Get.back();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _teal,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text(
                      'Deliver Here',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
              onPressed: Get.back,
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteAddress(id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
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

    // ✅ showModalBottomSheet use karo — Get.bottomSheet ki jagah
    // isScrollControlled: true + resizeToAvoidBottomInset: true
    // yahi fix hai keyboard ke andar jaane ka
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,       // ✅ full height allow karta hai
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Obx(
            () => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom, // ✅ keyboard height
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // ✅ sirf content jitni height
              children: [
                // Drag handle
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),

                // ✅ Scrollable content — keyboard aane par scroll ho jata hai
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                isEdit ? 'Edit Address' : 'Add New Address',
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: _teal),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(sheetContext),
                              child: const Icon(Icons.close, color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Fill in your delivery details for accurate delivery.',
                          style: TextStyle(fontSize: 13, color: Colors.black45),
                        ),
                        const SizedBox(height: 20),

                        _Field(
                          label: 'Phone Number',
                          controller: mobileCtrl,
                          icon: Icons.phone_android,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        _Field(
                          label: 'Room / Flat / House No.',
                          controller: houseCtrl,
                          icon: Icons.home_outlined,
                        ),
                        const SizedBox(height: 12),
                        _Field(
                          label: 'Area / Street / Locality',
                          controller: areaCtrl,
                          icon: Icons.location_on_outlined,
                        ),
                        const SizedBox(height: 12),
                        _Field(
                          label: 'Nearby Landmark (Optional)',
                          controller: landmarkCtrl,
                          icon: Icons.navigation_outlined,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _Field(
                                label: 'City',
                                controller: cityCtrl,
                                icon: Icons.location_city_outlined,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _Field(
                                label: 'Pin Code',
                                controller: pincodeCtrl,
                                icon: Icons.pin_drop_outlined,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Save address as
                        const Text(
                          'Save address as',
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                        const SizedBox(height: 8),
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
                                      right: i < typeOptions.length - 1 ? 10 : 0),
                                  padding: const EdgeInsets.symmetric(vertical: 13),
                                  decoration: BoxDecoration(
                                    color: isSelected ? _teal : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected ? _teal : Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(opt.icon,
                                          size: 16,
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.grey.shade600),
                                      const SizedBox(width: 6),
                                      Text(
                                        opt.label,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 24),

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
                                    backgroundColor: Colors.orange,
                                    colorText: Colors.white,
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
                                  isDefault: existing?.isDefault ?? false,
                                );
                            
                                Navigator.pop(sheetContext);
                                if (isEdit) {
                                  controller.updateAddress(model);
                                } else {
                                  controller.addAddress(model);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _teal,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                              ),
                              child: Text(
                                isEdit ? 'Update Address' : 'Save Address',
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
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

// ── Reusable field ──────────────────────────────────────────────────────────
class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType keyboardType;

  const _Field({
    required this.label,
    required this.controller,
    required this.icon,
    this.keyboardType = TextInputType.text,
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
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00897B), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        labelStyle: const TextStyle(fontSize: 13),
      ),
    );
  }
}

// ── Address Card ────────────────────────────────────────────────────────────
class _AddressCard extends StatelessWidget {
  final AddressModel address;
  final bool selectMode;
  final bool isSelected;
  final Color themeColor;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AddressCard({
    required this.address,
    required this.selectMode,
    required this.isSelected,
    required this.themeColor,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  IconData get _icon {
    switch (address.type.toLowerCase()) {
      case 'home':
        return Icons.home_outlined;
      case 'work':
        return Icons.work_outline;
      default:
        return Icons.location_on_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: selectMode ? onSelect : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected && selectMode ? themeColor : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.04),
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
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: themeColor.withOpacity(0.1),
                    child: Icon(_icon, color: themeColor, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              address.type,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            if (address.isDefault) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: themeColor.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'DEFAULT',
                                  style: TextStyle(
                                    color: themeColor,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          address.fullAddress,
                          style: const TextStyle(
                              color: Colors.black54, fontSize: 13, height: 1.4),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.phone_outlined,
                                size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              address.mobile,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 13),
                            ),
                          ],
                        ),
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
                        bottomLeft: Radius.circular(18)),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.edit_outlined,
                              size: 16, color: Colors.blueGrey),
                          SizedBox(width: 6),
                          Text('Edit',
                              style: TextStyle(
                                  color: Colors.blueGrey,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(height: 20, width: 1, color: Colors.grey.shade200),
                Expanded(
                  child: InkWell(
                    onTap: onDelete,
                    borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(18)),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.delete_outline,
                              size: 16, color: Colors.redAccent),
                          SizedBox(width: 6),
                          Text('Delete',
                              style: TextStyle(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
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