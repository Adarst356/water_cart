# Implementation Plan - Secure "Remember Password" Feature

This plan outlines the implementation of a secure "Remember Password" feature that links stored passwords to their respective email addresses using hardware-backed encryption.

## User Review Required

> [!CAUTION]
> This implementation will use `flutter_secure_storage`, which stores sensitive data in the device's Keychain (iOS) and Keystore (Android). This is significantly more secure than standard local storage.

## Proposed Changes

### 1. Project Configuration

#### [MODIFY] [pubspec.yaml](file:///D:/Adarsh/water_cart/pubspec.yaml)
- Add `flutter_secure_storage: ^9.2.2` to the dependencies section.

### 2. Secure Storage Orchestration

#### [MODIFY] [storage_manager.dart](file:///D:/Adarsh/water_cart/lib/core/managers/storage_manager.dart)
- Initialize a `FlutterSecureStorage` instance with `AndroidOptions(encryptedSharedPreferences: true)`.
- Add `savePassword(String email, String password)`: Encrypts and stores the password using a key derived from the email.
- Add `getPassword(String email)`: Retrieves and decrypts the password for a specific account.
- Add `deletePassword(String email)`: Removes the password for a specific account.

### 3. Login Flow Integration

#### [MODIFY] [login_controller.dart](file:///D:/Adarsh/water_cart/lib/modules/auth/login/login_controller.dart)
- **Successful Login**: Call `StorageManager.savePassword(email, password)` after the API returns success.
- **Email Selection**: Update `selectEmail(String email)` to:
    1. Fill the email field.
    2. Fetch the linked password from `StorageManager.getPassword(email)`.
    3. If found, populate the password field.
- **Email Removal**: Update `removeEmail(String email)` to also call `StorageManager.deletePassword(email)`.

---

## Verification Plan

### Manual Verification
1. **Initial Setup**: Log in successfully for the first time.
2. **Logout & Recall**: Log out and go back to the login screen.
3. **Suggestion Selection**: Tap the email field and select your recently used email.
    - **Expected**: Both the Email AND Password fields should be automatically filled.
4. **Multiple Accounts**: Log in with a second account.
    - **Expected**: Suggestions should show both. Selecting either should fill its respective password.
5. **Security Check**: Verify that passwords are NOT stored in the `GetStorage` plain-text file.
6. **Deletion**: Remove an email from suggestions.
    - **Expected**: The linked password should also be wiped from secure storage.
7. **Dark Mode**: Ensure no UI regressions in the suggestions dropdown.
