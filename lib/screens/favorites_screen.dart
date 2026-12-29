import 'package:material_ui/material_ui.dart';

import '../models/spa.dart';
import '../state/exchange_rate_controller.dart';
import '../state/spa_directory_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/spa_card.dart';
import 'spa_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.controller,
    this.exchangeController,
  });

  final SpaDirectoryController controller;
  final ExchangeRateController? exchangeController;

  void _openDetail(BuildContext context, Spa spa) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SpaDetailScreen(
          spa: spa,
          controller: controller,
          exchangeController: exchangeController,
        ),
      ),
    );
  }

  Future<void> _removeWithUndo(BuildContext context, Spa spa) async {
    await controller.toggleFavorite(spa.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${spa.name} from saved spas'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => controller.toggleFavorite(spa.id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final Listenable listenable = exchangeController != null
        ? Listenable.merge([controller, exchangeController!])
        : controller;

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final favorites = controller.favoriteSpas;
        final areasCount = favorites.map((s) => s.area).toSet().length;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Saved Spas',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              if (favorites.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${favorites.length} saved',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emerald,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: favorites.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: const BoxDecoration(
                            color: AppColors.emeraldSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.favorite_border_rounded,
                            size: 40,
                            color: AppColors.emerald,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No saved spas yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tap the heart on any Johor Bahru spa to shortlist spots for your next massage or weekend trip.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.muted, height: 1.4),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => controller.setTabIndex(0),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.emerald,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.explore_outlined),
                          label: const Text(
                            'Browse JB Spas',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: favorites.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.bookmark_added_outlined,
                              size: 18,
                              color: AppColors.emerald,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${favorites.length} ${favorites.length == 1 ? 'spa' : 'spas'} shortlisted across $areasCount ${areasCount == 1 ? 'area' : 'areas'} in Johor Bahru',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final spa = favorites[index - 1];
                    final photoUrl = controller.resolvedPhotoUrlFor(spa);
                    if (spa.photoResourceName != null && photoUrl == null) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        controller.ensurePhotoLoaded(spa);
                      });
                    }
                    return SpaCard(
                      spa: spa,
                      imageUrl: photoUrl,
                      imageBytes: controller.customPhotoBytesFor(spa.id),
                      exchangeRate: exchangeController?.snapshot,
                      isFavorite: true,
                      onTap: () => _openDetail(context, spa),
                      onToggleFavorite: () => _removeWithUndo(context, spa),
                      onLocateOnMap: () => controller.focusSpaOnMap(spa),
                    );
                  },
                ),
        );
      },
    );
  }
}
