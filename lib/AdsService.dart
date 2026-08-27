import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:unity_levelplay_mediation/unity_levelplay_mediation.dart';

/// Handles Unity LevelPlay SDK initialization and holds App Key / Ad Unit IDs.
/// Fill in your actual keys from the Unity LevelPlay dashboard below.
class AdsService with LevelPlayInitListener {
  AdsService._();
  static final AdsService instance = AdsService._();

  // --- App Keys (from Unity dashboard > Apps, NOT the ad unit id) ---
  static const String _appKeyAndroid = '27b733a4d'; // <-- fill this
  static const String _appKeyIOS = 'YOUR_IOS_APP_KEY'; // <-- fill this

  // --- Banner Ad Unit IDs ---
  // Android id below is the one from your dashboard screenshot.
  static const String bannerAdUnitIdAndroid = '3bownqleb1691yt8';
  static const String bannerAdUnitIdIOS = 'YOUR_IOS_BANNER_AD_UNIT_ID'; // <-- fill this

  String get appKey =>
      Platform.isAndroid ? _appKeyAndroid : Platform.isIOS ? _appKeyIOS
          : throw Exception('Unsupported platform for App Key');

  String get bannerAdUnitId =>
      Platform.isAndroid ? bannerAdUnitIdAndroid : Platform.isIOS ? bannerAdUnitIdIOS
          : throw Exception('Unsupported platform for Banner Ad Unit ID');

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  final Completer<bool> _initCompleter = Completer<bool>();
  Future<bool> get onInitialized => _initCompleter.future;

  /// Call once, early in app startup (see main.dart).
  Future<void> init() async {
    if (_isInitialized) return;

    try {
      debugPrint('LevelPlay starting init...');
      // Optional: enable debug logs while developing.
      await LevelPlay.setAdaptersDebug(true);
      
      // Removed validateIntegration for production, can keep for debug
      // await LevelPlay.validateIntegration();

      final initRequest = LevelPlayInitRequest.builder(appKey).build();
      await LevelPlay.init(initRequest: initRequest, initListener: this);
    } catch (e) {
      debugPrint('LevelPlay init error: $e');
      if (!_initCompleter.isCompleted) _initCompleter.complete(false);
    }
  }

  @override
  void onInitSuccess(LevelPlayConfiguration configuration) {
    _isInitialized = true;
    debugPrint('LevelPlay init success: $configuration');
    if (!_initCompleter.isCompleted) _initCompleter.complete(true);
  }

  @override
  void onInitFailed(LevelPlayInitError error) {
    debugPrint('LevelPlay init failed: $error');
    if (!_initCompleter.isCompleted) _initCompleter.complete(false);
  }
}
