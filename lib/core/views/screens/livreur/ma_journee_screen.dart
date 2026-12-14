import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/views/screens/livreur/ma_tournee_screen.dart';
import 'package:manne_royale/core/views/screens/livreur/activites_screen.dart';
import 'package:manne_royale/core/views/screens/livreur/scanner_repas_screen.dart';
import 'package:manne_royale/core/views/widgets/livreur_bottom_navigation.dart';

class MaJourneeScreen extends StatefulWidget {
  final int initialIndex;

  const MaJourneeScreen({super.key, this.initialIndex = 0});

  @override
  State<MaJourneeScreen> createState() => _MaJourneeScreenState();
}

class _MaJourneeScreenState extends State<MaJourneeScreen> {
  late int _selectedIndex = widget.initialIndex;
  late final List<Widget> _pages = [
    _buildHomePage(),
    const _PlaceholderScreen(
      icon: Icons.headset_mic_outlined,
      title: 'Support',
      description: 'Notre équipe sera bientôt disponible.',
    ),
    const ActivitesScreen(),
    const _PlaceholderScreen(
      icon: Icons.account_balance_wallet_outlined,
      title: 'Portefeuille',
      description: 'Vos revenus et paiements seront disponibles ici.',
    ),
    const _PlaceholderScreen(
      icon: Icons.person_outline,
      title: 'Compte',
      description: 'La gestion de votre profil sera bientôt disponible.',
    ),
  ];

  void _onNavigationTap(int index) {
    if (index < 0 || index >= _pages.length) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildHomePage() {
    return Stack(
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

        Positioned(top: 55, left: 18, right: 18, child: _buildMealsCard()),

        const Positioned.fill(top: 145, child: _RoutePainterWidget()),

        Positioned(bottom: 20, left: 18, right: 18, child: _buildScannerCard()),
      ],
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
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ScannerRepasScreen(),
                ),
              );
            },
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(index: _selectedIndex, children: _pages),
            ),
            LivreurBottomNavigation(
              selectedIndex: _selectedIndex,
              onTap: _onNavigationTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _PlaceholderScreen({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.canvas,
      width: double.infinity,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, size: 42, color: AppColors.olive),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

    final paths = [
      Path()
        ..moveTo(size.width * 0.12, 0)
        ..lineTo(size.width * 0.15, size.height),
      Path()
        ..moveTo(size.width * 0.52, 0)
        ..lineTo(size.width * 0.57, size.height),
      Path()
        ..moveTo(size.width * 0.84, 0)
        ..lineTo(size.width * 0.82, size.height),
      Path()
        ..moveTo(0, size.height * 0.25)
        ..lineTo(size.width, size.height * 0.28),
      Path()
        ..moveTo(0, size.height * 0.56)
        ..lineTo(size.width, size.height * 0.54),
      Path()
        ..moveTo(0, size.height * 0.83)
        ..lineTo(size.width, size.height * 0.80),
    ];

    for (final path in paths) {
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

    final start = Offset(size.width * 0.26, size.height * 0.10);

    canvas.drawCircle(start, 5, Paint()..color = Colors.white);

    canvas.drawCircle(start, 3, Paint()..color = Colors.blue);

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
