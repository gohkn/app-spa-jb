import 'package:material_ui/material_ui.dart';

import '../models/spa.dart';
import '../state/spa_directory_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/spa_card.dart';
import 'spa_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.controller});

  final SpaDirectoryController controller;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSpaDetail(Spa spa) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            SpaDetailScreen(spa: spa, controller: widget.controller),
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final areas = controller.availableAreas;
        final spas = controller.filteredSpas;
        final screenWidth = MediaQuery.sizeOf(context).width;
        final useGrid = screenWidth >= 720;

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
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 14,
                                  color: AppColors.emerald,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Johor Bahru, MY',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.emerald,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.terracottaSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${controller.allSpas.length} Sample Spots',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF8B5832),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'JB Spa Guide',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                              letterSpacing: -0.4,
                            ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Find Thai sanctuaries, private onsens, urut & reflexology lounges around Johor Bahru.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.muted,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _searchController,
                        onChanged: controller.setSearchQuery,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText:
                              'Search spa, Mount Austin, Thai, couples...',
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
              // Results Summary Row
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${spas.length} ${spas.length == 1 ? 'spa' : 'spas'} found',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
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
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: (spas.length / 2).ceil(),
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, rowIndex) {
                      final left = spas[rowIndex * 2];
                      final rightIndex = rowIndex * 2 + 1;
                      final right = rightIndex < spas.length
                          ? spas[rightIndex]
                          : null;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: SpaCard(
                              spa: left,
                              isFavorite: controller.isFavorite(left.id),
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
                                    isFavorite: controller.isFavorite(right.id),
                                    onTap: () => _openSpaDetail(right),
                                    onToggleFavorite: () =>
                                        controller.toggleFavorite(right.id),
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
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: spas.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final spa = spas[index];
                      return SpaCard(
                        spa: spa,
                        isFavorite: controller.isFavorite(spa.id),
                        onTap: () => _openSpaDetail(spa),
                        onToggleFavorite: () =>
                            controller.toggleFavorite(spa.id),
                        onLocateOnMap: () => controller.focusSpaOnMap(spa),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
