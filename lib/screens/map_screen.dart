import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exchange_rate.dart';
import '../models/spa.dart';
import '../state/exchange_rate_controller.dart';
import '../state/spa_directory_controller.dart';
import '../theme/app_theme.dart';
import '../utils/external_links.dart';
import 'spa_detail_screen.dart';

class _JbMapPreset {
  const _JbMapPreset(this.label, this.center, this.zoom);

  final String label;
  final LatLng center;
  final double zoom;
}

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.controller,
    this.exchangeController,
  });

  final SpaDirectoryController controller;
  final ExchangeRateController? exchangeController;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const LatLng _jbOverviewCenter = LatLng(1.4960, 103.7200);
  static const double _jbOverviewZoom = 11.6;

  static const List<_JbMapPreset> _areaPresets = [
    _JbMapPreset('JB Overview', _jbOverviewCenter, _jbOverviewZoom),
    _JbMapPreset('Mount Austin', LatLng(1.5585, 103.7815), 13.8),
    _JbMapPreset('JB City Centre', LatLng(1.4640, 103.7510), 13.6),
    _JbMapPreset('Southkey & Pelangi', LatLng(1.4918, 103.7705), 13.7),
    _JbMapPreset('Bukit Indah', LatLng(1.4775, 103.6520), 14.0),
    _JbMapPreset('Skudai & Sutera', LatLng(1.5159, 103.6688), 14.2),
    _JbMapPreset('Eco Botanic', LatLng(1.4388, 103.6199), 14.2),
    _JbMapPreset('Taman Molek', LatLng(1.5315, 103.7894), 14.2),
  ];

  late final MapController _mapController;
  late PageController _pageController;
  String _activePresetLabel = 'JB Overview';
  int _lastFocusVersion = 0;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _lastFocusVersion = widget.controller.mapFocusVersion;

    final spas = widget.controller.allSpas;
    final selected = widget.controller.selectedMapSpa;
    final initialIndex = selected == null
        ? 0
        : spas.indexWhere((s) => s.id == selected.id).clamp(0, spas.length);
    _pageController = PageController(
      initialPage: initialIndex,
      viewportFraction: 0.90,
    );

    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _pageController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    if (widget.controller.mapFocusVersion != _lastFocusVersion) {
      _lastFocusVersion = widget.controller.mapFocusVersion;
      final targetSpa = widget.controller.selectedMapSpa;
      if (targetSpa != null) {
        _focusSpa(targetSpa, animatePage: true);
      }
    }
  }

  void _focusSpa(Spa spa, {bool animatePage = false}) {
    widget.controller.selectMapSpa(spa.id);
    _mapController.move(
      LatLng(spa.latitude, spa.longitude),
      14.3,
      offset: const Offset(0, -64),
    );
    if (animatePage && _pageController.hasClients) {
      final index = widget.controller.allSpas.indexWhere((s) => s.id == spa.id);
      if (index >= 0) {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    }
    setState(() {
      _activePresetLabel = spa.area;
    });
  }

  void _jumpToPreset(_JbMapPreset preset) {
    _mapController.move(preset.center, preset.zoom);
    setState(() {
      _activePresetLabel = preset.label;
    });

    if (preset.label != 'JB Overview') {
      final areaIndex = widget.controller.allSpas.indexWhere(
        (s) => s.area == preset.label,
      );
      if (areaIndex >= 0) {
        final spa = widget.controller.allSpas[areaIndex];
        widget.controller.selectMapSpa(spa.id);
        if (_pageController.hasClients) {
          _pageController.animateToPage(
            areaIndex,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          );
        }
      }
    }
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(10.0, 17.5);
    _mapController.move(camera.center, nextZoom);
  }

  Marker _landmarkMarker(LatLng point, String label, IconData icon) {
    return Marker(
      point: point,
      width: 96,
      height: 30,
      alignment: Alignment.center,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.ink.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 12, color: Colors.white),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Listenable listenable = widget.exchangeController != null
        ? Listenable.merge([widget.controller, widget.exchangeController!])
        : widget.controller;

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final spas = widget.controller.allSpas;
        final selectedSpa = widget.controller.selectedMapSpa;
        final initialFocusActive = widget.controller.mapFocusVersion > 0;
        final initialCenter = (initialFocusActive && selectedSpa != null)
            ? LatLng(selectedSpa.latitude, selectedSpa.longitude)
            : _jbOverviewCenter;
        final initialZoom = (initialFocusActive && selectedSpa != null)
            ? 14.3
            : _jbOverviewZoom;

        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: initialCenter,
                initialZoom: initialZoom,
                minZoom: 10,
                maxZoom: 17.5,
                backgroundColor: AppColors.sageMist,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.oklahappstudio.jbspalah',
                  maxNativeZoom: 19,
                ),
                MarkerLayer(
                  markers: spas.map((spa) {
                    final isSelected = selectedSpa?.id == spa.id;
                    return Marker(
                      point: LatLng(spa.latitude, spa.longitude),
                      width: isSelected ? 132 : 84,
                      height: isSelected ? 46 : 38,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        onTap: () => _focusSpa(spa, animatePage: true),
                        child: _SpaPricePin(
                          priceLabel: isSelected
                              ? '★ ${spa.rating.toStringAsFixed(1)} • RM ${spa.minPriceRm}'
                              : 'RM ${spa.minPriceRm}',
                          isSelected: isSelected,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                MarkerLayer(
                  markers: [
                    _landmarkMarker(
                      const LatLng(1.4628, 103.7647),
                      'JB CIQ',
                      Icons.directions_car_filled_rounded,
                    ),
                    _landmarkMarker(
                      const LatLng(1.4664, 103.7641),
                      'RTS 2027',
                      Icons.train_rounded,
                    ),
                    _landmarkMarker(
                      const LatLng(1.3490, 103.6350),
                      'Tuas CIQ',
                      Icons.directions_car_filled_rounded,
                    ),
                  ],
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 58, right: 12),
                    child: SimpleAttributionLayer.singleLink(
                      text: '© OpenStreetMap',
                      alignment: Alignment.topRight,
                      backgroundColor: Colors.white.withValues(alpha: 0.85),
                      foregroundColor: AppColors.muted,
                      onTap: () => ExternalLinks.openUrl(
                        context,
                        'https://www.openstreetmap.org/copyright',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Top JB Area Quick-Jump Pills
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      scrollDirection: Axis.horizontal,
                      itemCount: _areaPresets.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final preset = _areaPresets[index];
                        final active = _activePresetLabel == preset.label;
                        return Material(
                          elevation: active ? 3 : 1.5,
                          color: active
                              ? AppColors.emerald
                              : AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => _jumpToPreset(preset),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              child: Text(
                                preset.label,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: active ? Colors.white : AppColors.ink,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Zoom & Recenter Controls
            Positioned(
              right: 14,
              bottom: 204,
              child: Column(
                children: [
                  _MapControlButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Zoom in',
                    onTap: () => _zoomBy(1.0),
                  ),
                  const SizedBox(height: 8),
                  _MapControlButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'Zoom out',
                    onTap: () => _zoomBy(-1.0),
                  ),
                  const SizedBox(height: 8),
                  _MapControlButton(
                    icon: Icons.my_location_rounded,
                    tooltip: 'Reset Johor Bahru overview',
                    onTap: () => _jumpToPreset(_areaPresets.first),
                  ),
                ],
              ),
            ),
            // Bottom Synchronized Spa Carousel
            if (spas.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 14,
                height: 174,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: spas.length,
                  onPageChanged: (index) {
                    _focusSpa(spas[index], animatePage: false);
                  },
                  itemBuilder: (context, index) {
                    final spa = spas[index];
                    final isFavorite = widget.controller.isFavorite(spa.id);
                    final photoUrl = widget.controller.resolvedPhotoUrlFor(spa);
                    if (spa.photoResourceName != null && photoUrl == null) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        widget.controller.ensurePhotoLoaded(spa);
                      });
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: _MapSpaPreviewCard(
                        spa: spa,
                        imageUrl: photoUrl,
                        imageBytes: widget.controller.customPhotoBytesFor(
                          spa.id,
                        ),
                        exchangeRate: widget.exchangeController?.snapshot,
                        isFavorite: isFavorite,
                        onToggleFavorite: () =>
                            widget.controller.toggleFavorite(spa.id),
                        onDirections: () =>
                            ExternalLinks.openDirections(context, spa),
                        onOpenDetails: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SpaDetailScreen(
                                spa: spa,
                                controller: widget.controller,
                                exchangeController: widget.exchangeController,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SpaPricePin extends StatelessWidget {
  const _SpaPricePin({required this.priceLabel, required this.isSelected});

  final String priceLabel;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: isSelected ? 11 : 9,
            vertical: isSelected ? 6 : 4,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.emerald : AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isSelected ? Colors.white : AppColors.emerald,
              width: isSelected ? 2 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isSelected ? 0.28 : 0.16),
                blurRadius: isSelected ? 8 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            priceLabel,
            style: TextStyle(
              fontSize: isSelected ? 12.5 : 11,
              fontWeight: FontWeight.w800,
              color: isSelected ? Colors.white : AppColors.emerald,
            ),
          ),
        ),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.emerald : AppColors.emerald,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
          ),
        ),
      ],
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 3,
      color: AppColors.surfaceCard,
      shape: const CircleBorder(),
      child: IconButton(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        icon: Icon(icon, color: AppColors.emerald, size: 21),
        tooltip: tooltip,
        onPressed: onTap,
      ),
    );
  }
}

class _MapSpaPreviewCard extends StatelessWidget {
  const _MapSpaPreviewCard({
    required this.spa,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onDirections,
    required this.onOpenDetails,
    this.imageUrl,
    this.imageBytes,
    this.exchangeRate,
  });

  final Spa spa;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onDirections;
  final VoidCallback onOpenDetails;
  final String? imageUrl;
  final Uint8List? imageBytes;
  final ExchangeRateSnapshot? exchangeRate;

  @override
  Widget build(BuildContext context) {
    final isOpen = spa.isOpenAt();
    final safeImageUrl = Spa.sanitizeHttpsUrl(imageUrl ?? spa.imageUrl);
    final safeAssetPath = Spa.sanitizeAssetImagePath(spa.assetImage);
    final fx =
        exchangeRate ??
        const ExchangeRateSnapshot(
          sgdToMyr: ExchangeRateSnapshot.defaultSgdToMyr,
        );
    final sgdMin = fx.formatSgdFromMyr(spa.minPriceRm, decimals: 0);

    return Material(
      elevation: 5,
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onOpenDetails,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 46,
                      height: 46,
                      color: spa.accentColor,
                      child: imageBytes != null
                          ? Image.memory(
                              imageBytes!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.spa_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            )
                          : safeImageUrl != null
                          ? Image.network(
                              safeImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.spa_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            )
                          : safeAssetPath != null
                          ? Image.asset(
                              safeAssetPath,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.spa_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            )
                          : const Icon(
                              Icons.spa_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          spa.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${spa.area} • ${spa.category}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isFavorite
                        ? 'Remove from saved spas'
                        : 'Save spa to favorites',
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFavorite ? AppColors.heartRose : AppColors.muted,
                    ),
                    onPressed: onToggleFavorite,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: AppColors.starAmber,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${spa.rating.toStringAsFixed(1)} (${spa.reviewCount})',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isOpen
                          ? AppColors.openGreenSoft
                          : AppColors.closedSlateSoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isOpen ? 'Open' : 'Closed',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isOpen
                            ? AppColors.openGreen
                            : AppColors.closedSlate,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'RM ${spa.minPriceRm}+ (≈ S\$ $sgdMin)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.emerald,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${spa.shortCrossingLabel} • ${spa.checkpointDistanceLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onDirections,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.emerald,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.directions_rounded, size: 17),
                      label: const Text(
                        'Directions',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: onOpenDetails,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'View Menu',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
