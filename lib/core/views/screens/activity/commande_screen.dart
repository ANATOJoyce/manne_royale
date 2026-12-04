import 'dart:async';

import 'package:manne_royale/core/services/geocoding_service.dart';
import 'package:manne_royale/core/views/widgets/tracking_map_widget.dart';
import 'package:maplibre/maplibre.dart';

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
  bool livreurArrive = false;
  int secondesAttente = 0;
  Timer? compteurTimer;

  void simulerArrivee() {
    if (livreurArrive) return;

    setState(() {
      livreurArrive = true;
      secondesAttente = 0;
    });

    compteurTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        secondesAttente++;
      });
    });
  }

  void simulerRetourEnRoute() {
    compteurTimer?.cancel();

    setState(() {
      livreurArrive = false;
      secondesAttente = 0;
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
                  onLivreurArrive: simulerArrivee,
                ),
              ),
              Positioned(
                top: 120,
                left: 20,
                child: Text(
                  'Zone de livraison',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.muted.withOpacity(0.7),
                  ),
                ),
              ),

              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: livreurArrive
                        ? const Color(0xFFFFE6E4)
                        : const Color(0xFFE8B863),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            livreurArrive
                                ? Icons.access_time_filled
                                : Icons.warning,
                            color: livreurArrive
                                ? AppColors.red
                                : AppColors.authGreen,
                            size: 25,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              livreurArrive
                                  ? 'Temps gratuit écoulé !'
                                  : 'Votre Manne tombe dans 5 minutes.',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                height: 1.1,
                                color: livreurArrive
                                    ? AppColors.red
                                    : AppColors.authGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        livreurArrive
                            ? 'Votre livreur est arrivé et vous attend au '
                                  'point de livraison.'
                            : 'Soyez prêt devant le point de livraison '
                                  'pour ne pas ralentir la tournée.',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.25,
                          color: AppColors.ink,
                        ),
                      ),
                      if (livreurArrive) ...[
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
                      ] else ...[
                        const SizedBox(height: 16),
                        const Text(
                          '7 F par seconde de retard vous sera facturé',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFFB94D43),
                          ),
                        ),
                      ],
                    ],
                  ),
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
}
