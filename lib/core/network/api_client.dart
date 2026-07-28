
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/user_model.dart';
import '../../modules/dashboard/data/model/product_list_model.dart';
import '../../modules/dashboard/saved_address/data/models/save_address_model.dart';
import '../utils/printer.dart';

class ApiClient extends GetxService with SupabasePrinter {

  static ApiClient get to => Get.find();
  final supabase = Supabase.instance.client;
  Future<UserData?> login({
    required String email,
    required String password,
  }) async {
    try {
      printRequest(
        method: "POST",
        endpoint: "auth.signInWithPassword",
        body: {
          "email": email,
          "password": "***hidden***",
        },
      );

      final authResponse = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      printResponse({
        "user": authResponse.user?.toJson(),
        "session": authResponse.session?.toJson(),
      });

      final authUser = authResponse.user;
      if (authUser == null) return null;

      final response = await supabase
          .from('users')
          .select()
          .eq('id', authUser.id)
          .single();

      print("DB RESPONSE => $response");

      printResponse(response);

      return UserData.fromJson(response);
    } catch (e) {
      printError(e);
      rethrow;
    }
  }

  Future<UserData> signUp({
    required String name,
    required String mobile,
    required String email,
    required String password,
  }) async {
    try {
      printRequest(
        method: "POST",
        endpoint: "auth.signUp",
        body: {
          "name": name,
          "mobile": mobile,
          "email": email,
          "password": "***hidden***",
        },
      );

      final authResponse = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      printResponse(authResponse.user?.toJson());

      final user = authResponse.user;

      if (user == null) {
        throw Exception('Signup failed');
      }

      final response = await supabase
          .from('users')
          .insert({
        'id': user.id,
        'name': name,
        'mobile': mobile,
        'email': email,
      })
          .select()
          .single();

      printResponse(response);

      return UserData.fromJson(response);
    } catch (e) {
      printError(e);
      rethrow;
    }
  }


  Future<List<SupplierModel>> getSuppliers() async {
    try {
      printRequest(
        method: "GET",
        endpoint: "suppliers?is_active=true",
      );

      final response = await supabase
          .from('suppliers')
          .select()
          .eq('is_active', true)
          .order('id');

      printResponse(response);

      return (response as List)
          .map((e) => SupplierModel.fromJson(e))
          .toList();
    } catch (e) {
      printError(e);
      rethrow;
    }
  }


  Future<SupplierModel> getSupplierDetails(int id) async {
    printRequest(
      method: 'GET',
      endpoint: 'suppliers?id=$id',
    );

    final response = await supabase
        .from('suppliers')
        .select()
        .eq('id', id)
        .single();

    printResponse(response);

    return SupplierModel.fromJson(response);
  }
  Future<void> addToCart({
    required int supplierId,
    required String title,
    required String subtitle,
    required double price,
    required int quantity,
  }) async {
    await supabase.from('carts').insert({
      'user_id': 'demo_user', // later replace with auth id
      'supplier_id': supplierId,
      'title': title,
      'subtitle': subtitle,
      'price': price,
      'quantity': quantity,
    });
  }
  Future<void> saveAddress(AddressModel address) async {
    final data = address.toInsertJson();         // ✅ house_no, full_address etc.
    data["user_id"] = supabase.auth.currentUser!.id;

    await supabase
        .from("addresses")
        .insert(data);
  }

  Future<List<AddressModel>> getAddresses() async {
    final response = await supabase
        .from("addresses")
        .select()
        .eq("user_id", supabase.auth.currentUser!.id)
        .order("created_at", ascending: false);

    return response
        .map<AddressModel>((e) => AddressModel.fromJson(e))
        .toList();
  }

  Future<void> updateAddress(AddressModel address) async {
    await supabase
        .from("addresses")
        .update(address.toUpdateJson())          // ✅ correct column names
        .eq("id", address.id!)
        .eq("user_id", supabase.auth.currentUser!.id); // safety
  }

  Future<void> deleteAddress(String id) async {
    await supabase
        .from("addresses")
        .delete()
        .eq("id", id)
        .eq("user_id", supabase.auth.currentUser!.id); // safety
  }

}
























