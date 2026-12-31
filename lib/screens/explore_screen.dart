import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/exchange_rate.dart';
import '../models/spa.dart';
import '../state/exchange_rate_controller.dart';
import '../state/spa_directory_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/app_info_sheet.dart';
import '../widgets/exchange_rate_card.dart';
import '../widgets/spa_ad_banner.dart';
import '../widgets/spa_artwork_banner.dart';
import '../widgets/spa_card.dart';
import 'spa_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.controller,
    this.exchangeController,
    this.onOpenCrossings,
    this.enableWelcomePrompt = false,
  });

  final SpaDirectoryController controller;
  final ExchangeRateController? exchangeController;
  final VoidCallback? onOpenCrossings;
  final bool enableWelcomePrompt;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final TextEditingController _searchController;
  bool _didShowWelcomeThisSession = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.searchQuery,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.exchangeController?.ensureLoaded();
      if (widget.enableWelcomePrompt &&
          !widget.controller.hasSeenWelcome &&
          !_didShowWelcomeThisSession) {
        _didShowWelcomeThisSession = true;
        _showWelcomeSheet();
      }
    });
  }

  Future<void> _showWelcomeSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surfaceCard,
      builder: (sheetContext) {
        return SafeArea(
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
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.spa_rounded,
                            size: 36,
                            color: AppColors.emerald,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome to JB SPALAH!',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              'Your SG ↔ JB spa & wellness companion',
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
                  const SizedBox(height: 14),
                  const Text(
                    '• Check live Causeway & Tuas traffic cameras before crossing.\n'
                    '• Convert MYR ⇄ SGD and estimate 1–4 pax spa costs.\n'
                    '• Indicative prices & hours — confirm slots directly via WhatsApp or phone.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.ink,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('welcome-dismiss-btn'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: () {
                        widget.controller.markWelcomeSeen();
                        Navigator.of(sheetContext).pop();
                      },
                      child: const Text(
                        "Got it, let's explore",
                        style: TextStyle(fontWeight: FontWeight.w700),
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
    await widget.controller.markWelcomeSeen();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSpaDetail(Spa spa) {
    widget.controller.recordRecentlyViewed(spa.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SpaDetailScreen(
          spa: spa,
          controller: widget.controller,
          exchangeController: widget.exchangeController,
        ),
      ),
    );
  }

  Future<void> _showSortSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surfaceCard,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sort Johor Bahru spas',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                ...SpaSortOption.values.map((option) {
                  final selected = widget.controller.sortOption == option;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected ? AppColors.emerald : AppColors.muted,
                    ),
                    title: Text(
                      option.label,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.ink,
                      ),
                    ),
                    onTap: () {
                      widget.controller.setSortOption(option);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showCategorySheet() async {
    final categories = widget.controller.availableCategories;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surfaceCard,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter by treatment style',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                ...categories.map((category) {
                  final selected =
                      widget.controller.selectedCategory == category;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: selected ? AppColors.emerald : AppColors.muted,
                    ),
                    title: Text(
                      category,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.ink,
                      ),
                    ),
                    onTap: () {
                      widget.controller.selectCategory(category);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showCrossingRouteSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surfaceCard,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter by SG ↔ JB checkpoint route',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                ...SpaCrossingFilter.values.map((route) {
                  final selected = widget.controller.crossingFilter == route;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected ? AppColors.emerald : AppColors.muted,
                    ),
                    title: Text(
                      route.label,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      switch (route) {
                        SpaCrossingFilter.all => 'All 7 Johor Bahru districts',
                        SpaCrossingFilter.causeway =>
                          'JB City Centre, Southkey, Molek & Mount Austin',
                        SpaCrossingFilter.tuas =>
                          'Bukit Indah, Eco Botanic & Skudai / Sutera',
                      },
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    onTap: () {
                      widget.controller.setCrossingFilter(route);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAccessSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surfaceCard,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter by access & room type',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                ...SpaAccessFilter.values.map((option) {
                  final selected = widget.controller.accessFilter == option;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected ? AppColors.emerald : AppColors.muted,
                    ),
                    title: Text(
                      option.label,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.ink,
                      ),
                    ),
                    onTap: () {
                      widget.controller.setAccessFilter(option);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showBudgetSheet() async {
    final options = <int?>[null, ...SpaDirectoryController.budgetCapOptions];
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surfaceCard,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter by starting price budget',
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                ...options.map((cap) {
                  final selected = widget.controller.maxBudgetRm == cap;
                  final label = cap == null ? 'Any Budget' : 'Under RM $cap';
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected ? AppColors.emerald : AppColors.muted,
                    ),
                    title: Text(
                      label,
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: AppColors.ink,
                      ),
                    ),
                    onTap: () {
                      widget.controller.setMaxBudgetRm(cap);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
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
        final controller = widget.controller;
        final fx =
            widget.exchangeController?.snapshot ??
            const ExchangeRateSnapshot(
              sgdToMyr: ExchangeRateSnapshot.defaultSgdToMyr,
            );
        final areas = controller.availableAreas;
        final spas = controller.filteredSpas;
        final screenWidth = MediaQuery.sizeOf(context).width;
        final useGrid = screenWidth >= 720;
        final openCount = controller.allSpas.where((s) => s.isOpenAt()).length;
        final featuredSpas = controller.allSpas
            .where((s) => s.rating >= 4.5)
            .take(4)
            .toList(growable: false);
        final showSpotlight =
            !controller.hasActiveFilters && featuredSpas.isNotEmpty;

        if (controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.emerald),
          );
        }

        if (controller.errorMessage != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 44,
                    color: AppColors.terracotta,
                  ),
                  const SizedBox(height: 12),
                  Text(controller.errorMessage!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: controller.loadSpas,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return SafeArea(
          child: Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    // Joyful Sunlit Tropical Hero Card
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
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
                                    color: AppColors.emerald.withValues(
                                      alpha: 0.26,
                                    ),
                                    blurRadius: 18,
                                    offset: const Offset(0, 7),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.18,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.location_on_rounded,
                                                size: 14,
                                                color: Color(0xFFFFE082),
                                              ),
                                              SizedBox(width: 4),
                                              Flexible(
                                                child: Text(
                                                  'Johor Bahru, MY',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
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
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFE082)
                                                  .withValues(alpha: 0.24),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                color: const Color(0xFFFFE082)
                                                    .withValues(alpha: 0.55),
                                              ),
                                            ),
                                            child: Text(
                                              '$openCount open now',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFFFF3CC),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Material(
                                            color: Colors.white.withValues(
                                              alpha: 0.18,
                                            ),
                                            shape: const CircleBorder(),
                                            child: InkWell(
                                              customBorder:
                                                  const CircleBorder(),
                                              onTap: () =>
                                                  showAppInfoAndPrivacySheet(
                                                    context,
                                                  ),
                                              child: const Padding(
                                                padding: EdgeInsets.all(6),
                                                child: Icon(
                                                  Icons.info_outline_rounded,
                                                  size: 16,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.45,
                                            ),
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.14,
                                              ),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          child: Image.asset(
                                            'assets/images/jb_spalah_logo.png',
                                            width: 58,
                                            height: 58,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                Container(
                                                  width: 58,
                                                  height: 58,
                                                  color:
                                                      AppColors.emeraldBright,
                                                  child: const Icon(
                                                    Icons.spa_rounded,
                                                    color: Colors.white,
                                                    size: 28,
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'JB SPALAH',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                    color: Colors.white,
                                                    letterSpacing: -0.5,
                                                  ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Happy weekend spa picks, mineral onsens & late-night reflexology across 7 JB districts.',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.white.withValues(
                                                  alpha: 0.90,
                                                ),
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _searchController,
                              onChanged: controller.setSearchQuery,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: 'Search spa, Mount Austin, Thai, couples...',
                                hintStyle: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 14,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  color: AppColors.emerald,
                                ),
                                suffixIcon: controller.searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.close_rounded),
                                        tooltip: 'Clear search',
                                        onPressed: () {
                                          _searchController.clear();
                                          controller.setSearchQuery('');
                                        },
                                      )
                                    : null,
                              ),
                            ),
                            if (widget.exchangeController != null) ...[
                              const SizedBox(height: 12),
                              Material(
                                color: AppColors.surfaceCard,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => showExchangeRateConverterSheet(
                                    context,
                                    widget.exchangeController!,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: AppColors.terracottaSoft,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.currency_exchange_rounded,
                                            size: 18,
                                            color: AppColors.terracottaInk,
                                          ),
                                        ),
                                        const SizedBox(width: 11),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '1 SGD = RM ${fx.sgdToMyr.toStringAsFixed(2)}  •  1 MYR = S\$ ${fx.myrToSgd.toStringAsFixed(2)}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.ink,
                                                ),
                                              ),
                                              const SizedBox(height: 1),
                                              const Text(
                                                'Tap to convert MYR ⇄ SGD & SGD ⇄ MYR',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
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
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.terracottaSoft,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: const Text(
                                            'Convert',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.terracottaInk,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            if (widget.onOpenCrossings != null) ...[
                              const SizedBox(height: 10),
                              Material(
                                color: AppColors.surfaceCard,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: const BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: widget.onOpenCrossings,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: AppColors.emeraldSoft,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.traffic_outlined,
                                            size: 18,
                                            color: AppColors.emerald,
                                          ),
                                        ),
                                        const SizedBox(width: 11),
                                        const Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Causeway & Tuas Live Cams',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.ink,
                                                ),
                                              ),
                                              SizedBox(height: 1),
                                              Text(
                                                'Check SG ↔ JB border before heading to your spa',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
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
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.emeraldSoft,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: const Text(
                                            'Check',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.emerald,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    // Goal-Based Quick Match Strip
                    SliverToBoxAdapter(
                      child: Padding(
                        key: const ValueKey('explore-quick-goal-strip'),
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'What do you need today?',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 44,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: SpaQuickGoal.values.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final goal = SpaQuickGoal.values[index];
                                  final active = controller.quickGoal == goal;
                                  return ChoiceChip(
                                    key: ValueKey('quick-goal-${goal.name}'),
                                    label: Text(goal.label),
                                    selected: active,
                                    showCheckmark: false,
                                    labelStyle: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: active
                                          ? Colors.white
                                          : AppColors.ink,
                                    ),
                                    selectedColor: AppColors.emeraldDark,
                                    backgroundColor: AppColors.surfaceCard,
                                    onSelected: (_) =>
                                        controller.applyQuickGoal(goal),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Area Filter Chips
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 42,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: areas.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final area = areas[index];
                            final selected = controller.selectedArea == area;
                            return ChoiceChip(
                              label: Text(area),
                              selected: selected,
                              showCheckmark: false,
                              labelStyle: TextStyle(
                                color: selected ? Colors.white : AppColors.ink,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              selectedColor: AppColors.emerald,
                              backgroundColor: AppColors.surfaceCard,
                              onSelected: (_) => controller.selectArea(area),
                            );
                          },
                        ),
                      ),
                    ),
                    // Secondary Filter & Sort Bar
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            FilterChip(
                              label: const Text('Open Now'),
                              selected: controller.openNowOnly,
                              showCheckmark: false,
                              avatar: Icon(
                                Icons.schedule_rounded,
                                size: 16,
                                color: controller.openNowOnly
                                    ? Colors.white
                                    : AppColors.emerald,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: controller.openNowOnly
                                    ? Colors.white
                                    : AppColors.ink,
                              ),
                              selectedColor: AppColors.emerald,
                              onSelected: (_) => controller.toggleOpenNowOnly(),
                            ),
                            FilterChip(
                              label: const Text('Open Late'),
                              selected: controller.openLateOnly,
                              showCheckmark: false,
                              avatar: Icon(
                                Icons.nightlight_round,
                                size: 15,
                                color: controller.openLateOnly
                                    ? Colors.white
                                    : AppColors.terracottaInk,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: controller.openLateOnly
                                    ? Colors.white
                                    : AppColors.ink,
                              ),
                              selectedColor: AppColors.terracottaInk,
                              onSelected: (_) =>
                                  controller.toggleOpenLateOnly(),
                            ),
                            FilterChip(
                              key: const ValueKey('explore-indoor-chip'),
                              label: const Text('Indoor / Mall'),
                              selected: controller.indoorMallOnly,
                              showCheckmark: false,
                              avatar: Icon(
                                Icons.storefront_rounded,
                                size: 15,
                                color: controller.indoorMallOnly
                                    ? Colors.white
                                    : AppColors.emerald,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: controller.indoorMallOnly
                                    ? Colors.white
                                    : AppColors.ink,
                              ),
                              selectedColor: AppColors.emerald,
                              onSelected: (_) =>
                                  controller.toggleIndoorMallOnly(),
                            ),
                            FilterChip(
                              key: const ValueKey('explore-unvisited-chip'),
                              label: const Text('New to Me'),
                              selected: controller.unvisitedOnly,
                              showCheckmark: false,
                              avatar: Icon(
                                Icons.explore_outlined,
                                size: 15,
                                color: controller.unvisitedOnly
                                    ? Colors.white
                                    : AppColors.emerald,
                              ),
                              labelStyle: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: controller.unvisitedOnly
                                    ? Colors.white
                                    : AppColors.ink,
                              ),
                              selectedColor: AppColors.emerald,
                              onSelected: (_) =>
                                  controller.toggleUnvisitedOnly(),
                            ),
                            ActionChip(
                              avatar: Icon(
                                Icons.directions_car_outlined,
                                size: 16,
                                color:
                                    controller.crossingFilter ==
                                        SpaCrossingFilter.all
                                    ? AppColors.emerald
                                    : AppColors.emeraldDark,
                              ),
                              label: Text(
                                controller.crossingFilter.label,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              backgroundColor:
                                  controller.crossingFilter ==
                                      SpaCrossingFilter.all
                                  ? AppColors.surfaceCard
                                  : AppColors.emeraldSoft,
                              onPressed: _showCrossingRouteSheet,
                            ),
                            ActionChip(
                              avatar: const Icon(
                                Icons.payments_outlined,
                                size: 16,
                                color: AppColors.emerald,
                              ),
                              label: Text(
                                controller.maxBudgetRm == null
                                    ? 'Any Budget'
                                    : 'Under RM ${controller.maxBudgetRm}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              backgroundColor: controller.maxBudgetRm == null
                                  ? AppColors.surfaceCard
                                  : AppColors.terracottaSoft,
                              onPressed: _showBudgetSheet,
                            ),
                            ActionChip(
                              avatar: const Icon(
                                Icons.directions_walk_rounded,
                                size: 16,
                                color: AppColors.emerald,
                              ),
                              label: Text(
                                controller.accessFilter.label,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              backgroundColor:
                                  controller.accessFilter == SpaAccessFilter.all
                                  ? AppColors.surfaceCard
                                  : AppColors.emeraldSoft,
                              onPressed: _showAccessSheet,
                            ),
                            ActionChip(
                              avatar: const Icon(
                                Icons.spa_outlined,
                                size: 16,
                                color: AppColors.emerald,
                              ),
                              label: Text(
                                controller.selectedCategory,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              backgroundColor:
                                  controller.selectedCategory ==
                                      SpaDirectoryController.allCategoriesLabel
                                  ? AppColors.surfaceCard
                                  : AppColors.emeraldSoft,
                              onPressed: _showCategorySheet,
                            ),
                            ActionChip(
                              avatar: const Icon(
                                Icons.swap_vert_rounded,
                                size: 16,
                                color: AppColors.emerald,
                              ),
                              label: Text(
                                controller.sortOption.label,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                              onPressed: _showSortSheet,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Editor's Picks Horizontal Spotlight (when browsing all)
                    if (showSpotlight)
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 12, 16, 10),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 17,
                                    color: AppColors.terracotta,
                                  ),
                                  SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Featured in Johor Bahru',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 234,
                              child: ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                scrollDirection: Axis.horizontal,
                                itemCount: featuredSpas.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (context, index) {
                                  final spa = featuredSpas[index];
                                  final photoUrl = controller
                                      .resolvedPhotoUrlFor(spa);
                                  if (spa.photoResourceName != null &&
                                      photoUrl == null) {
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                          controller.ensurePhotoLoaded(spa);
                                        });
                                  }
                                  return _SpotlightSpaCard(
                                    spa: spa,
                                    imageUrl: photoUrl,
                                    imageBytes: controller.customPhotoBytesFor(
                                      spa.id,
                                    ),
                                    exchangeRate: fx,
                                    onTap: () => _openSpaDetail(spa),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (controller.recentlyViewedSpas.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          key: const ValueKey('recently-viewed-strip'),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Recently Viewed',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 44,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount:
                                      controller.recentlyViewedSpas.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 8),
                                  itemBuilder: (context, index) {
                                    final recent =
                                        controller.recentlyViewedSpas[index];
                                    return ActionChip(
                                      avatar: const Icon(
                                        Icons.history_rounded,
                                        size: 16,
                                        color: AppColors.emerald,
                                      ),
                                      backgroundColor: AppColors.surfaceCard,
                                      label: Text(
                                        recent.name,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                      onPressed: () => _openSpaDetail(recent),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Results Summary Row
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '${spas.length} ${spas.length == 1 ? 'spa' : 'spas'} found',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            ),
                            if (controller.allSpas.isNotEmpty)
                              Container(
                                key: const ValueKey('explore-progress-pill'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.emeraldSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${controller.visitedCount}/${controller.allSpas.length} Explored',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.emeraldDark,
                                  ),
                                ),
                              ),
                            if (controller.hasActiveFilters)
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  controller.resetFilters();
                                },
                                child: const Text(
                                  'Reset filters',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (spas.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: const BoxDecoration(
                                    color: AppColors.emeraldSoft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.search_off_rounded,
                                    size: 36,
                                    color: AppColors.emerald,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'No matching spas in Johor Bahru',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Try clearing your search or switching to All Areas.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.muted),
                                ),
                                const SizedBox(height: 16),
                                FilledButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    controller.resetFilters();
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.emerald,
                                  ),
                                  child: const Text('Show All JB Spas'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else if (useGrid)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        sliver: SliverList.separated(
                          itemCount: (spas.length / 2).ceil(),
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, rowIndex) {
                            final left = spas[rowIndex * 2];
                            final leftPhoto = controller.resolvedPhotoUrlFor(
                              left,
                            );
                            if (left.photoResourceName != null &&
                                leftPhoto == null) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                controller.ensurePhotoLoaded(left);
                              });
                            }
                            final rightIndex = rowIndex * 2 + 1;
                            final right = rightIndex < spas.length
                                ? spas[rightIndex]
                                : null;
                            final rightPhoto = right != null
                                ? controller.resolvedPhotoUrlFor(right)
                                : null;
                            if (right != null &&
                                right.photoResourceName != null &&
                                rightPhoto == null) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                controller.ensurePhotoLoaded(right);
                              });
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: SpaCard(
                                    spa: left,
                                    imageUrl: leftPhoto,
                                    imageBytes: controller.customPhotoBytesFor(
                                      left.id,
                                    ),
                                    exchangeRate: fx,
                                    isFavorite: controller.isFavorite(left.id),
                                    isVisited: controller.isVisited(left.id),
                                    personalRating: controller
                                        .personalRatingFor(left.id),
                                    onTap: () => _openSpaDetail(left),
                                    onToggleFavorite: () =>
                                        controller.toggleFavorite(left.id),
                                    onLocateOnMap: () =>
                                        controller.focusSpaOnMap(left),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: right == null
                                      ? const SizedBox.shrink()
                                      : SpaCard(
                                          spa: right,
                                          imageUrl: rightPhoto,
                                          imageBytes: controller
                                              .customPhotoBytesFor(right.id),
                                          exchangeRate: fx,
                                          isFavorite: controller.isFavorite(
                                            right.id,
                                          ),
                                          isVisited: controller.isVisited(
                                            right.id,
                                          ),
                                          personalRating: controller
                                              .personalRatingFor(right.id),
                                          onTap: () => _openSpaDetail(right),
                                          onToggleFavorite: () => controller
                                              .toggleFavorite(right.id),
                                          onLocateOnMap: () =>
                                              controller.focusSpaOnMap(right),
                                        ),
                                ),
                              ],
                            );
                          },
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        sliver: SliverList.separated(
                          itemCount: spas.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final spa = spas[index];
                            final photoUrl = controller.resolvedPhotoUrlFor(
                              spa,
                            );
                            if (spa.photoResourceName != null &&
                                photoUrl == null) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                controller.ensurePhotoLoaded(spa);
                              });
                            }
                            return SpaCard(
                              spa: spa,
                              imageUrl: photoUrl,
                              imageBytes: controller.customPhotoBytesFor(
                                spa.id,
                              ),
                              exchangeRate: fx,
                              isFavorite: controller.isFavorite(spa.id),
                              isVisited: controller.isVisited(spa.id),
                              personalRating: controller.personalRatingFor(
                                spa.id,
                              ),
                              onTap: () => _openSpaDetail(spa),
                              onToggleFavorite: () =>
                                  controller.toggleFavorite(spa.id),
                              onLocateOnMap: () =>
                                  controller.focusSpaOnMap(spa),
                            );
                          },
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        child: Center(
                          child: TextButton(
                            onPressed: () =>
                                showAppInfoAndPrivacySheet(context),
                            child: const Text(
                              'JB SPALAH • OK Lah App Studio • Privacy & Data Info',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SpaAdBanner(),
            ],
          ),
        );
      },
    );
  }
}

class _SpotlightSpaCard extends StatelessWidget {
  const _SpotlightSpaCard({
    required this.spa,
    required this.onTap,
    required this.exchangeRate,
    this.imageUrl,
    this.imageBytes,
  });

  final Spa spa;
  final VoidCallback onTap;
  final ExchangeRateSnapshot exchangeRate;
  final String? imageUrl;
  final Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) {
    final sgdMin = exchangeRate.formatSgdFromMyr(spa.minPriceRm, decimals: 0);
    return SizedBox(
      width: 268,
      child: Card(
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
                height: 118,
                showFeaturedRibbon: true,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spa.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      spa.neighborhood,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'From RM ${spa.minPriceRm} (≈ S\$ $sgdMin)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.emerald,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (spa.highlights.isNotEmpty)
                          Flexible(
                            child: Text(
                              spa.highlights.first,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.terracottaInk,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
