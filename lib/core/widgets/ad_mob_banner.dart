import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/ad_mob_service.dart';
import '../utils/extensions.dart';

class AdMobBanner extends StatefulWidget {
  const AdMobBanner({super.key});

  @override
  State<AdMobBanner> createState() => _AdMobBannerState();
}

class _AdMobBannerState extends State<AdMobBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  void _loadAd() {
    _bannerAd = AdMobService.createBannerAd(
      onAdLoaded: (ad) {
        if (mounted) {
          setState(() {
            _isLoaded = true;
          });
        }
      },
      onAdFailedToLoad: (ad, error) {
        ad.dispose();
        debugPrint('AdMob Banner failed to load: $error');
      },
    );
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colorScheme.primary.withOpacityX(0.2), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacityX(0.05), blurRadius: 10)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: context.colorScheme.outline.withOpacityX(0.1), borderRadius: BorderRadius.circular(4)),
                child: Text('AD', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: context.colorScheme.outline)),
              ),
              if (!_isLoaded)
                const SizedBox(
                  width: 10, height: 10, 
                  child: CircularProgressIndicator(strokeWidth: 1.5)
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (!_isLoaded)
            Container(
              height: 50,
              alignment: Alignment.center,
              child: Text(
                'Ads Loading...', 
                style: TextStyle(fontSize: 12, color: context.colorScheme.outline, fontWeight: FontWeight.w500)
              ),
            )
          else if (_bannerAd != null)
            SizedBox(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
        ],
      ),
    );
  }
}
