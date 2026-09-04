import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/models/user_model.dart';

class StorageManager {
  StorageManager._();

  static GetStorage get storage => Get.find();

  static Future<void> init() async {
    await GetStorage.init();
    Get.lazyPut(() => GetStorage());
  }

  static void saveString(String key, String value) {
    storage.write(key, value);
  }

  static String? getString(String key) {
    return storage.read(key);
  }

  static void saveBool(String key, bool value) {
    storage.write(key, value);
  }

  static bool? getBool(String key) {
    return storage.read(key);
  }

  static Future<void> saveUserData(UserData data) async {
    return storage.write('userData', data.toJson());
  }

  static void removeUserData() {
    storage.remove('userData');
  }

  static UserData? loadLoginUserData() {
    if (!storage.hasData('userData') || storage.read('userData') == null) {
      return null;
    }
    return UserData.fromJson(storage.read('userData') ?? {});
  }

  static const onboardingDone = 'onboarding_done';
  static const savedEmailsKey = 'saved_emails';
  static const themeModeKey = 'theme_mode';

  static String getThemeMode() {
    return storage.read(themeModeKey) ?? 'system';
  }

  static void setThemeMode(String mode) {
    storage.write(themeModeKey, mode);
  }

  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static List<String> getSavedEmails() {
    final List<dynamic>? emails = storage.read(savedEmailsKey);
    return emails?.map((e) => e.toString()).toList() ?? [];
  }

  static Future<void> saveEmail(String email) async {
    if (email.isEmpty) return;
    
    final List<String> emails = getSavedEmails();
    // Remove if already exists to move it to the top
    emails.remove(email);
    emails.insert(0, email);
    
    // Limit to last 5 unique emails
    final limitedEmails = emails.take(5).toList();
    return storage.write(savedEmailsKey, limitedEmails);
  }

  static Future<void> removeSavedEmail(String email) async {
    final List<String> emails = getSavedEmails();
    emails.remove(email);
    await deletePassword(email); // Also wipe password
    return storage.write(savedEmailsKey, emails);
  }

  // --- Secure Password Storage ---

  static Future<void> savePassword(String email, String password) async {
    final key = 'pw_$email';
    await _secureStorage.write(key: key, value: password);
  }

  static Future<String?> getPassword(String email) async {
    final key = 'pw_$email';
    return await _secureStorage.read(key: key);
  }

  static Future<void> deletePassword(String email) async {
    final key = 'pw_$email';
    await _secureStorage.delete(key: key);
  }
}
