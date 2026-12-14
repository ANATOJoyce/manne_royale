import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/views/screens/livreur/ma_tournee_screen.dart';

class MaJourneeScreen extends StatefulWidget {
  const MaJourneeScreen({super.key});

  @override
  State<MaJourneeScreen> createState() => _MaJourneeScreenState();
}

class _MaJourneeScreenState extends State<MaJourneeScreen> {
  int _selectedIndex = 0;

  void _onNavigationTap(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            index == 1
                ? 'La page Support sera bientôt disponible.'
                : index == 2
                ? 'La page Activités sera bientôt disponible.'
                : 'La page Compte sera bientôt disponible.',
          ),
        ),
      );

      setState(() {
        _selectedIndex = 0;
      });
    }
  }

  void _scannerRepas() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Le scanner des repas sera bientôt disponible.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  const Positioned.fill(child: _MapBackground()),

                  Positioned(
                    top: 12,
                    left: 18,
                    right: 18,
                    child: Text(
                      'Ma Journée',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                  ),

                  Positioned(
                    top: 55,
                    left: 18,
                    right: 18,
                    child: _buildMealsCard(),
                  ),

                  const Positioned.fill(top: 145, child: _RoutePainterWidget()),

                  Positioned(
                    bottom: 20,
                    left: 18,
                    right: 18,
                    child: _buildScannerCard(),
                  ),
                ],
              ),
            ),

            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildMealsCard() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MaTourneeScreen()),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.olive,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '90 repas assignés',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
              ],
            ),
            SizedBox(height: 3),
            Text(
              'Pour votre tournée de livraison du jour',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScannerCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 230,
          child: ElevatedButton.icon(
            onPressed: _scannerRepas,
            icon: const Icon(
              Icons.qr_code_scanner,
              color: Colors.white,
              size: 20,
            ),
            label: const Text(
              'Scanner les repas',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.olive,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.olive,
            borderRadius: BorderRadius.circular(7),
          ),
          child: const Text(
            'Heure de fin estimée : 25 minutes',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigation() {
    final items = [
      _NavigationItem(Icons.home_rounded, 'Accueil'),
      _NavigationItem(Icons.headset_mic_outlined, 'Support'),
      _NavigationItem(Icons.calendar_month_outlined, 'Activités'),
      _NavigationItem(Icons.person_outline, 'Compte'),
    ];

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final selected = _selectedIndex == index;

          return InkWell(
            onTap: () => _onNavigationTap(index),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    item.icon,
                    size: 21,
                    color: selected ? AppColors.olive : AppColors.muted,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: selected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: selected ? AppColors.olive : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavigationItem {
  final IconData icon;
  final String label;

  const _NavigationItem(this.icon, this.label);
}

class _MapBackground extends StatelessWidget {
  const _MapBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _MapPainter(), child: const SizedBox.expand());
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFE8F0E9);
    canvas.drawRect(Offset.zero & size, background);

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 13
      ..style = PaintingStyle.stroke;

    final thinRoad = Paint()
      ..color = const Color(0xFFD4E1D5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path1 = Path()
      ..moveTo(size.width * 0.12, 0)
      ..lineTo(size.width * 0.15, size.height);

    final path2 = Path()
      ..moveTo(size.width * 0.52, 0)
      ..lineTo(size.width * 0.57, size.height);

    final path3 = Path()
      ..moveTo(size.width * 0.84, 0)
      ..lineTo(size.width * 0.82, size.height);

    final path4 = Path()
      ..moveTo(0, size.height * 0.25)
      ..lineTo(size.width, size.height * 0.28);

    final path5 = Path()
      ..moveTo(0, size.height * 0.56)
      ..lineTo(size.width, size.height * 0.54);

    final path6 = Path()
      ..moveTo(0, size.height * 0.83)
      ..lineTo(size.width, size.height * 0.80);

    for (final path in [path1, path2, path3, path4, path5, path6]) {
      canvas.drawPath(path, road);
      canvas.drawPath(path, thinRoad);
    }

    final blockPaint = Paint()..color = const Color(0xFFD1E0D2);

    final blocks = [
      Rect.fromLTWH(size.width * 0.04, size.height * 0.08, 35, 42),
      Rect.fromLTWH(size.width * 0.22, size.height * 0.31, 45, 35),
      Rect.fromLTWH(size.width * 0.68, size.height * 0.34, 55, 43),
      Rect.fromLTWH(size.width * 0.07, size.height * 0.68, 48, 42),
      Rect.fromLTWH(size.width * 0.66, size.height * 0.70, 65, 48),
    ];

    for (final rect in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(7)),
        blockPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoutePainterWidget extends StatelessWidget {
  const _RoutePainterWidget();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RoutePainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final routePaint = Paint()
      ..color = AppColors.olive
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final route = Path()
      ..moveTo(size.width * 0.26, size.height * 0.10)
      ..cubicTo(
        size.width * 0.40,
        size.height * 0.16,
        size.width * 0.47,
        size.height * 0.28,
        size.width * 0.61,
        size.height * 0.38,
      );

    _drawDashedPath(canvas, route, routePaint);

    final startPaint = Paint()..color = Colors.blue;

    canvas.drawCircle(
      Offset(size.width * 0.26, size.height * 0.10),
      5,
      Paint()..color = Colors.white,
    );

    canvas.drawCircle(
      Offset(size.width * 0.26, size.height * 0.10),
      3,
      startPaint,
    );

    final destination = Offset(size.width * 0.61, size.height * 0.38);

    final pinPaint = Paint()..color = AppColors.olive;

    canvas.drawCircle(destination, 10, pinPaint);

    final triangle = Path()
      ..moveTo(destination.dx - 7, destination.dy + 5)
      ..lineTo(destination.dx + 7, destination.dy + 5)
      ..lineTo(destination.dx, destination.dy + 17)
      ..close();

    canvas.drawPath(triangle, pinPaint);

    canvas.drawCircle(destination, 3, Paint()..color = Colors.white);
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        final end = (distance + 6).clamp(0.0, metric.length);

        canvas.drawPath(metric.extractPath(distance, end), paint);

        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
