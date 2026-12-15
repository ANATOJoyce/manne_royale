import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:manne_royale/core/data/tournee_simulation.dart';
import 'package:manne_royale/core/services/geocoding_service.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/views/screens/livreur/activites_screen.dart';
import 'package:manne_royale/core/views/widgets/tracking_map_widget.dart';

const Color _alertRed = Color(0xFFB4402F);
const Color _successGreen = Color(0xFF16A34A);

class MaTourneeScreen extends StatefulWidget {
  const MaTourneeScreen({super.key});

  @override
  State<MaTourneeScreen> createState() => _MaTourneeScreenState();
}

class _MaTourneeScreenState extends State<MaTourneeScreen> {
  int _selectedIndex = 0;

  // Données simulées : 75 repas assignés
  late final List<TourneeItem> _items = genererTourneeSimulee(total: 75);

  // États basés sur l'id des cartes (les indices changent après chaque livraison)
  String? _expandedIncidentId;
  String? _showIncidentFormId;
  String? _raccourciId; // alerte de ravitaillement passée en mode "raccourci"

  final Set<String> _selectedIncidents = {};

  // Prochaine étape = première carte de la liste
  TourneeItem? get _current => _items.isEmpty ? null : _items.first;

  String get _coordinates {
    final c = _current;
    if (c == null) return '—';
    return '${c.latitude.toStringAsFixed(5)}, ${c.longitude.toStringAsFixed(5)}';
  }

  int get _livraisonsRestantes =>
      _items.where((e) => !e.isRavitaillement).length;

  int get _packsRestants => (_livraisonsRestantes / kPackSize).ceil();

  AddressResult _toAddress(TourneeItem item) => AddressResult(
    name: item.lieu,
    address: item.adresse,
    latitude: item.latitude,
    longitude: item.longitude,
  );

  void _copyCoordinates() {
    Clipboard.setData(ClipboardData(text: _coordinates));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Coordonnées copiées avec succès.')),
    );
  }

  void _onNavigationTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _removeItem(TourneeItem item) {
    setState(() {
      _items.removeWhere((e) => e.id == item.id);
      if (_expandedIncidentId == item.id) {
        _expandedIncidentId = null;
        _showIncidentFormId = null;
        _selectedIncidents.clear();
      }
      if (_raccourciId == item.id) _raccourciId = null;
    });
  }

  void _accepterRaccourci(TourneeItem item) {
    _removeItem(item);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.olive,
        content: Text('Raccourci demandé. Nouvel itinéraire en cours…'),
      ),
    );
    // TODO: appeler RoutingService pour recalculer l'itinéraire
  }

  void _refuserRaccourci(TourneeItem item) {
    // Le signal disparaît, le livreur garde l'itinéraire normal
    _removeItem(item);
  }

  @override
  Widget build(BuildContext context) {
    // Les pages sont construites dans build() pour que setState
    // mette bien à jour l'écran de tournée.
    final pages = <Widget>[
      _buildTourneePage(),
      const _LivreurPlaceholderScreen(
        icon: Icons.headset_mic_outlined,
        title: 'Support',
        description: 'Besoin d’aide ? Notre équipe sera bientôt disponible.',
      ),
      const ActivitesScreen(),
      const _LivreurPlaceholderScreen(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Mon portefeuille',
        description: 'Retrouvez bientôt ici vos revenus et vos paiements.',
      ),
      const _LivreurPlaceholderScreen(
        icon: Icons.person_outline,
        title: 'Mon compte',
        description: 'La gestion de votre profil sera bientôt disponible.',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(index: _selectedIndex, children: pages),
            ),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  // PAGE MA TOURNEE
  Widget _buildTourneePage() {
    final visibleItems = _items.take(3).toList();

    return Stack(
      children: [
        // CARTE REELLE (sous l'en-tête et la barre de coordonnées)
        Positioned(
          top: 102,
          left: 0,
          right: 0,
          bottom: 0,
          child: _current == null
              ? const SizedBox.shrink()
              : TrackingMapWidget(
                  // La clé recrée la carte à chaque nouvelle destination :
                  // GPS et détection d'arrivée repartent à zéro.
                  key: ValueKey(_current!.id),
                  modeLivreur: true,
                  destination: _toAddress(_current!),
                  onLivreurArrive: () {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Vous êtes arrivé à destination.'),
                      ),
                    );
                  },
                ),
        ),

        // EN-TETE
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            color: AppColors.canvas,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            height: 103,
            child: Column(
              children: [
                Row(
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
                      child: Column(
                        children: [
                          Text(
                            'Packs restant $_packsRestants',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.ink,
                            ),
                          ),
                          Text(
                            'À livrer $_livraisonsRestantes',
                            style: const TextStyle(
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
                const SizedBox(height: 10),

                // COORDONNEES GPS
                Container(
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
                      const Icon(Icons.chevron_left, color: AppColors.olive),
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
                      InkWell(
                        onTap: _copyCoordinates,
                        child: const Padding(
                          padding: EdgeInsets.all(2),
                          child: Icon(
                            Icons.copy,
                            color: AppColors.muted,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // LOCALISATION
        Positioned(
          right: 17,
          top: 172,
          child: Material(
            color: AppColors.white,
            shape: const CircleBorder(),
            elevation: 2,
            child: IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Le recentrage sur votre position sera connecté prochainement.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.my_location, color: AppColors.olive),
            ),
          ),
        ),

        // LISTE DES LIVRAISONS
        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 2, bottom: 7),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Manne du Jour',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                  if (visibleItems.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Tournée terminée 🎉',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.olive,
                        ),
                      ),
                    )
                  else
                    for (var i = 0; i < visibleItems.length; i++)
                      _buildItem(visibleItems[i], i),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItem(TourneeItem item, int index) {
    return item.isRavitaillement
        ? _ravitaillementCard(item)
        : _deliveryCard(item, index);
  }

  // ALERTE RAVITAILLEMENT (rouge) -> RACCOURCI (vert)
  Widget _ravitaillementCard(TourneeItem item) {
    if (_raccourciId == item.id) {
      return Padding(
        key: ValueKey('raccourci-${item.id}'),
        padding: const EdgeInsets.only(bottom: 9),
        child: _RaccourciCard(
          item: item,
          onOui: () => _accepterRaccourci(item),
          onNon: () => _refuserRaccourci(item),
        ),
      );
    }

    return Padding(
      key: ValueKey('alert-${item.id}'),
      padding: const EdgeInsets.only(bottom: 9),
      child: Dismissible(
        key: ValueKey(item.id),
        direction: DismissDirection.startToEnd,
        // On ne supprime pas la carte : on la bascule en mode "raccourci"
        confirmDismiss: (_) async {
          setState(() => _raccourciId = item.id);
          return false;
        },
        background: _swipeBackground(
          const Color.fromARGB(255, 0, 0, 0),
          Icons.alt_route,
        ),
        child: _RavitaillementCard(item: item),
      ),
    );
  }

  // CARTE DE LIVRAISON
  Widget _deliveryCard(TourneeItem item, int index) {
    final isExpanded = _expandedIncidentId == item.id;
    // Seule la 1re carte se glisse (ordre respecté), pas quand le formulaire est ouvert
    final canSwipe = index == 0 && !isExpanded;

    return Column(
      key: ValueKey('wrap-${item.id}'),
      children: [
        Dismissible(
          key: ValueKey(item.id),
          direction: canSwipe
              ? DismissDirection.startToEnd
              : DismissDirection.none,
          onDismissed: (_) => _removeItem(item),
          background: _swipeBackground(
            const Color.fromARGB(193, 170, 170, 170),
            Icons.check_circle,
          ),
          child: Material(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                setState(() {
                  _showIncidentFormId = null;
                  _selectedIncidents.clear();
                  _expandedIncidentId = isExpanded ? null : item.id;
                });
              },
              child: SizedBox(
                height: 64,
                child: Row(
                  children: [
                    Container(
                      width: 55,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.leaf,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.coffee_outlined,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stop · ${item.lieu}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.ink,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                item.code,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: _successGreen,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.chat,
                                  size: 9,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${item.repas} repas · ETA ${item.etaMin} min · ${item.heureCible} cible',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.muted,
                            ),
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
          ),
        ),
        const SizedBox(height: 4),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 250),
          crossFadeState: isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: _showIncidentFormId == item.id
              ? _buildIncidentField()
              : _buildIncidentQuestion(item),
        ),
        const SizedBox(height: 5),
      ],
    );
  }

  Widget _swipeBackground(Color color, IconData icon) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: 22),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }

  // QUESTION INCIDENT
  Widget _buildIncidentQuestion(TourneeItem item) {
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
                        _showIncidentFormId = item.id;
                        _selectedIncidents.clear();
                      });
                    }),
                    const SizedBox(width: 8),
                    _incidentButton('Non', () {
                      setState(() {
                        _expandedIncidentId = null;
                        _showIncidentFormId = null;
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

  // FORMULAIRE INCIDENT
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

  // CASES INCIDENT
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

  // BOUTONS OUI / NON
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

  // SOUMISSION INCIDENT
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
      _showIncidentFormId = null;
      _expandedIncidentId = null;
    });
  }

  // NAVIGATION INFERIEURE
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

// CARTE ROUGE : DERNIER PACK
class _RavitaillementCard extends StatelessWidget {
  final TourneeItem item;
  const _RavitaillementCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 255, 255, 255),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 58,
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 122, 12, 4),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.coffee_outlined,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dernier Pack, Se rendre au prochain point de ravitaillement',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Durée du trajet : ${item.dureeTrajetMin} min',
                  style: const TextStyle(fontSize: 10, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// CARTE VERTE : RACCOURCI
class _RaccourciCard extends StatelessWidget {
  final TourneeItem item;
  final VoidCallback onOui;
  final VoidCallback onNon;

  const _RaccourciCard({
    required this.item,
    required this.onOui,
    required this.onNon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 255, 255, 255),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      item.code,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chat,
                        size: 9,
                        color: _successGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                const Text(
                  'Gagner 2 min en raccourci ?',
                  style: TextStyle(fontSize: 11, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _answerButton(
                      'Oui',
                      Colors.green,
                      const Color.fromARGB(255, 255, 255, 255),
                      onOui,
                    ),
                    const SizedBox(width: 10),
                    _answerButton('Non', _alertRed, Colors.white, onNon),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 53,
            height: 57,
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

  Widget _answerButton(String label, Color bg, Color fg, VoidCallback onTap) {
    return SizedBox(
      width: 66,
      height: 26,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          padding: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// ECRANS PROVISOIRES DU LIVREUR
class _LivreurPlaceholderScreen extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _LivreurPlaceholderScreen({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.canvas,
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
