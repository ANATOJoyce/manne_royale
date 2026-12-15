import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

import 'core/views/screens/splash_screen/splash_screen.dart';

void main() {
    WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.authBackground,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(const ManneRoyaleApp());
}

class ManneRoyaleApp extends StatelessWidget {
  const ManneRoyaleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'La Manne Royale',
      home: const SplashScreen(),
    );
  }
}
