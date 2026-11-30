import 'package:flutter/material.dart';

import 'core/views/screens/splash_screen/splash_screen.dart';

import 'package:manne_royale/core/views/screens/accueil/accueil_screen.dart';

void main() {
  runApp(const ManneRoyaleApp());
}

class ManneRoyaleApp extends StatelessWidget {
  const ManneRoyaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'La Manne Royale',
      home: const AccueilScreen(),
    );
  }
}
