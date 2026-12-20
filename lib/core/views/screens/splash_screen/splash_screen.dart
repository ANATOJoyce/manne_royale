import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:manne_royale/core/views/screens/accueil/accueil_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startSequence();
  }

  void _startSequence() {
    // PAGE 1 : LOGO pendant 3 secondes
    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      setState(() => currentPage = 1);

      // PAGE 2 : LÉGUMES + MARMITE + TEXTE
      _timer = Timer(const Duration(seconds: 5), () {
        if (!mounted) return;

        setState(() => currentPage = 2);

        // PAGE 3 : ET VOTRE MANNE TOMBE
        _timer = Timer(const Duration(seconds: 5), () {
          if (!mounted) return;

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const AccueilScreen()),
          );
        });
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SizedBox.expand(
          child: ColoredBox(
            color: Colors.white,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 800),
              child: _buildCurrentPage(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (currentPage) {
      case 0:
        return _buildLogoPage();
      case 1:
        return _buildFirstPage();
      default:
        return _buildSecondPage();
    }
  }

  // PAGE 1 : LOGO
  Widget _buildLogoPage() {
    return SizedBox.expand(
      key: const ValueKey('logo'),
      child: Center(
        child: Image.asset(
          'assets/images/logo.png',
          width: MediaQuery.of(context).size.width * 0.90,
          height: MediaQuery.of(context).size.height * 0.70,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  // PAGE 2 : LÉGUMES + MARMITE + TEXTE
  Widget _buildFirstPage() {
    return LayoutBuilder(
      key: const ValueKey('first'),
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final width = constraints.maxWidth;

        return SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Column(
            children: [
              const Spacer(flex: 1),

              // LÉGUMES
              Image.asset(
                'assets/images/legumes.png',
                width: width * 0.85,
                height: height * 0.27,
                fit: BoxFit.contain,
              ),

              // MARMITE
              Image.asset(
                'assets/images/marmite.png',
                width: width * 0.98,
                height: height * 0.45,
                fit: BoxFit.contain,
              ),

              const Spacer(),

              // TEXTE
              Padding(
                padding: const EdgeInsets.only(bottom: 25),
                child: Text(
                  'Un peu d’effort ...',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.kaushanScript(
                    fontSize: 23,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // PAGE 3 : ET VOTRE MANNE TOMBE
  Widget _buildSecondPage() {
    return SizedBox.expand(
      key: const ValueKey('second'),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 25),
          child: Text(
            'Et votre Manne tombe ...',
            textAlign: TextAlign.center,
            style: GoogleFonts.kaushanScript(fontSize: 23, color: Colors.black),
          ),
        ),
      ),
    );
  }
}
