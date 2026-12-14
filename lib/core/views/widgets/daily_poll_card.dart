import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

class DailyPollCard extends StatefulWidget {
  const DailyPollCard({super.key});

  @override
  State<DailyPollCard> createState() => _DailyPollCardState();
}

class _DailyPollCardState extends State<DailyPollCard> {
  int? optionSelectionnee;
  bool afficherVotes = false;

  final List<String> options = [
    'Pinon + Viande de Boeuf',
    'Riz blanc + sauce arachide',
  ];

  final List<int> votes = [0, 0];

  void voter(int index) {
    setState(() {
      if (optionSelectionnee == index) {
        return;
      }

      if (optionSelectionnee != null) {
        votes[optionSelectionnee!]--;
      }

      optionSelectionnee = index;
      votes[index]++;

      afficherVotes = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalVotes = votes.reduce((a, b) => a + b);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFDDF8D9),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFC6EBC0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'QUE VOULEZ-VOUS MANGER DEMAIN MIDI ?',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172B18),
                  ),
                ),
                const SizedBox(height: 10),
                const Row(
                  children: [
                    Icon(Icons.check_circle, size: 13, color: AppColors.olive),
                    SizedBox(width: 5),
                    Text(
                      'Sélectionnez une option',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                    SizedBox(width: 10),
                    Icon(Icons.access_time, size: 13, color: AppColors.olive),
                    SizedBox(width: 5),
                    Text(
                      'Se termine dans 2 h',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 17),

                ...List.generate(options.length, (index) {
                  final selectionne = optionSelectionnee == index;

                  final pourcentage = totalVotes == 0
                      ? 0.0
                      : votes[index] / totalVotes;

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
                                  options[index],
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFF172B18),
                                  ),
                                ),
                              ),
                              Text(
                                '${votes[index]}',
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
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.olive,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '08:42  ✓',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFC6EBC0)),

          SizedBox(
            width: double.infinity,
            height: 43,
            child: TextButton(
              onPressed: () {
                setState(() {
                  afficherVotes = !afficherVotes;
                });
              },
              child: Text(
                afficherVotes ? 'Masquer les votes' : 'Voir les votes',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
