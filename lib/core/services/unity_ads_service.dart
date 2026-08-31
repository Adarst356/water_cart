import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

/// Centralized Unity Ads Service using official Unity Test Game IDs and Placements.
class UnityAdsService {
  UnityAdsService._();

  // Official Unity Ads Test Game IDs
  static const String _gameIdAndroid = '4701234';
  static const String _gameIdIOS = '4701235';

  static String get gameId => Platform.isAndroid ? _gameIdAndroid : _gameIdIOS;

  // Placement IDs
  static String get bannerPlacementId => Platform.isAndroid ? 'Banner_Android' : 'Banner_iOS';
  static String get interstitialPlacementId => Platform.isAndroid ? 'Interstitial_Android' : 'Interstitial_iOS';
  static String get rewardedPlacementId => Platform.isAndroid ? 'Rewarded_Android' : 'Rewarded_iOS';

  static bool _isInitialized = false;
  static bool get isInitialized => _isInitialized;

  /// Initialize Unity Ads SDK with Test Mode enabled
  static Future<void> init() async {
    if (_isInitialized) return;

    try {
      await UnityAds.init(
        gameId: gameId,
        testMode: true, // Always true for development/testing
        onComplete: () {
          _isInitialized = true;
          debugPrint('UnityAdsService: Initialization completed successfully.');
        },
        onFailed: (error, message) {
          _isInitialized = false;
          debugPrint('UnityAdsService: Initialization failed ($error): $message');
        },
      );
    } catch (e) {
      debugPrint('UnityAdsService: Init exception: $e');
    }
  }

  /// Show Interstitial Ad (Full-screen)
  static void showInterstitialAd({void Function()? onAdComplete}) {
    if (!_isInitialized) {
      debugPrint('UnityAdsService: Not initialized. Skipping interstitial.');
      onAdComplete?.call();
      return;
    }

    UnityAds.load(
      placementId: interstitialPlacementId,
      onComplete: (placementId) {
        UnityAds.showVideoAd(
          placementId: placementId,
          onComplete: (placementId) {
            debugPrint('UnityAdsService: Interstitial completed.');
            onAdComplete?.call();
          },
          onFailed: (placementId, error, message) {
            debugPrint('UnityAdsService: Interstitial failed ($error): $message');
            onAdComplete?.call();
          },
          onSkipped: (placementId) {
            debugPrint('UnityAdsService: Interstitial skipped.');
            onAdComplete?.call();
          },
        );
      },
      onFailed: (placementId, error, message) {
        debugPrint('UnityAdsService: Interstitial load failed ($error): $message');
        onAdComplete?.call();
      },
    );
  }

  /// Show Rewarded Video Ad
  static void showRewardedAd({
    required void Function() onRewardEarned,
    void Function()? onAdFailed,
  }) {
    if (!_isInitialized) {
      debugPrint('UnityAdsService: Not initialized. Skipping rewarded.');
      onAdFailed?.call();
      return;
    }

    UnityAds.load(
      placementId: rewardedPlacementId,
      onComplete: (placementId) {
        UnityAds.showVideoAd(
          placementId: placementId,
          onComplete: (placementId) {
            debugPrint('UnityAdsService: Rewarded ad completed! Awarding prize.');
            onRewardEarned();
          },
          onFailed: (placementId, error, message) {
            debugPrint('UnityAdsService: Rewarded ad failed ($error): $message');
            onAdFailed?.call();
          },
          onSkipped: (placementId) {
            debugPrint('UnityAdsService: Rewarded ad skipped by user.');
            onAdFailed?.call();
          },
        );
      },
      onFailed: (placementId, error, message) {
        debugPrint('UnityAdsService: Rewarded load failed ($error): $message');
        onAdFailed?.call();
      },
    );
  }
}
