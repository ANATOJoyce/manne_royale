import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  static final TextStyle display = GoogleFonts.poppins(
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static final TextStyle heading = GoogleFonts.poppins(
    fontSize: 26,
    height: 34 / 26,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static final TextStyle section = GoogleFonts.poppins(
    fontSize: 19,
    height: 28 / 19,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static final TextStyle body = GoogleFonts.poppins(
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );
}
