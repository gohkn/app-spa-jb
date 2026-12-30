import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/external_links.dart';

Future<void> showAppInfoAndPrivacySheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surfaceCard,
    builder: (sheetContext) {
      return SafeArea(
        child: Semantics(
          container: true,
          label: 'JB SPALAH app info and privacy sheet',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/images/jb_spalah_logo.png',
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 48,
                            height: 48,
                            color: AppColors.emeraldSoft,
                            child: const Icon(
                              Icons.spa_rounded,
                              color: AppColors.emerald,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'JB SPALAH',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              'By OK Lah App Studio • Johor Bahru, MY',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _InfoSectionTile(
                    icon: Icons.lock_outline_rounded,
                    title: 'Privacy & On-Device Storage',
                    body: 'Saved spas, optional custom photos, and cached exchange rates are stored locally on your device only. JB SPALAH does not require sign-in, track your location, or sell personal data.',
                  ),
                  const SizedBox(height: 10),
                  const _InfoSectionTile(
                    icon: Icons.public_rounded,
                    title: 'Live Public Data & Disclaimers',
                    body:
                        '• Border snapshots: Singapore LTA traffic-images (data.gov.sg, Singapore Open Data Licence).\n'
                        '• Map tiles: OpenStreetMap contributors.\n'
                        '• FX rates: Indicative mid-market SGD ⇄ MYR rates from Frankfurter / Open ExchangeRate-API; merchant rates may vary.\n'
                        '• Ads: Banner ads may be served via Google AdMob (which can use device/advertising IDs and diagnostics); preview/test mode is shown until live AdMob IDs are configured.\n'
                        '• Listings & treatments: Confirm final pricing and slots directly with each spa.',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('info-share-app-btn'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                          ),
                          onPressed: () async {
                            await Clipboard.setData(
                              const ClipboardData(
                                text: 'Check out JB SPALAH — Johor Bahru Spa Finder with Causeway/Tuas cams & MYR⇄SGD converter: https://github.com/gohkn/app-spa-jb/releases',
                              ),
                            );
                            if (!sheetContext.mounted) return;
                            ScaffoldMessenger.of(sheetContext)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'App link copied to clipboard.',
                                  ),
                                ),
                              );
                          },
                          icon: const Icon(Icons.share_rounded, size: 17),
                          label: const Text('Share App'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('info-report-spa-btn'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 44),
                          ),
                          onPressed: () => ExternalLinks.openUrl(
                            sheetContext,
                            'https://github.com/gohkn/app-spa-jb/issues/new',
                          ),
                          icon: const Icon(Icons.flag_outlined, size: 17),
                          label: const Text('Report / Suggest'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: Semantics(
                      button: true,
                      label: 'Read full privacy policy online',
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                        ),
                        onPressed: () => ExternalLinks.openUrl(
                          sheetContext,
                          'https://github.com/gohkn/app-spa-jb/blob/main/docs/privacy-policy.html',
                        ),
                        icon: const Icon(Icons.privacy_tip_outlined, size: 18),
                        label: const Text('Read Full Privacy Policy Online'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _InfoSectionTile extends StatelessWidget {
  const _InfoSectionTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.sageMist,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: AppColors.emerald),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
