import 'dart:async';

import 'package:manne_royale/core/services/geocoding_service.dart';
import 'package:manne_royale/core/views/widgets/tracking_map_widget.dart';

import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

class CommandeScreen extends StatefulWidget {
  final VoidCallback onDeliveryConfirmed;
  final AddressResult? adresseLivraison;

  const CommandeScreen({
    super.key,
    required this.onDeliveryConfirmed,
    this.adresseLivraison,
  });

  @override
  State<CommandeScreen> createState() => _CommandeScreenState();
}

class _CommandeScreenState extends State<CommandeScreen> {
  // Seuils de progression : à chaque fois, la moitié du temps restant
  static const List<double> _seuils = [0.0, 0.5, 0.75, 0.875];

  bool livreurArrive = false;
  int secondesAttente = 0;
  Timer? compteurTimer;

  // Notification "Votre Manne tombe dans X minutes"
  final Set<double> _seuilsAffiches = {};
  bool notifVisible = false;
  String notifTexte = '';
  Timer? _notifTimer;

  void _onProgress(double progression, int minutesRestantes) {
    if (!mounted || livreurArrive) return;

    for (final seuil in _seuils) {
      if (progression >= seuil && !_seuilsAffiches.contains(seuil)) {
        _seuilsAffiches.add(seuil);
        _afficherNotification(minutesRestantes);
      }
    }
  }

  void _afficherNotification(int minutes) {
    _notifTimer?.cancel();

    setState(() {
      notifTexte = minutes <= 1
          ? 'Votre Manne tombe dans moins d’une minute.'
          : 'Votre Manne tombe dans $minutes minutes.';
      notifVisible = true;
    });

    _notifTimer = Timer(const Duration(seconds: 8), () {
      if (mounted) setState(() => notifVisible = false);
    });
  }

  void simulerArrivee() {
    if (livreurArrive) return;

    _notifTimer?.cancel();

    setState(() {
      notifVisible = false;
      livreurArrive = true;
      secondesAttente = 0;
    });

    // Le décompte démarre à l'arrivée et dure jusqu'à la confirmation
    compteurTimer?.cancel();
    compteurTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => secondesAttente++);
    });
  }

  void confirmerLivraison() {
    compteurTimer?.cancel();
    widget.onDeliveryConfirmed();
  }

  String get tempsAttente {
    final minutes = secondesAttente ~/ 60;
    final secondes = secondesAttente % 60;

    return '+${minutes.toString().padLeft(2, '0')}:'
        '${secondes.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    compteurTimer?.cancel();
    _notifTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 6,
          child: Stack(
            children: [
              Positioned.fill(
                child: TrackingMapWidget(
                  destination: widget.adresseLivraison,
                  onProgress: _onProgress,
                  onLivreurArrive: simulerArrivee,
                ),
              ),

              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: livreurArrive
                      ? _buildCarteArrivee()
                      : notifVisible
                      ? _buildNotification()
                      : const SizedBox.shrink(key: ValueKey('vide')),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          flex: 4,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            decoration: const BoxDecoration(
              color: Color(0xFFFCFDFB),
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  livreurArrive
                      ? 'Votre livreur est arrivé !'
                      : 'Votre Manne Arrive !',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.authGreen,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  livreurArrive
                      ? 'Votre livreur vous attend au point de remise.'
                      : 'Préparez-vous à rejoindre le point de livraison.',
                  style: const TextStyle(fontSize: 9, color: AppColors.muted),
                ),
                const SizedBox(height: 7),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAF6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 15,
                        backgroundColor: Color(0xFFE3F1E5),
                        child: Icon(
                          Icons.location_on_outlined,
                          color: AppColors.authGreen,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.adresseLivraison?.name ??
                                  'Adresse de livraison',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              widget.adresseLivraison?.address ??
                                  'Point de remise',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 8,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: ElevatedButton(
                    onPressed: livreurArrive ? confirmerLivraison : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: livreurArrive
                          ? AppColors.muted
                          : AppColors.authGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      livreurArrive
                          ? 'CONFIRMER LA LIVRAISON'
                          : 'LIVREUR EN ROUTE...',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // NOTIFICATION (bulle jaune avec icône) pendant le trajet
  Widget _buildNotification() {
    return Container(
      key: ValueKey(notifTexte),
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFE8B863),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning, color: AppColors.authGreen, size: 25),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  notifTexte,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                    color: AppColors.authGreen,
                  ),
                ),
              ),
              InkWell(
                onTap: () => setState(() => notifVisible = false),
                child: const Icon(
                  Icons.close,
                  size: 18,
                  color: AppColors.authGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Soyez prêt devant le point de livraison '
            'pour ne pas ralentir la tournée.',
            style: TextStyle(fontSize: 12, height: 1.25, color: AppColors.ink),
          ),
          const SizedBox(height: 10),
          const Text(
            '7 F par seconde de retard vous sera facturé',
            style: TextStyle(fontSize: 10, color: Color(0xFFB94D43)),
          ),
        ],
      ),
    );
  }

  // CARTE ROUGE avec décompte, de l'arrivée jusqu'à la confirmation
  Widget _buildCarteArrivee() {
    return Container(
      key: const ValueKey('arrivee'),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE6E4),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.access_time_filled, color: AppColors.red, size: 25),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Temps gratuit écoulé !',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                    color: AppColors.red,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          const Text(
            'Votre livreur est arrivé et vous attend au point de livraison.',
            style: TextStyle(fontSize: 13, height: 1.25, color: AppColors.ink),
          ),
          const SizedBox(height: 15),
          Center(
            child: Text(
              tempsAttente,
              style: const TextStyle(
                fontSize: 35,
                fontWeight: FontWeight.bold,
                color: AppColors.red,
              ),
            ),
          ),
          const Center(
            child: Text(
              'TEMPS D’ATTENTE SUPPLÉMENTAIRE',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: AppColors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
