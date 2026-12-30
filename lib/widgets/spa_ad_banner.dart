import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

const String _envAdmobBannerId = String.fromEnvironment('ADMOB_BANNER_ID');

class SpaAdMobService {
  SpaAdMobService._();

  static bool sdkInitialized = false;

  static const String androidTestBannerId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String iosTestBannerId =
      'ca-app-pub-3940256099942544/2934735716';

  static bool get isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static String get activeBannerUnitId {
    if (_envAdmobBannerId.trim().isNotEmpty) {
      return _envAdmobBannerId.trim();
    }
    return defaultTargetPlatform == TargetPlatform.iOS
        ? iosTestBannerId
        : androidTestBannerId;
  }

  static Future<void> initialize() async {
    if (!isSupportedPlatform) return;
    try {
      await MobileAds.instance.initialize();
      sdkInitialized = true;
    } catch (_) {
      sdkInitialized = false;
    }
  }
}

/// Non-intrusive 320x50-style banner slot.
/// Displays a live Google AdMob test banner on mobile when initialized,
/// and a clean dummy ad preview card on Web, tests, or before an ad loads.
class SpaAdBanner extends StatefulWidget {
  const SpaAdBanner({super.key, this.forceDummyPreview = false});

  final bool forceDummyPreview;

  @override
  State<SpaAdBanner> createState() => _SpaAdBannerState();
}

class _SpaAdBannerState extends State<SpaAdBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    if (!widget.forceDummyPreview &&
        SpaAdMobService.isSupportedPlatform &&
        SpaAdMobService.sdkInitialized) {
      _loadBanner();
    }
  }

  void _loadBanner() {
    final ad = BannerAd(
      adUnitId: SpaAdMobService.activeBannerUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (!mounted) return;
          setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _bannerAd = null;
            _isLoaded = false;
          });
        },
      ),
    );
    _bannerAd = ad;
    ad.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoaded && _bannerAd != null) {
      return SafeArea(
        top: false,
        child: Container(
          key: const ValueKey('spa-live-ad-banner'),
          width: double.infinity,
          height: _bannerAd!.size.height.toDouble() + 8,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.surfaceCard,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SizedBox(
            width: _bannerAd!.size.width.toDouble(),
            height: _bannerAd!.size.height.toDouble(),
            child: AdWidget(ad: _bannerAd!),
          ),
        ),
      );
    }

    if (!widget.forceDummyPreview && kReleaseMode) {
      return const SizedBox.shrink();
    }

    return const SafeArea(top: false, child: _DummyAdPreviewBanner());
  }
}

class _DummyAdPreviewBanner extends StatelessWidget {
  const _DummyAdPreviewBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('spa-dummy-ad-banner'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.sageMist,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.goldWarm,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Ad',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ad Preview • 320×50 Banner Slot',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    'Sample look & feel before adding live AdMob ID',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.ads_click_rounded,
              size: 18,
              color: AppColors.emerald,
            ),
          ],
        ),
      ),
    );
  }
}
