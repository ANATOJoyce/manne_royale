
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:manne_royale/core/services/api_service.dart';
import 'package:manne_royale/core/services/geocoding_service.dart';
import 'package:manne_royale/core/views/screens/manne/manne_ancienne_screen.dart';
import 'package:manne_royale/core/views/screens/manne/manne_suspendue_screen.dart';
import 'package:manne_royale/core/views/screens/notification/notification_screen.dart';
import 'package:manne_royale/core/views/screens/account/account_screen.dart';
import 'package:manne_royale/core/views/screens/support/support_screen.dart';
import 'package:manne_royale/core/views/screens/portefeuille/portefeuille_screen.dart';
import 'package:manne_royale/core/views/screens/activity/activity_screen.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';
import 'package:manne_royale/core/views/screens/activity/avis_livraison_screen.dart';
import 'package:manne_royale/core/views/screens/activity/commande_screen.dart';
import 'package:manne_royale/core/views/screens/activity/suivi_commande_screen.dart';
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

  int? selectedMealId;

  int? selectedAddressId;
  int? currentOrderId;

  // Montant et quantité réels récupérés depuis le panier.
  double cartTotal = 0;
  int cartItemCount = 0;

  bool isCreatingOrder = false;

  bool isShowingManneDuJour = false;
  bool isShowingDetail = false;
  bool isShowingPanier = false;
  bool isShowingAdresse = false;
  bool isShowingPaiement = false;
  bool isShowingCommandeApprouvee = false;
  bool isShowingSuiviEtapes = false;

  int? _extractOrderId(dynamic response) {
    if (response is! Map) return null;

    final map = Map<String, dynamic>.from(response);

    for (final key in ['order_id', 'id']) {
      final value = map[key];

      final id = value is int
          ? value
          : int.tryParse(value?.toString() ?? '');

      if (id != null && id > 0) {
        return id;
      }
    }

    for (final key in ['data', 'order', 'result']) {
      final nested = map[key];

      if (nested is Map) {
        final id = _extractOrderId(nested);
        if (id != null) return id;
      }
    }

    return null;
  }

  Future<void> _creerCommande(int addressId) async {
    if (isCreatingOrder) return;

    setState(() {
      selectedAddressId = addressId;
      isCreatingOrder = true;
    });

    try {
      final response = await ApiService.createOrder(
        addressId: addressId,
      );

      final orderId = _extractOrderId(response);

      if (orderId == null) {
        throw Exception(
          'La commande a été créée, mais son identifiant '
          'est introuvable dans la réponse du serveur.',
        );
      }

      if (!mounted) return;

      setState(() {
        currentOrderId = orderId;
        isCreatingOrder = false;
        isShowingAdresse = false;
        isShowingPaiement = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isCreatingOrder = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  int etapeCommande = 0;
  bool suiviLance = false;
  Timer? _timerCommande;

  int get _derniereEtape =>
      SuiviCommandeScreen.etapes.length - 1;

  bool get commandeEnRoute =>
      suiviLance && etapeCommande >= _derniereEtape;

  bool get livraisonEnCours =>
      commandeEnCours && commandeEnRoute;

  void demarrerSuiviCommande() {
    _timerCommande?.cancel();
    etapeCommande = 0;

    _timerCommande = Timer.periodic(
      const Duration(seconds: 5),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        setState(() {
          if (etapeCommande < _derniereEtape) {
            etapeCommande++;
          }

          if (etapeCommande >= _derniereEtape) {
            timer.cancel();

            if (isShowingSuiviEtapes) {
              isShowingSuiviEtapes = false;
              selectedIndex = 0;
            }
          }

          tabs[2] = construireActivityScreen();
        });
      },
    );
  }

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
          onItemTapped(3);
        },
      ),
      const SupportScreen(),
      construireActivityScreen(),
      const PortefeuilleScreen(),
      const AccountScreen(),
    ];
  }

  @override
  void dispose() {
    _timerCommande?.cancel();
    super.dispose();
  }

  Widget construireActivityScreen() {
    return ActivityScreen(
      onOpenTracking: () {
        if (commandeEnRoute) {
          onItemTapped(0);
          return;
        }

        setState(() {
          if (!suiviLance) {
            suiviLance = true;
            demarrerSuiviCommande();
          }

          isShowingSuiviEtapes = true;
          tabs[2] = construireActivityScreen();
        });
      },
      statutCommande: !suiviLance
          ? 'Commande en préparation'
          : commandeEnRoute
              ? 'Livreur en route'
              : SuiviCommandeScreen.etapes[etapeCommande],
      enRoute: commandeEnRoute,
      commandesPrecedentes: commandesPrecedentes,
      afficherCommandeEnCours: commandeEnCours,
    );
  }

  void onItemTapped(int index) {
    if (index < 0 || index >= tabs.length) return;

    setState(() {
      selectedIndex = index;

      isShowingManneDuJour = false;
      isShowingDetail = false;
      isShowingPanier = false;
      isShowingAdresse = false;
      isShowingPaiement = false;
      isShowingCommandeApprouvee = false;
      isShowingSuiviEtapes = false;
      isShowingAvisLivraison = false;
    });
  }

  bool get _afficherSuiviSurAccueil =>
      selectedIndex == 0 && livraisonEnCours;

  @override
  Widget build(BuildContext context) {
    final afficherHeader =
        !isShowingManneDuJour &&
        !isShowingDetail &&
        !isShowingPanier &&
        !isShowingAdresse &&
        !isShowingPaiement &&
        !isShowingCommandeApprouvee &&
        !isShowingSuiviEtapes &&
        !isShowingAvisLivraison &&
        !_afficherSuiviSurAccueil;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (afficherHeader)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                child: buildHeader(),
              ),
            Expanded(
              child: _buildCurrentScreen(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: buildBottomNavBar(),
    );
  }

  Widget _buildCurrentScreen() {
    if (isCreatingOrder) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: AppColors.authGreen,
            ),
            SizedBox(height: 14),
            Text(
              'Création de votre commande...',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      );
    }

    if (isShowingDetail && selectedMealId != null) {
      return DetailPlatScreen(
        mealId: selectedMealId!,
        onBack: () {
          setState(() {
            isShowingDetail = false;
            selectedMealId = null;
          });
        },
      );
    }

    if (isShowingCommandeApprouvee) {
      return CommandeApprouveeScreen(
        onBack: () {
          setState(() {
            isShowingCommandeApprouvee = false;
            isShowingPaiement = true;
          });
        },
        onTrackOrder: () {
          setState(() {
            isShowingCommandeApprouvee = false;
            isShowingSuiviEtapes = false;
            selectedIndex = 2;
          });
        },
      );
    }

    // Paiement : le montant et la quantité viennent du panier.
    if (isShowingPaiement) {
      if (currentOrderId == null) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Identifiant de commande indisponible.',
                style: TextStyle(color: AppColors.red),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isShowingPaiement = false;
                    isShowingAdresse = true;
                  });
                },
                child: const Text('Retour'),
              ),
            ],
          ),
        );
      }

      return PaiementScreen(
        orderId: currentOrderId!,
        orderTotal: cartTotal,
        itemCount: cartItemCount,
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
            commandeEnCours = true;
            suiviLance = false;
            etapeCommande = 0;

            tabs[2] = construireActivityScreen();
          });
        },
      );
    }

    if (isShowingAdresse) {
      return AdresseLivraisonScreen(
        onBack: () {
          setState(() {
            isShowingAdresse = false;
            isShowingPanier = true;
          });
        },
        onConfirm: (adresse, addressId) async {
          setState(() {
            adresseLivraison = adresse;
          });

          await _creerCommande(addressId);
        },
      );
    }

    if (isShowingPanier) {
      return PanierScreen(
        onBack: () {
          setState(() {
            isShowingPanier = false;
            isShowingManneDuJour = true;
          });
        },
        onChooseAddress: (total, quantity) {
          setState(() {
            cartTotal = total.toDouble();
            cartItemCount = quantity;
            isShowingPanier = false;
            isShowingAdresse = true;
          });
        },
      );
    }

    if (isShowingManneDuJour) {
      return ManneDuJourScreen(
        categorie: selectedCategorie,
        onBack: () {
          setState(() {
            isShowingManneDuJour = false;
          });
        },
        onOpenDetail: (mealId) {
          setState(() {
            selectedMealId = mealId;
            isShowingDetail = true;
          });
        },
        onOpenPanier: () {
          setState(() {
            isShowingManneDuJour = false;
            isShowingPanier = true;
          });
        },
      );
    }

    if (isShowingAvisLivraison) {
      return AvisLivraisonScreen(
        onBack: () {
          setState(() {
            isShowingAvisLivraison = false;
            selectedIndex = 2;
          });
        },
      );
    }

    if (isShowingSuiviEtapes) {
      return SuiviCommandeScreen(
        etapeActive: etapeCommande,
      );
    }

    if (_afficherSuiviSurAccueil) {
      return CommandeScreen(
        adresseLivraison: adresseLivraison,
        onDeliveryConfirmed: () {
          setState(() {
            commandesPrecedentes.insert(0, {
              'nom': 'Manne Royale',
              'prix': '2 200 F',
            });

            commandeEnCours = false;
            _timerCommande?.cancel();
            etapeCommande = 0;
            suiviLance = false;

            tabs[2] = construireActivityScreen();

            isShowingAvisLivraison = true;
          });
        },
      );
    }

    return IndexedStack(
      index: selectedIndex,
      children: tabs,
    );
  }

  Widget buildHeader() {
    return Row(
      children: [
        PopupMenuButton<String>(
          icon: const Icon(
            Icons.menu,
            size: 30,
            color: AppColors.olive,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (value) {
            if (value == 'suspendue') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const ManneSuspendueScreen(),
                ),
              );
            } else if (value == 'ancienne') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const ManneAncienneScreen(),
                ),
              );
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem<String>(
              value: 'suspendue',
              child: Row(
                children: [
                  Icon(
                    Icons.pause_circle_outline,
                    color: AppColors.olive,
                  ),
                  SizedBox(width: 10),
                  Text('Manne Suspendue'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'ancienne',
              child: Row(
                children: [
                  Icon(
                    Icons.history,
                    color: AppColors.olive,
                  ),
                  SizedBox(width: 10),
                  Text('Manne Ancien'),
                ],
              ),
            ),
          ],
        ),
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
                    adresseLivraison?.name ??
                        'Hôtel La Concorde',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 16,
                  ),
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
                    builder: (context) =>
                        const NotificationScreen(),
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

  Widget buildBottomNavBar() {
    final items = [
      (icon: Icons.home_outlined, label: 'Accueil'),
      (icon: Icons.headset_mic_outlined, label: 'Support'),
      (icon: Icons.assignment_outlined, label: 'Activités'),
      (
        icon: Icons.account_balance_wallet_outlined,
        label: 'Portefeuille',
      ),
      (icon: Icons.person_outline, label: 'Mon compte'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.border,
            width: 0.8,
          ),
        ),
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
