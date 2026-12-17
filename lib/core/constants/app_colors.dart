import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFE53935);       // bold red – appetite-stimulating
  static const Color primaryDark = Color(0xFFB71C1C);
  static const Color primaryLight = Color(0xFFFFCDD2);
  static const Color accent = Color(0xFFFFD600);        // vibrant fast-food yellow accent
  static const Color accentBright = Color(0xFFFFFF00);  // pure #FFFF00 highlight
  static const Color accentLight = Color(0xFFFFF9C4);   // soft yellow highlight
  static const Color accentDark = Color(0xFFFF8F00);

  // Neutrals
  static const Color background = Color(0xFFFFF59D);    // lively fast-food yellow canvas
  static const Color surface = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE0D28A);       // warm yellow-toned border/divider
  static const Color cardBorder = Color(0xFFFBC02D);

  // Text
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF4E453D);
  static const Color textHint = Color(0xFF7A7067);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status
  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFFA000);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF1E88E5);

  // Order status chip colours
  static const Color statusPending = Color(0xFFFFA000);
  static const Color statusAccepted = Color(0xFF1E88E5);
  static const Color statusPreparing = Color(0xFF8E24AA);
  static const Color statusReady = Color(0xFF43A047);
  static const Color statusCompleted = Color(0xFF43A047);

  // E-Wallets (UI simulation)
  static const Color gcashBlue = Color(0xFF007DFE);
  static const Color mayaGreen = Color(0xFF00B45A);

  // Cart & pricing
  static const Color cartBadge = Color(0xFFFFFF00);
  static const Color priceTag = Color(0xFFE53935);
}
