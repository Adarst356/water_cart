import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Centralized Production-Ready AdMob Service with Preloading & Fail-Safe Fallbacks.
class AdMobService {
  AdMobService._();

  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/1033173712';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  static String get rewardedAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/5224354917';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  static String get nativeAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/2247696110';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/3986624511';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  static InterstitialAd? _preloadedInterstitialAd;
  static RewardedAd? _preloadedRewardedAd;
  static bool _isInterstitialLoading = false;
  static bool _isRewardedLoading = false;

  static Future<void> init() async {
    await MobileAds.instance.initialize();
    // Preload full-screen ads for instant display when triggered
    preloadInterstitialAd();
    preloadRewardedAd();
    loadAppOpenAd();
  }

  // --- Interstitial Preloading & Display ---
  static void preloadInterstitialAd() {
    if (_preloadedInterstitialAd != null || _isInterstitialLoading) return;
    _isInterstitialLoading = true;

    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _preloadedInterstitialAd = ad;
          _isInterstitialLoading = false;
          debugPrint('AdMobService: Interstitial preloaded successfully.');
        },
        onAdFailedToLoad: (error) {
          _preloadedInterstitialAd = null;
          _isInterstitialLoading = false;
          debugPrint('AdMobService: Interstitial preload failed: $error');
        },
      ),
    );
  }

  static void showInterstitialAd({void Function()? onAdDismissed}) {
    if (_preloadedInterstitialAd != null) {
      final ad = _preloadedInterstitialAd!;
      _preloadedInterstitialAd = null;

      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          preloadInterstitialAd(); // Preload next
          onAdDismissed?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          preloadInterstitialAd();
          onAdDismissed?.call();
        },
      );
      ad.show();
    } else {
      // Fallback: Load and show on-the-fly or bypass immediately on error
      debugPrint('AdMobService: Interstitial not preloaded. Loading on demand...');
      InterstitialAd.load(
        adUnitId: interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                preloadInterstitialAd();
                onAdDismissed?.call();
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                ad.dispose();
                preloadInterstitialAd();
                onAdDismissed?.call();
              },
            );
            ad.show();
          },
          onAdFailedToLoad: (error) {
            debugPrint('AdMobService: On-demand Interstitial load failed: $error');
            preloadInterstitialAd();
            onAdDismissed?.call(); // Unblock user flow
          },
        ),
      );
    }
  }

  // --- Rewarded Preloading & Display ---
  static void preloadRewardedAd() {
    if (_preloadedRewardedAd != null || _isRewardedLoading) return;
    _isRewardedLoading = true;

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _preloadedRewardedAd = ad;
          _isRewardedLoading = false;
          debugPrint('AdMobService: Rewarded ad preloaded successfully.');
        },
        onAdFailedToLoad: (error) {
          _preloadedRewardedAd = null;
          _isRewardedLoading = false;
          debugPrint('AdMobService: Rewarded ad preload failed: $error');
        },
      ),
    );
  }

  static void showRewardedAd({
    required void Function(RewardItem reward) onUserEarnedReward,
    void Function()? onAdFailed,
  }) {
    if (_preloadedRewardedAd != null) {
      final ad = _preloadedRewardedAd!;
      _preloadedRewardedAd = null;

      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          preloadRewardedAd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          preloadRewardedAd();
          onAdFailed?.call();
        },
      );

      ad.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          onUserEarnedReward(reward);
        },
      );
    } else {
      debugPrint('AdMobService: Rewarded ad not preloaded. Loading on demand...');
      RewardedAd.load(
        adUnitId: rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                preloadRewardedAd();
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                ad.dispose();
                preloadRewardedAd();
                onAdFailed?.call();
              },
            );

            ad.show(
              onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
                onUserEarnedReward(reward);
              },
            );
          },
          onAdFailedToLoad: (error) {
            debugPrint('AdMobService: On-demand Rewarded load failed: $error');
            preloadRewardedAd();
            onAdFailed?.call();
          },
        ),
      );
    }
  }

  // --- Rewarded Interstitial Ad ---
  static void showRewardedInterstitialAd({
    required void Function(RewardItem reward) onUserEarnedReward,
    void Function()? onAdFailed,
  }) {
    RewardedInterstitialAd.load(
      adUnitId: Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/5354046379'
          : 'ca-app-pub-3940256099942544/6978759866',
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              onAdFailed?.call();
            },
          );
          ad.show(onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
            onUserEarnedReward(reward);
          });
        },
        onAdFailedToLoad: (error) {
          debugPrint('RewardedInterstitialAd failed to load: $error');
          onAdFailed?.call();
        },
      ),
    );
  }

  // --- Native Ad Factory ---
  static NativeAd createNativeAd({
    required void Function(Ad ad) onAdLoaded,
    required void Function(Ad ad, LoadAdError error) onAdFailedToLoad,
  }) {
    return NativeAd(
      adUnitId: nativeAdUnitId,
      factoryId: 'adFactoryExample',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onAdFailedToLoad(ad, error);
        },
      ),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: Colors.transparent,
        cornerRadius: 16.0,
      ),
    )..load();
  }

  // --- Banner Ad Factory ---
  static BannerAd createBannerAd({
    required void Function(Ad ad) onAdLoaded,
    required void Function(Ad ad, LoadAdError error) onAdFailedToLoad,
  }) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onAdFailedToLoad(ad, error);
        },
      ),
    )..load();
  }

  // --- App Open Ad Logic ---
  static AppOpenAd? _appOpenAd;
  static bool _isShowingAd = false;

  static void loadAppOpenAd() {
    AppOpenAd.load(
      adUnitId: Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/9257395915'
          : 'ca-app-pub-3940256099942544/5575463023',
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpenAd = ad;
        },
        onAdFailedToLoad: (error) {
          debugPrint('AppOpenAd failed to load: $error');
        },
      ),
    );
  }

  static void showAppOpenAdIfAvailable() {
    if (_appOpenAd == null || _isShowingAd) {
      loadAppOpenAd();
      return;
    }
    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        _isShowingAd = false;
        ad.dispose();
        _appOpenAd = null;
        loadAppOpenAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _isShowingAd = false;
        ad.dispose();
        _appOpenAd = null;
        loadAppOpenAd();
      },
      onAdShowedFullScreenContent: (ad) {
        _isShowingAd = true;
      },
    );
    _appOpenAd!.show();
  }
}
