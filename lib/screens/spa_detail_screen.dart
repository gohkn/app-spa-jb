import 'package:material_ui/material_ui.dart';

import '../models/spa.dart';
import '../state/spa_directory_controller.dart';
import '../theme/app_theme.dart';
import '../utils/external_links.dart';
import '../widgets/spa_artwork_banner.dart';

class SpaDetailScreen extends StatefulWidget {
  const SpaDetailScreen({
    super.key,
    required this.spa,
    required this.controller,
  });

  final Spa spa;
  final SpaDirectoryController controller;

  @override
  State<SpaDetailScreen> createState() => _SpaDetailScreenState();
}

class _SpaDetailScreenState extends State<SpaDetailScreen> {
  final Set<int> _selectedServiceIndices = <int>{};

  Spa get spa => widget.spa;

  List<SpaServiceItem> get _selectedServices {
    final indices = _selectedServiceIndices.toList()..sort();
    return indices.map((i) => spa.services[i]).toList(growable: false);
  }

  int get _estimatedMinutes =>
      _selectedServices.fold(0, (sum, item) => sum + item.durationMinutes);

  int get _estimatedPriceRm =>
      _selectedServices.fold(0, (sum, item) => sum + item.priceRm);

  void _toggleService(int index) {
    setState(() {
      if (_selectedServiceIndices.contains(index)) {
        _selectedServiceIndices.remove(index);
      } else {
        _selectedServiceIndices.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isFavorite = widget.controller.isFavorite(spa.id);
        final isOpen = spa.isOpenAt();
        final heroPhotoUrl = widget.controller.resolvedPhotoUrlFor(spa);
        if (spa.photoResourceName != null && heroPhotoUrl == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.controller.ensurePhotoLoaded(spa);
          });
        }

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: spa.accentColor,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.94),
                    shape: const CircleBorder(),
                    elevation: 2,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: AppColors.ink,
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.94),
                      shape: const CircleBorder(),
                      elevation: 2,
                      child: IconButton(
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                        ),
                        color: isFavorite ? AppColors.heartRose : AppColors.ink,
                        tooltip: isFavorite
                            ? 'Remove from saved'
                            : 'Save to favorites',
                        onPressed: () =>
                            widget.controller.toggleFavorite(spa.id),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: SpaArtworkBanner(
                    spa: spa,
                    imageUrl: heroPhotoUrl,
                    height: 240,
                    borderRadius: BorderRadius.zero,
                    showAreaBadge: true,
                    showFeaturedRibbon: true,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            spa.name,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? AppColors.openGreenSoft
                                : AppColors.closedSlateSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            isOpen ? 'Open Now' : 'Closed',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isOpen
                                  ? AppColors.openGreen
                                  : AppColors.closedSlate,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Overview Trio Stats Card
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatPill(
                              label: 'Rating',
                              value: '★ ${spa.rating.toStringAsFixed(1)}',
                              sub: '${spa.reviewCount} reviews',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 34,
                            color: AppColors.border,
                          ),
                          Expanded(
                            child: _StatPill(
                              label: 'Hours',
                              value: spa.openTime,
                              sub:
                                  'until ${spa.closeTime == '00:00' ? '12 AM' : spa.closeTime}',
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 34,
                            color: AppColors.border,
                          ),
                          Expanded(
                            child: _StatPill(
                              label: 'Price',
                              value: 'RM ${spa.minPriceRm}+',
                              sub: spa.priceTier,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Quick Actions Row
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.directions_rounded,
                            label: 'Directions',
                            onTap: () =>
                                ExternalLinks.openDirections(context, spa),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.call_outlined,
                            label: 'Call',
                            onTap: () => ExternalLinks.callSpa(context, spa),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.chat_bubble_outline_rounded,
                            label: 'WhatsApp',
                            onTap: () => ExternalLinks.openWhatsApp(
                              context,
                              spa,
                              selectedServices: _selectedServices,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.map_outlined,
                            label: 'On Map',
                            onTap: () {
                              Navigator.of(context).pop();
                              widget.controller.focusSpaOnMap(spa);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Location Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.emeraldSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.place_outlined,
                                color: AppColors.emerald,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${spa.area} • ${spa.neighborhood}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    spa.address,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.muted,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'About this sanctuary',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      spa.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink.withValues(alpha: 0.86),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: spa.highlights.map((highlight) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.spa_outlined,
                                size: 14,
                                color: AppColors.emerald,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                highlight,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    if (spa.isFromGooglePlaces ||
                        spa.photoAttribution != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.photo_camera_outlined,
                              size: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                spa.photoAttribution != null &&
                                        spa.photoAttribution!.isNotEmpty
                                    ? 'Photo by ${spa.photoAttribution} • Google'
                                    : 'Listing & photos via Google Places',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (spa.photoResourceNames.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Photos from Google',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 92,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: spa.photoResourceNames.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final resourceName = spa.photoResourceNames[index];
                            final url = widget.controller
                                .resolvedPhotoUrlForResource(resourceName);
                            if (url == null) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                widget.controller.ensurePhotoResourceLoaded(
                                  resourceName,
                                );
                              });
                            }
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 132,
                                height: 92,
                                color: spa.accentColor.withValues(alpha: 0.14),
                                child: url != null
                                    ? Image.network(
                                        url,
                                        width: 132,
                                        height: 92,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Center(
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            color: spa.accentColor,
                                          ),
                                        ),
                                      )
                                    : Center(
                                        child: Icon(
                                          Icons.photo_outlined,
                                          color: spa.accentColor,
                                        ),
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Treatment Menu',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.terracottaSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Tap to estimate visit',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF8B5630),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(spa.services.length, (index) {
                      final service = spa.services[index];
                      final selected = _selectedServiceIndices.contains(index);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: selected
                              ? AppColors.emeraldSoft
                              : AppColors.surfaceCard,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.emerald
                                  : AppColors.border,
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _toggleService(index),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    selected
                                        ? Icons.check_circle_rounded
                                        : Icons.add_circle_outline_rounded,
                                    color: selected
                                        ? AppColors.emerald
                                        : AppColors.muted,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          service.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.5,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          service.description,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.muted,
                                            height: 1.35,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.terracottaSoft,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            '${service.durationMinutes} min',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF8B5630),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'RM ${service.priceRm}',
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.emerald,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ]),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _selectedServiceIndices.isEmpty
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceCard,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_selectedServiceIndices.length} selected • $_estimatedMinutes min',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Est. RM $_estimatedPriceRm',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedServiceIndices.clear();
                            });
                          },
                          child: const Text('Clear'),
                        ),
                        const SizedBox(width: 6),
                        FilledButton.icon(
                          onPressed: () => ExternalLinks.openWhatsApp(
                            context,
                            spa,
                            selectedServices: _selectedServices,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.emerald,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.chat_rounded, size: 18),
                          label: const Text(
                            'Inquire',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.sub,
  });

  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: const BoxDecoration(
                  color: AppColors.emeraldSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: AppColors.emerald),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
