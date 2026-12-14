import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/views/screens/livreur/activites_screen.dart';

class MaTourneeScreen extends StatefulWidget {
  const MaTourneeScreen({super.key});

  @override
  State<MaTourneeScreen> createState() => _MaTourneeScreenState();
}

class _MaTourneeScreenState extends State<MaTourneeScreen> {
  int _selectedIndex = 0;
  int? _expandedIncidentIndex;
  int? _showIncidentFormIndex;

  final Set<String> _selectedIncidents = {};

  final String _coordinates = '6.20497, 1.18667';

  void _copyCoordinates() {
    Clipboard.setData(ClipboardData(text: _coordinates));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coordonnées copiées avec succès.')),
    );
  }

  void _onNavigationTap(int index) {
    if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ActivitesScreen()),
      );
      return;
    }

    setState(() {
      _selectedIndex = index;
    });

    if (index != 0) {
      const pages = ['', 'Support', '', 'Portefeuille', 'Compte'];

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('La page ${pages[index]} sera bientôt disponible.'),
        ),
      );

      setState(() {
        _selectedIndex = 0;
      });
    }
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
                  const Positioned.fill(
                    child: CustomPaint(painter: _TourneeMapPainter()),
                  ),

                  // En-tête
                  Positioned(
                    top: 12,
                    left: 14,
                    right: 14,
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Ma Tournée',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Column(
                            children: [
                              Text(
                                'Packs restant',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                'À livrer 15',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Coordonnées GPS
                  Positioned(
                    top: 55,
                    left: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.chevron_left,
                            color: AppColors.olive,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              _coordinates,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _copyCoordinates,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              Icons.copy,
                              color: AppColors.muted,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Indication sur la carte
                  const Positioned(
                    top: 112,
                    left: 25,
                    child: Text(
                      'Zone de livraison',
                      style: TextStyle(fontSize: 8, color: AppColors.muted),
                    ),
                  ),

                  // Itinéraire
                  const Positioned.fill(
                    top: 105,
                    bottom: 220,
                    child: CustomPaint(painter: _RoutePainter()),
                  ),

                  // Bouton de localisation
                  Positioned(
                    right: 17,
                    top: 175,
                    child: Material(
                      color: AppColors.white,
                      shape: const CircleBorder(),
                      elevation: 2,
                      child: IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'La localisation GPS sera connectée prochainement.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.my_location,
                          color: AppColors.olive,
                        ),
                      ),
                    ),
                  ),

                  // Liste des livraisons
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(left: 2, bottom: 7),
                          child: Text(
                            'Manne du Jour',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        _deliveryCard(0),
                        _deliveryCard(1),
                        _deliveryCard(2),
                      ],
                    ),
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

  // Carte de livraison avec ouverture du signalement
  Widget _deliveryCard(int index) {
    final isExpanded = _expandedIncidentIndex == index;

    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              if (isExpanded) {
                _expandedIncidentIndex = null;
                _showIncidentFormIndex = null;
                _selectedIncidents.clear();
              } else {
                _expandedIncidentIndex = index;
                _showIncidentFormIndex = null;
                _selectedIncidents.clear();
              }
            });
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 64,
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Container(
                  width: 55,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.olive,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.coffee_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stop · Hôtel Concorde',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      Text(
                        '98462132',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      Text(
                        '12 repas · ETA 4 min ·',
                        style: TextStyle(fontSize: 10, color: AppColors.muted),
                      ),
                      Text(
                        '12h06 cible',
                        style: TextStyle(fontSize: 10, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppColors.olive,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),

        // Affichage de la question ou du formulaire
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          crossFadeState: isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: _showIncidentFormIndex == index
              ? _buildIncidentField()
              : _buildIncidentQuestion(index),
        ),

        const SizedBox(height: 5),
      ],
    );
  }

  // Question : Un incident à signaler ?
  Widget _buildIncidentQuestion(int index) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Un incident à signaler ?',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _incidentButton('Oui', () {
                      setState(() {
                        _showIncidentFormIndex = index;
                        _selectedIncidents.clear();
                      });
                    }),
                    const SizedBox(width: 8),
                    _incidentButton('Non', () {
                      setState(() {
                        _expandedIncidentIndex = null;
                        _showIncidentFormIndex = null;
                        _selectedIncidents.clear();
                      });
                    }),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 45,
            height: 53,
            decoration: BoxDecoration(
              color: AppColors.olive,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.coffee_outlined,
              color: Colors.white,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }

  // Formulaire de signalement
  Widget _buildIncidentField() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 4),
        ],
      ),
      child: Column(
        children: [
          _incidentCheckbox('Je ne vois pas le client'),
          _incidentCheckbox('Le client refuse de prendre le repas'),
          _incidentCheckbox('Autre'),

          const SizedBox(height: 7),

          Row(
            children: [
              ElevatedButton(
                onPressed: _submitIncident,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.olive,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                child: const Text('Soumettre', style: TextStyle(fontSize: 11)),
              ),

              const Spacer(),

              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'La fonction vocale sera connectée prochainement.',
                      ),
                    ),
                  );
                },
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.mic, color: AppColors.muted, size: 21),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Cases à cocher
  Widget _incidentCheckbox(String label) {
    return InkWell(
      onTap: () {
        setState(() {
          if (_selectedIncidents.contains(label)) {
            _selectedIncidents.remove(label);
          } else {
            _selectedIncidents.add(label);
          }
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Row(
          children: [
            SizedBox(
              width: 19,
              height: 19,
              child: Checkbox(
                value: _selectedIncidents.contains(label),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _selectedIncidents.add(label);
                    } else {
                      _selectedIncidents.remove(label);
                    }
                  });
                },
                activeColor: AppColors.olive,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Boutons Oui / Non
  Widget _incidentButton(String label, VoidCallback onPressed) {
    final isYes = label == 'Oui';

    return SizedBox(
      height: 24,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isYes ? AppColors.olive : const Color(0xFF718277),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 10)),
      ),
    );
  }

  // Soumission du signalement
  void _submitIncident() {
    if (_selectedIncidents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un incident.')),
      );
      return;
    }

    final incidents = _selectedIncidents.toList();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Incident sélectionné : ${incidents.join(', ')}')),
    );

    setState(() {
      _selectedIncidents.clear();
      _showIncidentFormIndex = null;
      _expandedIncidentIndex = null;
    });
  }

  // Navigation inférieure
  Widget _buildBottomNavigation() {
    final items = [
      (Icons.home_rounded, 'Accueil'),
      (Icons.headset_mic_outlined, 'Support'),
      (Icons.event_available_outlined, 'Activités'),
      (Icons.account_balance_wallet_outlined, 'Portefeuille'),
      (Icons.person_outline, 'Compte'),
    ];

    return Container(
      height: 57,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final item = items[index];
          final selected = _selectedIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => _onNavigationTap(index),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.tint : Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      item.$1,
                      size: 17,
                      color: selected ? AppColors.olive : AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 8,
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

// Fond cartographique
class _TourneeMapPainter extends CustomPainter {
  const _TourneeMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE4EDE3),
    );

    final buildingPaint = Paint()..color = const Color(0xFFD0DFD0);

    final buildings = [
      Rect.fromLTWH(size.width * .05, size.height * .20, 60, 55),
      Rect.fromLTWH(size.width * .55, size.height * .18, 75, 60),
      Rect.fromLTWH(size.width * .08, size.height * .40, 55, 45),
      Rect.fromLTWH(size.width * .67, size.height * .42, 65, 55),
      Rect.fromLTWH(size.width * .12, size.height * .68, 65, 45),
      Rect.fromLTWH(size.width * .70, size.height * .72, 55, 40),
    ];

    for (final rect in buildings) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        buildingPaint,
      );
    }

    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke;

    final roads = [
      Path()
        ..moveTo(size.width * .18, 0)
        ..lineTo(size.width * .18, size.height),
      Path()
        ..moveTo(size.width * .43, 0)
        ..lineTo(size.width * .43, size.height),
      Path()
        ..moveTo(size.width * .75, 0)
        ..lineTo(size.width * .75, size.height),
      Path()
        ..moveTo(0, size.height * .28)
        ..lineTo(size.width, size.height * .28),
      Path()
        ..moveTo(0, size.height * .48)
        ..lineTo(size.width, size.height * .48),
      Path()
        ..moveTo(0, size.height * .76)
        ..lineTo(size.width, size.height * .76),
    ];

    for (final road in roads) {
      canvas.drawPath(road, roadPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Tracé de livraison
class _RoutePainter extends CustomPainter {
  const _RoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final route = Path()
      ..moveTo(size.width * .24, size.height * .23)
      ..cubicTo(
        size.width * .40,
        size.height * .30,
        size.width * .43,
        size.height * .55,
        size.width * .57,
        size.height * .70,
      );

    final routePaint = Paint()
      ..color = AppColors.olive
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final metric in route.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        final end = (distance + 6).clamp(0.0, metric.length);

        canvas.drawPath(metric.extractPath(distance, end), routePaint);

        distance += 10;
      }
    }

    final start = Offset(size.width * .24, size.height * .23);

    canvas.drawCircle(start, 6, Paint()..color = Colors.white);
    canvas.drawCircle(start, 4, Paint()..color = Colors.blue);

    final destination = Offset(size.width * .57, size.height * .70);

    final pinPaint = Paint()..color = AppColors.olive;

    canvas.drawCircle(destination, 12, pinPaint);
    canvas.drawCircle(destination, 4, Paint()..color = Colors.white);

    final pin = Path()
      ..moveTo(destination.dx - 9, destination.dy + 6)
      ..lineTo(destination.dx + 9, destination.dy + 6)
      ..lineTo(destination.dx, destination.dy + 21)
      ..close();

    canvas.drawPath(pin, pinPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
