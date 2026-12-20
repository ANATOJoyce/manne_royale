import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

class ActivityScreen extends StatelessWidget {
  final VoidCallback onOpenTracking;

  final String statutCommande;
  final bool enRoute;

  final List<Map<String, String>> commandesPrecedentes;
  final bool afficherCommandeEnCours;

  const ActivityScreen({
    super.key,
    required this.onOpenTracking,
    this.statutCommande = 'Commande en préparation',
    this.enRoute = false,
    this.commandesPrecedentes = const [
      {'nom': 'Manne Prince', 'prix': '2 200 F'},
      {'nom': 'Manne Pèlerin', 'prix': '1 000 F'},
    ],
    this.afficherCommandeEnCours = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mes activités',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Retrouvez toutes vos commandes.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),

              if (afficherCommandeEnCours) ...[
                const SizedBox(height: 22),
                const Text(
                  'COMMANDE EN COURS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.olive,
                  ),
                ),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.restaurant,
                            color: AppColors.olive,
                            size: 25,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Manne Royale',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.ink,
                                  ),
                                ),
                                Text(
                                  statutCommande,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.tint,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'En cours',
                              style: TextStyle(
                                fontSize: 9,
                                color: AppColors.olive,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 25),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Commande #MR001',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.muted,
                            ),
                          ),
                          Text(
                            '2 200 F',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 42,
                        child: ElevatedButton(
                          onPressed: onOpenTracking,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.olive,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            enRoute ? 'VOIR MON LIVREUR' : 'SUIVRE MA COMMANDE',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 25),

              const Text(
                'COMMANDES PRÉCÉDENTES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.olive,
                ),
              ),
              const SizedBox(height: 10),

              if (commandesPrecedentes.isEmpty)
                const Text(
                  'Aucune commande précédente.',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),

              ...commandesPrecedentes.map(
                (commande) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _buildHistoryCard(
                    commande['nom'] ?? 'Commande',
                    'Livrée',
                    commande['prix'] ?? '',
                    Icons.check_circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(
    String title,
    String status,
    String price,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.leaf, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  status,
                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
