import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/spa.dart';
import '../theme/app_theme.dart';

class SpaArtworkBanner extends StatelessWidget {
  const SpaArtworkBanner({
    super.key,
    required this.spa,
    this.height = 148,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(20)),
    this.topTrailing,
    this.showAreaBadge = true,
  });

  final Spa spa;
  final double height;
  final BorderRadius borderRadius;
  final Widget? topTrailing;
  final bool showAreaBadge;

  @override
  Widget build(BuildContext context) {
    final baseColor = spa.accentColor;
    final darker = Color.lerp(baseColor, Colors.black, 0.28) ?? baseColor;
    final lighter =
        Color.lerp(baseColor, AppColors.terracotta, 0.34) ?? baseColor;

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
                  colors: [darker, baseColor, lighter],
                ),
              ),
            ),
            CustomPaint(
              painter: _BotanicalPatternPainter(seed: spa.id.hashCode),
            ),
            // Subtle bottom scrim for legibility
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.08),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.34),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.32),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Text(
                          spa.category,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      ?topTrailing,
                    ],
                  ),
                  if (showAreaBadge)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(999),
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
                              Text(
                                spa.area,
                                style: const TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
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
                            color: Colors.black.withValues(alpha: 0.42),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: AppColors.starAmber,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${spa.rating.toStringAsFixed(1)} (${spa.reviewCount})',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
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
}

class _BotanicalPatternPainter extends CustomPainter {
  const _BotanicalPatternPainter({required this.seed});

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final fillPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;

    final shift = ((seed % 7) - 3) * 14.0;
    final center = Offset(size.width * 0.82 + shift, size.height * 0.35);

    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(center, i * 26.0, ringPaint);
    }

    // Stylized botanical leaf arcs on right side
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi * 0.75 + i * 0.32;
      final petalCenter = Offset(
        center.dx + math.cos(angle) * 44,
        center.dy + math.sin(angle) * 44,
      );
      canvas.save();
      canvas.translate(petalCenter.dx, petalCenter.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 52, height: 22),
        fillPaint,
      );
      canvas.restore();
    }

    // Gentle wave along bottom
    final wavePath = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.62,
        size.width * 0.72,
        size.height * 0.86,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.95,
        size.width,
        size.height * 0.78,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(wavePath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _BotanicalPatternPainter oldDelegate) {
    return oldDelegate.seed != seed;
  }
}
