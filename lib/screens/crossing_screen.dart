import 'package:material_ui/material_ui.dart';

import '../data/sg_jb_holidays.dart';
import '../models/crossing_status.dart';
import '../state/crossing_status_controller.dart';
import '../state/exchange_rate_controller.dart';
import '../theme/app_theme.dart';
import '../utils/external_links.dart';
import '../widgets/exchange_rate_card.dart';

class CrossingScreen extends StatefulWidget {
  const CrossingScreen({
    super.key,
    required this.crossingController,
    required this.onSelectJbArea,
    this.exchangeController,
    this.onBrowseCrossingSpas,
  });

  final CrossingStatusController crossingController;
  final ValueChanged<String> onSelectJbArea;
  final ExchangeRateController? exchangeController;
  final ValueChanged<CheckpointSide>? onBrowseCrossingSpas;

  @override
  State<CrossingScreen> createState() => _CrossingScreenState();
}

class _CrossingScreenState extends State<CrossingScreen> {
  static const List<String> _causewayAreas = [
    'JB City Centre',
    'Southkey & Pelangi',
    'Taman Molek',
    'Mount Austin',
  ];

  static const List<String> _tuasAreas = [
    'Bukit Indah',
    'Eco Botanic',
    'Skudai & Sutera',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.crossingController.ensureLoaded();
        widget.exchangeController?.ensureLoaded();
      }
    });
  }

  String _formatMytClock(DateTime? timestamp) {
    if (timestamp == null) return 'Not refreshed yet';
    final myt = timestamp.toUtc().add(const Duration(hours: 8));
    final hh = myt.hour.toString().padLeft(2, '0');
    final mm = myt.minute.toString().padLeft(2, '0');
    return '$hh:$mm MYT/SGT';
  }

  Future<void> _refreshAll() async {
    await Future.wait([
      widget.crossingController.refresh(),
      if (widget.exchangeController != null)
        widget.exchangeController!.refresh(),
    ]);
  }

  Future<void> _openCameraZoomViewer(
    BuildContext context,
    CheckpointCamera camera,
    String timeLabel,
  ) async {
    final imageUrl = camera.imageUrl;
    if (!camera.isLive || imageUrl == null) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          key: const ValueKey('camera-zoom-dialog'),
          insetPadding: const EdgeInsets.all(14),
          backgroundColor: AppColors.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Semantics(
            label: 'Zoomed camera view for ${camera.label}',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${camera.label} • Cam ${camera.cameraId}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${camera.direction} • $timeLabel • Pinch to zoom',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('camera-zoom-close-btn'),
                        tooltip: 'Close camera zoom',
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 4.0,
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const _CameraPausedView(
                          message: 'Unable to load camera snapshot image.',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.crossingController,
      builder: (context, _) {
        final controller = widget.crossingController;
        final snapshot = controller.snapshot;
        final selectedSide = controller.selectedSide;
        final sideCameras = controller.orderedCamerasFor(selectedSide);
        final suggestedAreas = selectedSide == CheckpointSide.causeway
            ? _causewayAreas
            : _tuasAreas;

        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              color: AppColors.emerald,
              onRefresh: _refreshAll,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.emeraldDark,
                              AppColors.emerald,
                              AppColors.emeraldBright,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.emerald.withValues(alpha: 0.24),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.16,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.directions_car_filled_outlined,
                                          size: 14,
                                          color: AppColors.goldWarm,
                                        ),
                                        SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            'SG ↔ JB Checkpoints',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Material(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(999),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: controller.isLoading
                                        ? null
                                        : controller.refresh,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (controller.isLoading)
                                            const SizedBox(
                                              width: 12,
                                              height: 12,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          else
                                            const Icon(
                                              Icons.refresh_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                          const SizedBox(width: 4),
                                          const Text(
                                            'Refresh',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Causeway & Tuas Status',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Live Singapore LTA traffic snapshots (${_formatMytClock(snapshot.fetchedAt)}) plus matching JB spa areas.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: Colors.white.withValues(alpha: 0.86),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _CheckpointSideCard(
                              side: CheckpointSide.causeway,
                              liveCount: snapshot.liveCountFor(
                                CheckpointSide.causeway,
                              ),
                              totalCount: snapshot
                                  .camerasFor(CheckpointSide.causeway)
                                  .length,
                              isSelected:
                                  selectedSide == CheckpointSide.causeway,
                              onTap: () => controller.selectSide(
                                CheckpointSide.causeway,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _CheckpointSideCard(
                              side: CheckpointSide.tuas,
                              liveCount: snapshot.liveCountFor(
                                CheckpointSide.tuas,
                              ),
                              totalCount: snapshot
                                  .camerasFor(CheckpointSide.tuas)
                                  .length,
                              isSelected: selectedSide == CheckpointSide.tuas,
                              onTap: () =>
                                  controller.selectSide(CheckpointSide.tuas),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (snapshot.notice != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.terracottaSoft,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.terracotta.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: AppColors.terracotta,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  snapshot.notice!,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.ink,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    sliver: SliverList.separated(
                      itemCount: sideCameras.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final camera = sideCameras[index];
                        return _CheckpointCameraCard(
                          camera: camera,
                          timeLabel: _formatMytClock(camera.capturedAt),
                          isPinned:
                              controller.pinnedCameraId == camera.cameraId,
                          onTogglePin: () =>
                              controller.togglePinCamera(camera.cameraId),
                          onZoom: () => _openCameraZoomViewer(
                            context,
                            camera,
                            _formatMytClock(camera.capturedAt),
                          ),
                        );
                      },
                    ),
                  ),
                  if (widget.exchangeController != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                        child: ExchangeRateConverterCard(
                          controller: widget.exchangeController!,
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.spa_outlined,
                                    size: 18,
                                    color: AppColors.emerald,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      selectedSide == CheckpointSide.causeway
                                          ? 'Closest JB spa districts via Causeway'
                                          : 'Closest JB spa districts via Tuas 2nd Link',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: suggestedAreas
                                    .map((area) {
                                      return ActionChip(
                                        avatar: const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 15,
                                          color: AppColors.emerald,
                                        ),
                                        backgroundColor: AppColors.emeraldSoft,
                                        side: BorderSide.none,
                                        label: Text(
                                          area,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.emerald,
                                          ),
                                        ),
                                        onPressed: () =>
                                            widget.onSelectJbArea(area),
                                      );
                                    })
                                    .toList(growable: false),
                              ),
                              if (widget.onBrowseCrossingSpas != null) ...[
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton.icon(
                                    onPressed: () =>
                                        widget.onBrowseCrossingSpas!(
                                          selectedSide,
                                        ),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.emerald,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 11,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.directions_car_outlined,
                                      size: 18,
                                    ),
                                    label: Text(
                                      selectedSide == CheckpointSide.causeway
                                          ? 'Browse All Causeway Spas'
                                          : 'Browse All Tuas Spas',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              const Divider(height: 1, color: AppColors.border),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Semantics(
                                      button: true,
                                      label: 'Open LTA OneMotoring traffic cameras',
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(0, 44),
                                        ),
                                        onPressed: () => ExternalLinks.openUrl(
                                          context,
                                          'https://onemotoring.lta.gov.sg/content/onemotoring/home/driving/traffic_information/traffic-cameras.html',
                                        ),
                                        icon: const Icon(
                                          Icons.videocam_outlined,
                                          size: 17,
                                        ),
                                        label: const Text(
                                          'OneMotoring',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Semantics(
                                      button: true,
                                      label:
                                          selectedSide ==
                                              CheckpointSide.causeway
                                          ? 'Open Causeway live traffic map'
                                          : 'Open Tuas live traffic map',
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(0, 44),
                                        ),
                                        onPressed: () => ExternalLinks.openUrl(
                                          context,
                                          selectedSide ==
                                                  CheckpointSide.causeway
                                              ? 'https://www.google.com/maps/@1.4455,103.7689,14z/data=!5m1!1e1'
                                              : 'https://www.google.com/maps/@1.3490,103.6350,14z/data=!5m1!1e1',
                                        ),
                                        icon: const Icon(
                                          Icons.traffic_outlined,
                                          size: 17,
                                        ),
                                        label: const Text(
                                          'Live Map',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Container(
                        key: const ValueKey('crossing-planner-card'),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 18,
                                  color: AppColors.emerald,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Best Time to Cross & Border Checklist',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Quietest windows: before 7:00 AM or after 8:30 PM. Expect heavy queues Fri 5–8 PM, Sat AM & Johor public holidays.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...CrossingStatusController.borderChecklistItems.map((
                              item,
                            ) {
                              final checked = controller.isChecklistItemChecked(
                                item,
                              );
                              return InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () =>
                                    controller.toggleChecklistItem(item),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        checked
                                            ? Icons.check_box_rounded
                                            : Icons
                                                  .check_box_outline_blank_rounded,
                                        size: 20,
                                        color: checked
                                            ? AppColors.emerald
                                            : AppColors.muted,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          item,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: checked
                                                ? AppColors.muted
                                                : AppColors.ink,
                                            decoration: checked
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: _UpcomingHolidaysCard(now: DateTime.now()),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: _JbPaymentGuideCard(),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Container(
                        key: const ValueKey('crossing-rts-preview'),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Icon(
                                  Icons.train_rounded,
                                  size: 18,
                                  color: AppColors.emerald,
                                ),
                                const Text(
                                  'RTS Link (Feb 2027 Target)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.emeraldSoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    '~5 min • S\$9 / RM 9',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.emerald,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Woodlands North MRT ↔ Bukit Chagar (JB Sentral) with co-located customs at departure.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.muted,
                                height: 1.35,
                              ),
                            ),
                            if (widget.onBrowseCrossingSpas != null) ...[
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 44),
                                ),
                                onPressed: () => widget.onBrowseCrossingSpas!(
                                  CheckpointSide.causeway,
                                ),
                                icon: const Icon(Icons.spa_outlined, size: 17),
                                label: const Text(
                                  'Spas near Bukit Chagar / CIQ',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: Text(
                        'Live snapshots via Land Transport Authority (LTA) / data.gov.sg under Singapore Open Data Licence v1.0.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                          height: 1.35,
                        ),
                      ),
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

class _CheckpointSideCard extends StatelessWidget {
  const _CheckpointSideCard({
    required this.side,
    required this.liveCount,
    required this.totalCount,
    required this.isSelected,
    required this.onTap,
  });

  final CheckpointSide side;
  final int liveCount;
  final int totalCount;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.emeraldSoft : AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isSelected ? AppColors.emerald : AppColors.border,
          width: isSelected ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      side == CheckpointSide.causeway
                          ? 'Causeway'
                          : 'Tuas 2nd Link',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? AppColors.emerald : AppColors.ink,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: liveCount > 0
                          ? AppColors.openGreenSoft
                          : AppColors.closedSlateSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$liveCount/$totalCount live',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: liveCount > 0
                            ? AppColors.openGreen
                            : AppColors.closedSlate,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                side.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckpointCameraCard extends StatelessWidget {
  const _CheckpointCameraCard({
    required this.camera,
    required this.timeLabel,
    this.isPinned = false,
    this.onTogglePin,
    this.onZoom,
  });

  final CheckpointCamera camera;
  final String timeLabel;
  final bool isPinned;
  final VoidCallback? onTogglePin;
  final VoidCallback? onZoom;

  @override
  Widget build(BuildContext context) {
    final isLive = camera.isLive && camera.imageUrl != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: AppColors.sageMist,
              child: isLive
                  ? Semantics(
                      button: true,
                      label: 'Zoom ${camera.label} traffic camera',
                      child: InkWell(
                        key: ValueKey('zoom-cam-${camera.cameraId}'),
                        onTap: onZoom,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              camera.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const _CameraPausedView(
                                    message:
                                        'Unable to load camera snapshot image.',
                                  ),
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return const Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.emerald,
                                        strokeWidth: 2.2,
                                      ),
                                    );
                                  },
                            ),
                            Positioned(
                              right: 10,
                              bottom: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.62),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.zoom_in_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Zoom',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const _CameraPausedView(
                      message: 'Feed temporarily paused by LTA.',
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${camera.label} • Cam ${camera.cameraId}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isLive
                            ? '${camera.direction} • $timeLabel'
                            : camera.direction,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTogglePin != null)
                  IconButton(
                    key: ValueKey('pin-cam-${camera.cameraId}'),
                    tooltip: isPinned ? 'Unpin camera' : 'Pin camera to top',
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: onTogglePin,
                    icon: Icon(
                      isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 19,
                      color: isPinned ? AppColors.emerald : AppColors.muted,
                    ),
                  ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isLive
                        ? AppColors.openGreenSoft
                        : AppColors.closedSlateSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isLive ? 'LIVE' : 'Paused',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isLive
                          ? AppColors.openGreen
                          : AppColors.closedSlate,
                    ),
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

class _CameraPausedView extends StatelessWidget {
  const _CameraPausedView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.videocam_off_outlined,
              size: 32,
              color: AppColors.muted,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingHolidaysCard extends StatelessWidget {
  const _UpcomingHolidaysCard({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final upcoming = SgJbHolidayCalendar.upcoming(now, limit: 4);

    return Semantics(
      container: true,
      label: 'Upcoming Singapore and Johor public holidays',
      child: Container(
        key: const ValueKey('crossing-holidays-card'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.event_busy_rounded,
                  size: 18,
                  color: AppColors.terracotta,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'SG & Johor Public Holidays (Jam Alert)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Expect heavy Causeway & Tuas queues and higher spa demand on these dates.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.muted,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            ...upcoming.map((holiday) {
              final jamSoon = SgJbHolidayCalendar.isHighJamSoon(holiday, now);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            holiday.name,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          Text(
                            '${holiday.formattedDate} • ${holiday.region}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: jamSoon
                            ? AppColors.terracottaSoft
                            : AppColors.emeraldSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        jamSoon
                            ? 'High Jam Soon'
                            : (holiday.isLongWeekend
                                  ? 'Long Weekend'
                                  : 'Peak Day'),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: jamSoon
                              ? AppColors.terracotta
                              : AppColors.emerald,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _JbPaymentGuideCard extends StatelessWidget {
  const _JbPaymentGuideCard();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Johor Bahru payment and tipping guide',
      child: Container(
        key: const ValueKey('crossing-payment-guide'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.qr_code_2_rounded,
                  size: 18,
                  color: AppColors.emerald,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'JB Payment & Tipping Guide',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              '• DuitNow / Touch \'n Go QR: Accepted at most JB malls & spas (SG PayNow-DuitNow works via supported SG bank apps).',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.muted,
                height: 1.38,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '• Keep RM 30–50 cash per pax for lockers, Grab tips, or smaller neighborhood foot reflexology shops.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.muted,
                height: 1.38,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '• Tipping: Optional in JB — RM 10–20 is appreciated for great 90-min service.',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.muted,
                height: 1.38,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
