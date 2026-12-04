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

      // PAGE 2 : LEGUMES + MARMITE + TEXTE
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
      backgroundColor: const Color(0xFFE8EAE7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 5),
          child: Container(
            width: double.infinity,
            color: const Color(0xFFF8FAF6),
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
    return Center(
      key: const ValueKey('logo'),
      child: Image.asset(
        'assets/images/logo.png',
        width: MediaQuery.of(context).size.width * 0.85,
        height: MediaQuery.of(context).size.height * 0.55,
        fit: BoxFit.contain,
      ),
    );
  }

  // PAGE 2 : LEGUMES + MARMITE + TEXTE
  Widget _buildFirstPage() {
    return LayoutBuilder(
      key: const ValueKey('first'),
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final width = constraints.maxWidth;

        return Column(
          children: [
            const Spacer(flex: 2),

            Image.asset(
              'assets/images/legumes.png',
              width: width * 0.70,
              height: height * 0.25,
              fit: BoxFit.contain,
            ),

            Image.asset(
              'assets/images/marmite.png',
              width: width * 0.96,
              height: height * 0.42,
              fit: BoxFit.contain,
            ),

            const Spacer(),

            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(
                'Un peu d’effort ...',
                style: GoogleFonts.kaushanScript(
                  fontSize: 23,
                  color: Colors.black,
                ),
              ),
            ),
          ],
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
          padding: const EdgeInsets.only(bottom: 20),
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
