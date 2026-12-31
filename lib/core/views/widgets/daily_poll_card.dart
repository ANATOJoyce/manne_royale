
import 'package:flutter/material.dart';
import 'package:manne_royale/core/services/api_service.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

class DailyPollCard extends StatefulWidget {
  const DailyPollCard({super.key});

  @override
  State<DailyPollCard> createState() => _DailyPollCardState();
}

class _DailyPollCardState extends State<DailyPollCard> {
  Map<String, dynamic>? poll;
  List<Map<String, dynamic>> options = [];

  int? optionSelectionnee;
  bool afficherVotes = false;
  bool chargement = true;
  bool voteEnCours = false;
  String? erreur;

  @override
  void initState() {
    super.initState();
    chargerSondage();
  }

  Future<void> chargerSondage() async {
    try {
      final response = await ApiService.getPoll();

      dynamic data = response['data'] ?? response;

      // Certains retours peuvent contenir une liste de sondages.
      if (data is List) {
        data = data.isNotEmpty ? data.first : null;
      }

      if (data is! Map) {
        throw Exception('Format de sondage invalide.');
      }

      final sondage = Map<String, dynamic>.from(data);

      final rawOptions = sondage['options'] is List
          ? sondage['options'] as List
          : <dynamic>[];

      final nouvellesOptions = rawOptions
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      if (!mounted) return;

      setState(() {
        poll = sondage;
        options = nouvellesOptions;
        chargement = false;
        erreur = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        chargement = false;
        erreur = e.toString();
      });
    }
  }

  Future<void> voter(int index) async {
    if (voteEnCours || optionSelectionnee != null) return;

    final pollId = int.tryParse('${poll?['id']}');
    final optionId = int.tryParse('${options[index]['id']}');

    if (pollId == null || optionId == null) {
      setState(() {
        erreur = 'Identifiant du sondage ou de l’option invalide.';
      });
      return;
    }

    setState(() {
      voteEnCours = true;
      erreur = null;
    });

    try {
      await ApiService.votePoll(
        pollId: pollId,
        optionId: optionId,
      );

      if (!mounted) return;

      setState(() {
        optionSelectionnee = index;
        afficherVotes = true;
      });

      // Recharge les résultats après le vote.
      await chargerSondage();
      
      if (!mounted) return;

      setState(() {
        optionSelectionnee = index;
        afficherVotes = true;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erreur = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          voteEnCours = false;
        });
      }
    }
  }

  int _nombreVotes(Map<String, dynamic> option) {
    final value = option['votes'] ??
        option['votes_count'] ??
        option['vote_count'] ??
        0;

    return int.tryParse(value.toString()) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    if (chargement) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(
            color: AppColors.olive,
          ),
        ),
      );
    }

    if (erreur != null && poll == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFDDF8D9),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          children: [
            const Text(
              'Impossible de charger le sondage.',
              style: TextStyle(color: Color(0xFF172B18)),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                setState(() {
                  chargement = true;
                });
                chargerSondage();
              },
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (poll == null || options.isEmpty) {
      return const SizedBox.shrink();
    }

    final question = poll!['question']?.toString() ??
        poll!['title']?.toString() ??
        'QUE VOULEZ-VOUS MANGER DEMAIN MIDI ?';

    final totalVotes = options.fold<int>(
      0,
      (total, option) => total + _nombreVotes(option),
    );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFDDF8D9),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFC6EBC0)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question.toUpperCase(),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Color(0xFF172B18),
              ),
            ),
            const SizedBox(height: 10),
            const Row(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 13,
                  color: AppColors.olive,
                ),
                SizedBox(width: 5),
                Text(
                  'Sélectionnez une option',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 17),

            ...List.generate(options.length, (index) {
              final option = options[index];
              final optionId = option['id'];

              final selectionne = optionSelectionnee != null &&
                  options[optionSelectionnee!]['id'] == optionId;

              final votes = _nombreVotes(option);

              final pourcentage = totalVotes == 0
                  ? 0.0
                  : votes / totalVotes;

              final texte = option['label']?.toString() ??
                  option['name']?.toString() ??
                  option['text']?.toString() ??
                  'Option ${index + 1}';

              return Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => voter(index),
                      child: Row(
                        children: [
                          Icon(
                            selectionne
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: AppColors.olive,
                            size: 23,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              texte,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Color(0xFF172B18),
                              ),
                            ),
                          ),
                          if (afficherVotes)
                            Text(
                              '$votes',
                              style: const TextStyle(fontSize: 13),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    Padding(
                      padding: const EdgeInsets.only(left: 33),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: afficherVotes ? pourcentage : 0,
                          minHeight: 9,
                          backgroundColor: const Color(0xFFC4E5BC),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(
                            AppColors.olive,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            if (voteEnCours)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(
                    color: AppColors.olive,
                  ),
                ),
              ),

            if (erreur != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  erreur!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 11,
                  ),
                ),
              ),

            if (afficherVotes)
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '$totalVotes votes',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
