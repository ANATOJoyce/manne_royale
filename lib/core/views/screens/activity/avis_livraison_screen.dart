import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

class AvisLivraisonScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const AvisLivraisonScreen({super.key, this.onBack});

  @override
  State<AvisLivraisonScreen> createState() => _AvisLivraisonScreenState();
}

class _AvisLivraisonScreenState extends State<AvisLivraisonScreen> {
  // 0 = aucun choix, sinon 1 à 5
  int humeurSelectionnee = 0;

  final List<bool> evaluations = [false, false, false];

  final List<String> emojis = ['🥰', '😊', '😌', '😞', '😠'];

  // Contenu affiché pour chaque emoji (index 0 à 4)
  static const List<_AvisContenu> _contenus = [
    _AvisContenu(
      titre: 'MANNE BIEN\nTOMBÉE',
      sousTitre: 'Consommez sans modération',
      commentaires: [
        'Repas très agréable',
        'Repas très bien emballé',
        'Livraison très bien faite',
      ],
    ),
    _AvisContenu(
      titre: 'MANNE BIEN\nTOMBÉE',
      sousTitre: 'Consommez sans modération',
      commentaires: [
        'Repas très agréable',
        'Repas bien emballé',
        'Livraison bien faite',
      ],
    ),
    _AvisContenu(
      titre: 'MANNE BIEN\nTOMBÉE',
      sousTitre: 'Consommez sans modération',
      commentaires: [
        'Repas agréable',
        'Repas bien emballé',
        'Livraison mal faite',
      ],
    ),
    _AvisContenu(
      titre: 'MANNE BIEN\nTOMBÉE',
      sousTitre: 'Consommez sans modération',
      commentaires: [
        'Repas agréable',
        'Repas mal emballé',
        'Livraison mal faite',
      ],
    ),
    _AvisContenu(
      titre: 'MANNE BIEN\nTOMBÉE',
      sousTitre: 'Consommez sans modération',
      commentaires: [
        'Repas désagréable',
        'Repas mal emballé',
        'Livraison mal faite',
      ],
    ),
  ];

  _AvisContenu get _contenu =>
      _contenus[humeurSelectionnee == 0 ? 0 : humeurSelectionnee - 1];

  void _choisirHumeur(int valeur) {
    setState(() {
      humeurSelectionnee = valeur;
      // Les commentaires changent : on remet les cases à zéro
      for (var i = 0; i < evaluations.length; i++) {
        evaluations[i] = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final contenu = _contenu;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BOUTON RETOUR ET TITRE
            Row(
              children: [
                IconButton(
                  onPressed: widget.onBack,
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: AppColors.olive,
                    size: 20,
                  ),
                  tooltip: 'Retour aux activités',
                ),
                const Text(
                  'Bon appétit',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.authGreen,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),

            const Text(
              'Livrée à 12h18',
              style: TextStyle(fontSize: 9, color: AppColors.muted),
            ),

            const SizedBox(height: 95),

            // BANNIÈRE : le texte change selon l'emoji
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F4E9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD4EBDD)),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Column(
                  key: ValueKey(humeurSelectionnee),
                  children: [
                    Text(
                      contenu.titre,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 27,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF123D2D),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      contenu.sousTitre,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // SÉLECTION DE L'HUMEUR
            Container(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAF2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(emojis.length, (index) {
                  final selectionne = humeurSelectionnee == index + 1;

                  return GestureDetector(
                    onTap: () => _choisirHumeur(index + 1),
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: selectionne ? Colors.white : Colors.transparent,
                        shape: BoxShape.circle,
                        border: selectionne
                            ? Border.all(color: const Color(0xFFD9EFCB))
                            : null,
                      ),
                      child: Text(
                        emojis[index],
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 18),

            // COMMENTAIRES : changent selon l'emoji
            ...List.generate(contenu.commentaires.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      evaluations[index] = !evaluations[index];
                    });
                  },
                  child: Row(
                    children: [
                      Checkbox(
                        value: evaluations[index],
                        activeColor: AppColors.authGreen,
                        visualDensity: VisualDensity.compact,
                        onChanged: (value) {
                          setState(() {
                            evaluations[index] = value ?? false;
                          });
                        },
                      ),
                      Expanded(
                        child: Text(
                          contenu.commentaires[index],
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _AvisContenu {
  final String titre;
  final String sousTitre;
  final List<String> commentaires;

  const _AvisContenu({
    required this.titre,
    required this.sousTitre,
    required this.commentaires,
  });
}
