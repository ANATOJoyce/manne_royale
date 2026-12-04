import 'package:flutter/material.dart';
import 'package:manne_royale/core/services/geocoding_service.dart';
import 'package:manne_royale/core/views/screens/notification/notification_screen.dart';
import 'package:manne_royale/core/views/screens/account/account_screen.dart';

import 'package:manne_royale/core/views/screens/support/support_screen.dart';

import 'package:manne_royale/core/views/screens/portefeuille/portefeuille_screen.dart';
import 'package:manne_royale/core/views/screens/activity/activity_screen.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/screens/activity/avis_livraison_screen.dart';
import 'package:manne_royale/core/views/screens/activity/commande_screen.dart';
import 'package:manne_royale/core/views/screens/adresse_livraison/adresse_livraison_screen.dart';
import 'package:manne_royale/core/views/screens/home/home_screen.dart';
import 'package:manne_royale/core/views/screens/manne_du_jour_screen/manne_du_jour_screen.dart';
import 'package:manne_royale/core/views/screens/detail_plat/detail_plat_screen.dart';
import 'package:manne_royale/core/views/screens/paiement/paiement_screen.dart';
import 'package:manne_royale/core/views/screens/panier/panier_screen.dart';
import 'package:manne_royale/core/views/screens/commande_approuve/commande_approuvee_screen.dart';

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});
  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  int selectedIndex = 0;
  bool isShowingAvisLivraison = false;
  bool commandeEnCours = true;

  final List<Map<String, String>> commandesPrecedentes = [
    {'nom': 'Manne Prince', 'prix': '2 200 F'},
    {'nom': 'Manne Pèlerin', 'prix': '1 000 F'},
  ];
  AddressResult? adresseLivraison;

  String selectedCategorie = '';
  bool isShowingManneDuJour = false;
  bool isShowingDetail = false;
  bool isShowingPanier = false;
  bool isShowingAdresse = false;
  bool isShowingPaiement = false;
  bool isShowingCommandeApprouvee = false;
  bool isShowingSuiviCommande = false;

  late final List<Widget> tabs;

  @override
  void initState() {
    super.initState();

    tabs = [
      HomeScreen(
        onOpenManneDuJour: (categorie) {
          setState(() {
            selectedCategorie = categorie;
            isShowingManneDuJour = true;
          });
        },
        onOpenPortefeuille: () {
          setState(() {
            onItemTapped(3); // Index du PortefeuilleScreen
          });
        },
      ),
      const SupportScreen(),
      construireActivityScreen(),
      const PortefeuilleScreen(),
      const AccountScreen(),
    ];
  }

  Widget construireActivityScreen() {
    return ActivityScreen(
      onOpenTracking: () {
        setState(() {
          isShowingSuiviCommande = true;
        });
      },
      commandesPrecedentes: commandesPrecedentes,
      afficherCommandeEnCours: commandeEnCours,
    );
  }

  void onItemTapped(int index) {
    if (index < 0 || index >= tabs.length) return;

    setState(() {
      selectedIndex = index;
      isShowingSuiviCommande = false;
      isShowingAvisLivraison = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (!isShowingManneDuJour &&
                !isShowingDetail &&
                !isShowingPanier &&
                !isShowingAdresse &&
                !isShowingPaiement &&
                !isShowingCommandeApprouvee &&
                //!isShowingSuiviCommande &&
                !isShowingAvisLivraison)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                child: buildHeader(),
              ),

            Expanded(
              child: isShowingDetail
                  ? DetailPlatScreen(
                      onBack: () {
                        setState(() {
                          isShowingDetail = false;
                        });
                      },
                    )
                  : isShowingCommandeApprouvee
                  ? CommandeApprouveeScreen(
                      onBack: () {
                        setState(() {
                          isShowingCommandeApprouvee = false;
                          isShowingPaiement = true;
                        });
                      },
                      onTrackOrder: () {
                        setState(() {
                          isShowingCommandeApprouvee = false;
                          isShowingSuiviCommande = true;
                          selectedIndex = 2;
                        });
                      },
                    )
                  : isShowingPaiement
                  ? PaiementScreen(
                      onBack: () {
                        setState(() {
                          isShowingPaiement = false;
                          isShowingAdresse = true;
                        });
                      },
                      onPaymentSuccess: () {
                        setState(() {
                          isShowingPaiement = false;
                          isShowingCommandeApprouvee = true;
                        });
                      },
                    )
                  : isShowingAdresse
                  ? AdresseLivraisonScreen(
                      onBack: () {
                        setState(() {
                          isShowingAdresse = false;
                          isShowingPanier = true;
                        });
                      },
                      onConfirm: (adresse) {
                        setState(() {
                          adresseLivraison = adresse;
                          isShowingAdresse = false;
                          isShowingPaiement = true;
                        });
                      },
                    )
                  : isShowingPanier
                  ? PanierScreen(
                      onBack: () {
                        setState(() {
                          isShowingPanier = false;
                          isShowingManneDuJour = true;
                        });
                      },
                      onChooseAddress: () {
                        setState(() {
                          isShowingPanier = false;
                          isShowingAdresse = true;
                        });
                      },
                    )
                  : isShowingManneDuJour
                  ? ManneDuJourScreen(
                      categorie: selectedCategorie,
                      onBack: () {
                        setState(() {
                          isShowingManneDuJour = false;
                        });
                      },
                      onOpenDetail: () {
                        setState(() {
                          isShowingDetail = true;
                        });
                      },
                      onOpenPanier: () {
                        setState(() {
                          isShowingManneDuJour = false;
                          isShowingPanier = true;
                        });
                      },
                    )
                  : isShowingAvisLivraison
                  ? AvisLivraisonScreen(
                      onBack: () {
                        setState(() {
                          isShowingAvisLivraison = false;
                          selectedIndex = 2;
                        });
                      },
                    )
                  : isShowingSuiviCommande
                  ? CommandeScreen(
                      adresseLivraison: adresseLivraison,
                      onDeliveryConfirmed: () {
                        setState(() {
                          // Ajouter la commande livrée à l'historique
                          commandesPrecedentes.insert(0, {
                            'nom': 'Manne Royale',
                            'prix': '2 200 F',
                          });

                          // Masquer la commande en cours
                          commandeEnCours = false;

                          // Actualiser l'onglet Activités
                          tabs[2] = construireActivityScreen();

                          // Afficher l'écran d'avis
                          isShowingSuiviCommande = false;
                          isShowingAvisLivraison = true;
                        });
                      },
                    )
                  : IndexedStack(index: selectedIndex, children: tabs),
            ),
          ],
        ),
      ),
      bottomNavigationBar: buildBottomNavBar(),
    );
  }

  // EN-TÊTE
  Widget buildHeader() {
    return Row(
      children: [
        Image.asset('assets/images/logo.png', height: 40, width: 40),

        const SizedBox(width: 8),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Livrer à',
                style: AppTextStyles.body.copyWith(
                  fontSize: 9,
                  color: AppColors.muted,
                ),
              ),

              Row(
                children: [
                  Text(
                    'Hôtel La Concorde',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const Icon(Icons.keyboard_arrow_down, size: 16),
                ],
              ),
            ],
          ),
        ),

        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationScreen(),
                  ),
                );
              },
              icon: const Icon(
                Icons.notifications_none,
                size: 25,
                color: AppColors.olive,
              ),
            ),
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: 14,
                height: 14,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.olive,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '2',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // BARRE DE NAVIGATION
  Widget buildBottomNavBar() {
    final items = [
      (icon: Icons.home_outlined, label: 'Accueil'),
      (icon: Icons.headset_mic_outlined, label: 'Support'),
      (icon: Icons.assignment_outlined, label: 'Activités'),
      (icon: Icons.account_balance_wallet_outlined, label: 'Portefeuille'),
      (icon: Icons.person_outline, label: 'Mon compte'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.8)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(items.length, (index) {
              final isSelected = selectedIndex == index;
              final item = items[index];

              return Expanded(
                child: InkWell(
                  onTap: () => onItemTapped(index),
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFFFE9B7)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 20,
                            color: isSelected
                                ? AppColors.olive
                                : AppColors.muted,
                          ),

                          const SizedBox(height: 2),

                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: isSelected
                                  ? AppColors.ink
                                  : AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
