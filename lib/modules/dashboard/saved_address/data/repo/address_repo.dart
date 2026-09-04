import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../../core/managers/network_manager.dart';
import '../models/save_address_model.dart';

class AddressRepo {
  final _db = Supabase.instance.client;

  String get _userId {
    final id = _db.auth.currentUser?.id;
    if (id == null) {
      throw Exception("User Session Expired. Please login again.");
    }
    return id;
  }

  /// Common network check
  Future<void> _checkInternet() async {
    final hasInternet = await isNetworkAvailable();

    if (!hasInternet) {
      throw Exception("No Internet Connection");
    }
  }

  /// Fetch all addresses
  Future<List<AddressModel>> getAddresses() async {
    await _checkInternet();

    final res = await _db
        .from('addresses')
        .select()
        .eq('user_id', _userId)
        .order('created_at', ascending: false);

    return (res as List)
        .map((e) => AddressModel.fromJson(e))
        .toList();
  }

  /// Save address
  Future<void> saveAddress(AddressModel address) async {
    await _checkInternet();

    await _db.from('addresses').insert({
      ...address.toInsertJson(),
      'user_id': _userId,
    });
  }

  /// Update address
  Future<void> updateAddress(AddressModel address) async {
    await _checkInternet();

    final addressId = address.id;
    if (addressId == null) {
      throw Exception("Cannot update address without an ID");
    }

    await _db
        .from('addresses')
        .update(address.toUpdateJson())
        .eq('id', addressId)
        .eq('user_id', _userId);
  }

  /// Delete address
  Future<void> deleteAddress(String id) async {
    await _checkInternet();

    await _db
        .from('addresses')
        .delete()
        .eq('id', id)
        .eq('user_id', _userId);
  }

  /// Set default address
  Future<void> setDefault(String id) async {
    await _checkInternet();

    await _db
        .from('addresses')
        .update({'is_default': false})
        .eq('user_id', _userId);

    await _db
        .from('addresses')
        .update({'is_default': true})
        .eq('id', id)
        .eq('user_id', _userId);
  }
}