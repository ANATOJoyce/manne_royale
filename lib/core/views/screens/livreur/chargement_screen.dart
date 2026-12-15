import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/views/screens/livreur/ma_journee_screen.dart';
import 'package:manne_royale/core/views/screens/livreur/ma_tournee_screen.dart';
import 'package:manne_royale/core/views/widgets/livreur_bottom_navigation.dart';

class ChargementScreen extends StatefulWidget {
  final int total;

  const ChargementScreen({super.key, this.total = 10});

  @override
  State<ChargementScreen> createState() => _ChargementScreenState();
}

class _ChargementScreenState extends State<ChargementScreen> {
  int _scanned = 0; // repas déjà validés
  int _pendingLot = 0; // repas du lot scanné, pas encore validé
  String _lotLabel = 'Aucun lot scanné';

  bool get _complete => _scanned >= widget.total;
  bool get _started => _scanned > 0 || _pendingLot > 0;

  // À appeler quand le scanner lit un QR code
  void _onLotScanned(int meals, String label) {
    setState(() {
      _pendingLot = meals;
      _lotLabel = label;
    });
  }

  void _validateLot() {
    if (_pendingLot == 0) return;
    setState(() {
      _scanned = (_scanned + _pendingLot).clamp(0, widget.total);
      _pendingLot = 0;
    });
  }

  void _startTour() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MaTourneeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Carte compteur : verte foncée au départ, vert clair pendant le scan
    final counterDark = !_started;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            size: 16,
                            color: AppColors.ink,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Spacer(),
                        const Text(
                          'LMR · LIVE',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: AppColors.olive,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Chargement — Zone Centre',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppColors.olive,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Scannez les lots avant départ',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    const SizedBox(height: 16),

                    // Carte compteur
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: counterDark ? AppColors.olive : AppColors.tint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _started
                                ? '$_scanned / ${widget.total} Repas'
                                : '${widget.total} repas assignés',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: counterDark
                                  ? Colors.white
                                  : AppColors.olive,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _started
                                ? _lotLabel
                                : '${widget.total} stops · 2 ravitaillements prévus',
                            style: TextStyle(
                              fontSize: 11,
                              color: counterDark
                                  ? Colors.white70
                                  : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Zone scanner : noire/claire pendant le scan,
                    // verte avec message quand tout est chargé
                    AspectRatio(
                      aspectRatio: 1,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          color: _complete
                              ? const Color(0xFF16A34A)
                              : Colors.black,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: _complete
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline,
                                        size: 56,
                                        color: Colors.black,
                                      ),
                                      SizedBox(height: 14),
                                      Text(
                                        'Vous avez chargé l’ensemble de votre chargement avec succès.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : null,
                        // TODO: remplacer par MobileScanner (package mobile_scanner)
                        // et appeler _onLotScanned(nbRepas, 'Lot #...') à la détection
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Boutons de scan : cachés quand tout est chargé
                    if (!_complete) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                // TODO: lancer le scan. Simulation :
                                _onLotScanned(
                                  10,
                                  'Sac isotherme A · lot #C-18',
                                );
                              },
                              style: _darkButtonStyle(),
                              child: const Text(
                                'Scanner un lot',
                                style: _buttonTextStyle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _pendingLot > 0 ? _validateLot : null,
                              style: _darkButtonStyle(),
                              child: const Text(
                                'Valider le lot',
                                style: _buttonTextStyle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Bouton Démarrer : gris -> vert quand tout est scanné
                    Center(
                      child: SizedBox(
                        width: 140,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: _complete
                                ? [
                                    BoxShadow(
                                      color: Colors.green.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          child: ElevatedButton(
                            onPressed: _complete ? _startTour : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF16A34A),
                              disabledBackgroundColor: Colors.grey.shade400,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Démarrer',
                              style: _buttonTextStyle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            LivreurBottomNavigation(
              selectedIndex: 0,
              onTap: (index) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MaJourneeScreen(initialIndex: index),
                  ),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static const _buttonTextStyle = TextStyle(
    color: Colors.white,
    fontSize: 12,
    fontWeight: FontWeight.bold,
  );

  ButtonStyle _darkButtonStyle() => ElevatedButton.styleFrom(
    backgroundColor: AppColors.olive,
    disabledBackgroundColor: Colors.grey.shade400,
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    elevation: 0,
  );
}
