import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/spa.dart';
import '../theme/app_theme.dart';

class SpaArtworkBanner extends StatelessWidget {
  const SpaArtworkBanner({
    super.key,
    required this.spa,
    this.imageUrl,
    this.imageBytes,
    this.height = 152,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(22)),
    this.topTrailing,
    this.showAreaBadge = true,
    this.showFeaturedRibbon = false,
  });

  final Spa spa;
  final String? imageUrl;
  final Uint8List? imageBytes;
  final double height;
  final BorderRadius borderRadius;
  final Widget? topTrailing;
  final bool showAreaBadge;
  final bool showFeaturedRibbon;

  @override
  Widget build(BuildContext context) {
    final baseColor = spa.accentColor;
    final darker =
        Color.lerp(baseColor, AppColors.emeraldDark, 0.22) ?? baseColor;
    final warmGlow =
        Color.lerp(baseColor, AppColors.goldWarm, 0.50) ?? baseColor;
    final safeImageUrl = Spa.sanitizeHttpsUrl(imageUrl ?? spa.imageUrl);
    final safeAssetPath = Spa.sanitizeAssetImagePath(spa.assetImage);

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: const [0.0, 0.54, 1.0],
                  colors: [darker, baseColor, warmGlow],
                ),
              ),
            ),
            // Warm radial sun/lantern glow
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.70, -0.34),
                  radius: 0.98,
                  colors: [
                    AppColors.goldWarm.withValues(alpha: 0.36),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            CustomPaint(
              painter: _CategoryBotanicalPainter(
                category: spa.category,
                seed: spa.id.hashCode,
              ),
            ),
            if (imageBytes != null)
              Image.memory(
                imageBytes!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              )
            else if (safeImageUrl != null)
              Image.network(
                safeImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded) return child;
                  return AnimatedOpacity(
                    opacity: frame == null ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 260),
                    child: child,
                  );
                },
              )
            else if (safeAssetPath != null)
              Image.asset(
                safeAssetPath,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            // Bottom legibility scrim
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.14),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.42),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(height <= 110 ? 10 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: height <= 110 ? 8 : 10,
                                  vertical: height <= 110 ? 3 : 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.34),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _iconForCategory(spa.category),
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        spa.category,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (showFeaturedRibbon && spa.rating >= 4.8)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: height <= 110 ? 8 : 9,
                                    vertical: height <= 110 ? 3 : 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.goldWarm.withValues(
                                      alpha: 0.92,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    'Top Pick',
                                    style: TextStyle(
                                      color: AppColors.emeraldDark,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ?topTrailing,
                    ],
                  ),
                  if (showAreaBadge)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: height <= 110 ? 8 : 10,
                              vertical: height <= 110 ? 3 : 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  size: 14,
                                  color: AppColors.emerald,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    spa.area,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.ink,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: height <= 110 ? 8 : 10,
                            vertical: height <= 110 ? 3 : 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.48),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: AppColors.starAmber,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${spa.rating.toStringAsFixed(1)} (${spa.reviewCount})',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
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
          ],
        ),
      ),
    );
  }

  static IconData _iconForCategory(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('onsen')) return Icons.hot_tub_rounded;
    if (lower.contains('reflexology')) return Icons.self_improvement_rounded;
    if (lower.contains('aroma')) return Icons.water_drop_outlined;
    if (lower.contains('urut')) return Icons.local_florist_outlined;
    if (lower.contains('balinese')) return Icons.eco_outlined;
    return Icons.spa_outlined;
  }
}

class _CategoryBotanicalPainter extends CustomPainter {
  const _CategoryBotanicalPainter({required this.category, required this.seed});

  final String category;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final fillPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    final accentFill = Paint()
      ..color = AppColors.goldWarm.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    final lower = category.toLowerCase();
    final center = Offset(size.width * 0.80, size.height * 0.42);

    if (lower.contains('onsen')) {
      // Concentric water ripples + rising steam curves
      for (var i = 1; i <= 5; i++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(size.width * 0.78, size.height * 0.72),
            width: i * 42.0,
            height: i * 16.0,
          ),
          strokePaint,
        );
      }
      for (var i = 0; i < 3; i++) {
        final x = size.width * (0.68 + i * 0.09);
        final steam = Path()
          ..moveTo(x, size.height * 0.68)
          ..cubicTo(
            x - 14,
            size.height * 0.50,
            x + 14,
            size.height * 0.34,
            x - 4,
            size.height * 0.14,
          );
        canvas.drawPath(steam, strokePaint);
      }
    } else if (lower.contains('urut')) {
      // Heritage arch silhouette + spice flower symmetry
      for (var i = 0; i < 3; i++) {
        final archW = 54.0 + i * 28.0;
        final archRect = Rect.fromCenter(
          center: Offset(center.dx, size.height * 0.64),
          width: archW,
          height: archW * 1.15,
        );
        canvas.drawArc(archRect, math.pi, math.pi, false, strokePaint);
      }
      for (var i = 0; i < 6; i++) {
        final angle = i * (math.pi / 3);
        canvas.save();
        canvas.translate(
          center.dx + math.cos(angle) * 20,
          size.height * 0.56 + math.sin(angle) * 20,
        );
        canvas.rotate(angle);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 28, height: 11),
          accentFill,
        );
        canvas.restore();
      }
    } else if (lower.contains('reflexology')) {
      // Zen stone cairn + vertical bamboo stalks
      for (var i = 0; i < 3; i++) {
        final x = size.width * (0.66 + i * 0.08);
        canvas.drawLine(Offset(x, 0), Offset(x - 6, size.height), strokePaint);
      }
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.82, size.height * 0.72),
          width: 68,
          height: 26,
        ),
        fillPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.82, size.height * 0.54),
          width: 48,
          height: 20,
        ),
        accentFill,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.82, size.height * 0.40),
          width: 30,
          height: 15,
        ),
        fillPaint,
      );
    } else {
      // Lotus / Frangipani petals & radiating sanctuary rings
      for (var i = 1; i <= 4; i++) {
        canvas.drawCircle(center, i * 26.0, strokePaint);
      }
      final shift = ((seed % 5) - 2) * 0.08;
      for (var i = 0; i < 6; i++) {
        final angle = -math.pi * 0.85 + i * 0.34 + shift;
        final petalCenter = Offset(
          center.dx + math.cos(angle) * 42,
          center.dy + math.sin(angle) * 42,
        );
        canvas.save();
        canvas.translate(petalCenter.dx, petalCenter.dy);
        canvas.rotate(angle);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 54, height: 22),
          i.isEven ? fillPaint : accentFill,
        );
        canvas.restore();
      }
    }

    // Soft rolling silk wave along bottom
    final wavePath = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.34,
        size.height * 0.62,
        size.width * 0.70,
        size.height * 0.86,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.96,
        size.width,
        size.height * 0.78,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(wavePath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _CategoryBotanicalPainter oldDelegate) {
    return oldDelegate.category != category || oldDelegate.seed != seed;
  }
}
