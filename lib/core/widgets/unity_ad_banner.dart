import 'package:flutter/material.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';
import '../services/unity_ads_service.dart';
import '../theme/theme_extensions.dart';
import '../utils/extensions.dart';

class UnityAdBanner extends StatefulWidget {
  final double verticalMargin;
  final double horizontalMargin;

  const UnityAdBanner({
    super.key,
    this.verticalMargin = 12,
    this.horizontalMargin = 16,
  });

  @override
  State<UnityAdBanner> createState() => _UnityAdBannerState();
}

class _UnityAdBannerState extends State<UnityAdBanner> {
  bool _isLoaded = false;
  bool _hasFailed = false;

  @override
  Widget build(BuildContext context) {
    if (_hasFailed) {
      // Fallback Card if Ad Fails
      return Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(
          vertical: widget.verticalMargin,
          horizontal: widget.horizontalMargin,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: context.colorScheme.primaryContainer.withOpacityX(0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.colorScheme.primary.withOpacityX(0.15),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: context.colorScheme.primary.withOpacityX(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.water_drop_rounded,
                color: context.colorScheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Special Offer',
                    style: context.textStyle.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'Get 20% off on your next water delivery',
                    style: context.textStyle.bodySmall?.copyWith(
                      color: context.colorScheme.outline,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.colorScheme.primary,
              size: 20,
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(
        vertical: widget.verticalMargin,
        horizontal: widget.horizontalMargin,
      ),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.colorScheme.primary.withOpacityX(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacityX(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: context.colorScheme.primary.withOpacityX(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.movie_filter_rounded,
                      size: 10,
                      color: context.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'UNITY AD',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        color: context.colorScheme.primary,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              if (!_isLoaded)
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      context.colorScheme.primary.withOpacityX(0.6),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 50,
            child: UnityBannerAd(
              placementId: UnityAdsService.bannerPlacementId,
              onLoad: (placementId) {
                if (mounted) {
                  setState(() {
                    _isLoaded = true;
                    _hasFailed = false;
                  });
                }
              },
              onFailed: (placementId, error, message) {
                if (mounted) {
                  setState(() {
                    _isLoaded = false;
                    _hasFailed = true;
                  });
                }
                debugPrint('UnityBannerAd failed ($error): $message');
              },
              onClick: (placementId) {
                debugPrint('UnityBannerAd clicked: $placementId');
              },
            ),
          ),
        ],
      ),
    );
  }
}
