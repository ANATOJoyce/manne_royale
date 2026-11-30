import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

class MapBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blockPaint = Paint()..color = const Color(0xFFD0DFD0);

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke;

    final thinRoadPaint = Paint()
      ..color = const Color(0xFFF8FAF7)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Quartiers
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(5, 10, 65, 55),
        const Radius.circular(10),
      ),
      blockPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width - 75, 15, 65, 55),
        const Radius.circular(10),
      ),
      blockPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(5, 180, 65, 55),
        const Radius.circular(10),
      ),
      blockPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width - 75, 180, 65, 65),
        const Radius.circular(10),
      ),
      blockPaint,
    );

    // Routes
    final roads = [
      Path()
        ..moveTo(size.width * .20, 0)
        ..lineTo(size.width * .18, size.height),
      Path()
        ..moveTo(size.width * .43, 0)
        ..lineTo(size.width * .47, size.height),
      Path()
        ..moveTo(size.width * .76, 0)
        ..lineTo(size.width * .78, size.height),
      Path()
        ..moveTo(0, size.height * .28)
        ..lineTo(size.width, size.height * .30),
      Path()
        ..moveTo(0, size.height * .68)
        ..lineTo(size.width, size.height * .65),
    ];

    for (final road in roads) {
      canvas.drawPath(road, roadPaint);
      canvas.drawPath(road, thinRoadPaint);
    }

    // Itinéraire en pointillés
    final routePaint = Paint()
      ..color = AppColors.authGreen
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final route = Path()
      ..moveTo(54, 96)
      ..cubicTo(110, 105, 120, 165, size.width * .58, 165);

    final metrics = route.computeMetrics().first;

    for (double i = 0; i < 1; i += 0.08) {
      final start = metrics.length * i;
      final end = (start + metrics.length * 0.045).clamp(0.0, metrics.length);

      canvas.drawPath(metrics.extractPath(start, end), routePaint);
    }
  }

  @override
  bool shouldRepaint(covariant MapBackgroundPainter oldDelegate) => false;
}
