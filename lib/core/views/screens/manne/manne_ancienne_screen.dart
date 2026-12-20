import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';
import 'package:manne_royale/core/utils/app_text_styles.dart';

class RepasSpin {
  final String nom;
  final String image;

  const RepasSpin({required this.nom, required this.image});
}

class ManneAncienneScreen extends StatefulWidget {
  const ManneAncienneScreen({super.key});

  @override
  State<ManneAncienneScreen> createState() => _ManneAncienneScreenState();
}

class _ManneAncienneScreenState extends State<ManneAncienneScreen>
    with SingleTickerProviderStateMixin {
  final math.Random random = math.Random();

  final List<RepasSpin> repas = [
    const RepasSpin(
      nom: 'Riz au poulet',
      image: 'assets/images/menu_riz_poulet.jpeg',
    ),
    const RepasSpin(
      nom: 'Spaghetti',
      image: 'assets/images/menu_spaghetti.jpeg',
    ),
    const RepasSpin(
      nom: 'Riz à la viande',
      image: 'assets/images/menu_riz_poulet.jpeg',
    ),
    const RepasSpin(
      nom: 'Fufu et sauce',
      image: 'assets/images/menu_pate.jpeg',
    ),
    const RepasSpin(
      nom: 'Riz au gras',
      image: 'assets/images/menu_riz_gras.jpeg',
    ),
  ];

  // Les cinq autres secteurs sont des cases perdantes.
  final List<int?> casesSpin = [0, null, 1, null, 2, null, 3, null, 4, null];

  late final AnimationController controller;

  double rotationActuelle = 0;
  double rotationDepart = 0;
  double rotationFinale = 0;

  bool isSpinning = false;
  bool aDejaJoue = false;

  int? indexGagnant;
  RepasSpin? repasGagne;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );

    controller.addListener(() {
      final progression = Curves.easeOutQuart.transform(controller.value);

      setState(() {
        rotationActuelle =
            rotationDepart + (rotationFinale - rotationDepart) * progression;
      });
    });

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        final index = indexGagnant;

        if (index == null) return;

        final resultat = casesSpin[index];

        setState(() {
          isSpinning = false;
          aDejaJoue = true;
          repasGagne = resultat == null ? null : repas[resultat];
        });

        if (resultat == null) {
          afficherEchec();
        } else {
          afficherGagnant(repas[resultat]);
        }
      }
    });
  }

  void lancerSpin() {
    if (isSpinning || aDejaJoue) return;

    final indexChoisi = random.nextInt(casesSpin.length);

    setState(() {
      isSpinning = true;
      indexGagnant = indexChoisi;
    });

    final angleSecteur = 2 * math.pi / casesSpin.length;

    final angleCible = (2 * math.pi) - ((indexChoisi + 0.5) * angleSecteur);

    final angleActuel = rotationActuelle % (2 * math.pi);

    final ajustement = (angleCible - angleActuel + 2 * math.pi) % (2 * math.pi);

    rotationDepart = rotationActuelle;

    rotationFinale = rotationActuelle + (6 * 2 * math.pi) + ajustement;

    controller.forward(from: 0);
  }

  void afficherGagnant(RepasSpin resultat) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.emoji_events,
                    color: AppColors.amber,
                    size: 55,
                  ),
                  const SizedBox(height: 10),
                  Text('Félicitations !', style: AppTextStyles.heading),
                  const SizedBox(height: 8),
                  Text(
                    'Vous avez gagné un repas !',
                    style: AppTextStyles.body.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 18),

                  // Photo du repas gagné
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      resultat.image,
                      width: double.infinity,
                      height: 190,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 190,
                          width: double.infinity,
                          color: AppColors.tint,
                          child: const Icon(
                            Icons.restaurant,
                            size: 65,
                            color: AppColors.olive,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    resultat.nom,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.section.copyWith(
                      color: AppColors.olive,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'Ce repas vous est offert par la Manne Royale.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(color: AppColors.muted),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.olive,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Merci !'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void afficherEchec() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.sentiment_dissatisfied_outlined,
                color: AppColors.muted,
                size: 60,
              ),
              const SizedBox(height: 15),
              Text('Pas de chance !', style: AppTextStyles.heading),
              const SizedBox(height: 10),
              Text(
                'La roue est tombée sur une case vide. '
                'Vous pourrez retenter votre chance demain.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.muted),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Fermer',
                style: TextStyle(color: AppColors.olive),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.olive,
        elevation: 0,
        title: Text('Manne Ancienne', style: AppTextStyles.section),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Text(
                      'WIN PIZ',
                      style: AppTextStyles.heading.copyWith(
                        color: AppColors.olive,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tentez votre chance et remportez un repas offert !',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Une seule participation par jour.',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Text('Tentez votre chance !', style: AppTextStyles.section),

              const SizedBox(height: 8),

              Text(
                'Faites tourner la roue et découvrez si vous remportez un repas offert.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.muted),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: 310,
                height: 310,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.rotate(
                      angle: rotationActuelle,
                      child: CustomPaint(
                        size: const Size(300, 300),
                        painter: RoueRepasPainter(
                          repas: repas,
                          cases: casesSpin,
                        ),
                      ),
                    ),

                    const Positioned(
                      top: 0,
                      child: Icon(
                        Icons.arrow_drop_down,
                        size: 55,
                        color: AppColors.red,
                      ),
                    ),

                    Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        color: AppColors.olive,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 4),
                      ),
                      child: const Icon(
                        Icons.restaurant,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isSpinning || aDejaJoue ? null : lancerSpin,
                  icon: Icon(isSpinning ? Icons.hourglass_top : Icons.casino),
                  label: Text(
                    isSpinning
                        ? 'La roue tourne...'
                        : aDejaJoue
                        ? 'Participation terminée'
                        : 'LANCER LE SPIN',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.olive,
                    disabledBackgroundColor: AppColors.border,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              if (aDejaJoue)
                Text(
                  repasGagne == null
                      ? 'Vous pourrez participer à nouveau demain.'
                      : 'Votre repas gagné : ${repasGagne!.nom}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.olive,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class RoueRepasPainter extends CustomPainter {
  final List<RepasSpin> repas;
  final List<int?> cases;

  RoueRepasPainter({required this.repas, required this.cases});

  @override
  void paint(Canvas canvas, Size size) {
    if (cases.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final angleSecteur = 2 * math.pi / cases.length;

    final couleurs = [
      AppColors.olive,
      AppColors.leaf,
      AppColors.ink,
      AppColors.authGreen,
      AppColors.muted,
    ];

    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < cases.length; i++) {
      final startAngle = -math.pi / 2 + i * angleSecteur;
      final indexRepas = cases[i];

      paint.color = indexRepas == null
          ? AppColors.border
          : couleurs[indexRepas % couleurs.length];

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        angleSecteur,
        true,
        paint,
      );

      final textAngle = startAngle + angleSecteur / 2;

      final position = Offset(
        center.dx + math.cos(textAngle) * radius * 0.64,
        center.dy + math.sin(textAngle) * radius * 0.64,
      );

      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(textAngle + math.pi / 2);

      final nom = indexRepas == null ? 'VIDE' : repas[indexRepas].nom;

      final textPainter = TextPainter(
        text: TextSpan(
          text: nom,
          style: TextStyle(
            color: indexRepas == null ? AppColors.muted : AppColors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );

      textPainter.layout(maxWidth: 80);

      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );

      canvas.restore();
    }

    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..color = AppColors.amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  @override
  bool shouldRepaint(covariant RoueRepasPainter oldDelegate) => true;
}
