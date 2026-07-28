import 'dart:ui';

import 'package:get/get.dart';
import 'package:water_kart/modules/dashboard/saved_address/data/models/save_address_model.dart';
import 'package:water_kart/modules/dashboard/saved_address/data/repo/address_repo.dart';

/// @Created by Adarsh Tiwari on 6/27/2026
class SavedAddressController extends GetxController {
  static SavedAddressController get to => Get.find();

  final _repo = AddressRepo();

  final RxList<AddressModel> addresses = <AddressModel>[].obs;
  final RxBool isLoading = false.obs;

  /// The address selected by user on checkout flow
  final Rx<AddressModel?> selectedAddress = Rx<AddressModel?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchAddresses();
  }

  Future<void> fetchAddresses() async {
    isLoading.value = true;
    try {
      final result = await _repo.getAddresses();
      addresses.assignAll(result);

      // Auto-select default address if none selected yet
      if (selectedAddress.value == null && result.isNotEmpty) {
        final defaultAddr = result.firstWhereOrNull((a) => a.isDefault);
        selectedAddress.value = defaultAddr ?? result.first;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load addresses: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addAddress(AddressModel address) async {
    try {
      await _repo.saveAddress(address);
      await fetchAddresses();
      Get.snackbar('Success', 'Address saved successfully',
          backgroundColor: const Color(0xFF00897B),
          colorText: const Color(0xFFFFFFFF));
    } catch (e) {
      Get.snackbar('Error', 'Failed to save address: $e');
    }
  }

  Future<void> updateAddress(AddressModel address) async {
    try {
      await _repo.updateAddress(address);
      await fetchAddresses();
      Get.snackbar('Success', 'Address updated successfully',
          backgroundColor: const Color(0xFF00897B),
          colorText: const Color(0xFFFFFFFF));
    } catch (e) {
      Get.snackbar('Error', 'Failed to update address: $e');
    }
  }

  Future<void> deleteAddress(String id) async {
    try {
      await _repo.deleteAddress(id);
      addresses.removeWhere((a) => a.id == id);
      // If deleted address was selected, reset selection
      if (selectedAddress.value?.id == id) {
        selectedAddress.value = addresses.isNotEmpty ? addresses.first : null;
      }
      Get.snackbar('Deleted', 'Address removed',
          backgroundColor: const Color(0xFFE53935),
          colorText: const Color(0xFFFFFFFF));
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete address: $e');
    }
  }

  void selectAddress(AddressModel address) {
    selectedAddress.value = address;
  }
}