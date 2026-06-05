import 'package:flutter/material.dart';

/// Palette « Neo-Dark » de PopoKex.
///
/// Les couleurs sont volontairement désaturées pour le fond afin de laisser
/// les visuels des cartes ressortir, avec des accents néon réservés aux
/// éléments interactifs et aux indicateurs de progression.
abstract final class AppColors {
  // --- Surfaces ------------------------------------------------------------
  static const Color background = Color(0xFF0B0D12);
  static const Color surface = Color(0xFF13161D);
  static const Color surfaceElevated = Color(0xFF1B1F29);
  static const Color surfaceOverlay = Color(0xFF242936);

  // --- Texte ---------------------------------------------------------------
  static const Color textPrimary = Color(0xFFF5F7FA);
  static const Color textSecondary = Color(0xFF9AA3B2);
  static const Color textTertiary = Color(0xFF5C6473);

  // --- Accents -------------------------------------------------------------
  static const Color accent = Color(0xFF6C5CE7); // Violet électrique
  static const Color accentSecondary = Color(0xFF00D2FF); // Cyan néon
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF1C40F);
  static const Color danger = Color(0xFFFF5C5C);

  // --- Effets / lueurs -----------------------------------------------------
  static const Color holoGlow = Color(0xFF8A7CFF);
  static const Color shimmerBase = Color(0xFF1B1F29);
  static const Color shimmerHighlight = Color(0xFF2C3242);

  /// Dégradé d'arrière-plan utilisé sur les écrans de détail.
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF13161D), Color(0xFF0B0D12)],
  );
}
