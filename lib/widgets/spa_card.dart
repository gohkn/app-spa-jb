import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exchange_rate.dart';
import '../models/spa.dart';
import '../theme/app_theme.dart';
import 'spa_artwork_banner.dart';

class SpaCard extends StatelessWidget {
  const SpaCard({
    super.key,
    required this.spa,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onLocateOnMap,
    this.imageUrl,
    this.imageBytes,
    this.exchangeRate,
    this.isVisited = false,
    this.personalRating,
  });

  final Spa spa;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onLocateOnMap;
  final String? imageUrl;
  final Uint8List? imageBytes;
  final ExchangeRateSnapshot? exchangeRate;
  final bool isVisited;
  final int? personalRating;

  @override
  Widget build(BuildContext context) {
    final isOpen = spa.isOpenAt();
    final theme = Theme.of(context);
    final fx =
        exchangeRate ??
        const ExchangeRateSnapshot(
          sgdToMyr: ExchangeRateSnapshot.defaultSgdToMyr,
        );
    final sgdMinLabel = fx.formatSgdFromMyr(spa.minPriceRm, decimals: 0);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SpaArtworkBanner(
              spa: spa,
              imageUrl: imageUrl,
              imageBytes: imageBytes,
              height: 142,
              showFeaturedRibbon: true,
              topTrailing: _FavoritePillButton(
                isFavorite: isFavorite,
                onTap: onToggleFavorite,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          spa.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                            height: 1.25,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isOpen
                              ? AppColors.openGreenSoft
                              : AppColors.closedSlateSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isOpen
                                    ? AppColors.openGreen
                                    : AppColors.closedSlate,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              isOpen ? 'Open' : 'Closed',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isOpen
                                    ? AppColors.openGreen
                                    : AppColors.closedSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 13.5,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${spa.neighborhood} • ${spa.hoursLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    spa.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.ink.withValues(alpha: 0.82),
                      height: 1.42,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: spa.prefersTuasCrossing
                              ? AppColors.terracottaSoft
                              : AppColors.emeraldSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.directions_car_outlined,
                              size: 12.5,
                              color: spa.prefersTuasCrossing
                                  ? AppColors.terracottaInk
                                  : AppColors.emerald,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              spa.shortCrossingLabel,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: spa.prefersTuasCrossing
                                    ? AppColors.terracottaInk
                                    : AppColors.emerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.sageMist,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          spa.checkpointDistanceLabel,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      if (isVisited)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 12.5,
                                color: AppColors.emerald,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                personalRating != null
                                    ? 'Visited • ★ $personalRating'
                                    : 'Visited',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (spa.shuttleInfo != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.openGreenSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.airport_shuttle_outlined,
                                size: 12.5,
                                color: AppColors.openGreen,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Free Shuttle',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.openGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ...spa.highlights.take(2).map((tag) {
                        final isWarmTag =
                            tag.contains('Couples') ||
                            tag.contains('Onsen') ||
                            tag.contains('Women') ||
                            tag.contains('Late') ||
                            tag.contains('24h') ||
                            tag.contains('5 AM');
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isWarmTag
                                ? AppColors.terracottaSoft
                                : AppColors.sageMist,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isWarmTag
                                  ? AppColors.terracottaInk
                                  : AppColors.emerald,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'From RM ${spa.minPriceRm} (≈ S\$ $sgdMinLabel)',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.emerald,
                            ),
                          ),
                          Text(
                            'Up to RM ${spa.maxPriceRm} • ${spa.services.length} menus',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton.icon(
                            onPressed: onLocateOnMap,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.emerald,
                              side: const BorderSide(color: AppColors.border),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.map_outlined, size: 17),
                            label: const Text(
                              'Map',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: onTap,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.emerald,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Details',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritePillButton extends StatelessWidget {
  const _FavoritePillButton({required this.isFavorite, required this.onTap});

  final bool isFavorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Center(
            child: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              size: 19,
              color: isFavorite ? AppColors.heartRose : AppColors.ink,
              semanticLabel: isFavorite
                  ? 'Remove from saved spas'
                  : 'Save spa to favorites',
            ),
          ),
        ),
      ),
    );
  }
}
