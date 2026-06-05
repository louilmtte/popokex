import 'package:flutter/material.dart';

/// Type énergétique d'une carte Pokémon.
///
/// Utilisé à la fois par le domaine (catégorisation) et par la couche
/// présentation (accents de couleur dynamiques selon le type).
enum PokemonType {
  grass,
  fire,
  water,
  lightning,
  psychic,
  fighting,
  darkness,
  metal,
  fairy,
  dragon,
  colorless;

  /// Reconstruit un [PokemonType] à partir d'une chaîne d'API (insensible à
  /// la casse). Retourne [PokemonType.colorless] par défaut.
  static PokemonType fromApi(String? raw) {
    final value = raw?.toLowerCase().trim();
    return PokemonType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => PokemonType.colorless,
    );
  }

  /// Libellé affichable en français.
  String get label => switch (this) {
        PokemonType.grass => 'Plante',
        PokemonType.fire => 'Feu',
        PokemonType.water => 'Eau',
        PokemonType.lightning => 'Électrik',
        PokemonType.psychic => 'Psy',
        PokemonType.fighting => 'Combat',
        PokemonType.darkness => 'Ténèbres',
        PokemonType.metal => 'Métal',
        PokemonType.fairy => 'Fée',
        PokemonType.dragon => 'Dragon',
        PokemonType.colorless => 'Incolore',
      };
}

/// Associe chaque type Pokémon à sa couleur d'accent et à son dégradé de
/// lueur, réutilisés pour teinter dynamiquement l'UI.
abstract final class PokemonTypeColors {
  static const Map<PokemonType, Color> _primary = {
    PokemonType.grass: Color(0xFF4DB36A),
    PokemonType.fire: Color(0xFFFF7043),
    PokemonType.water: Color(0xFF4FA8FF),
    PokemonType.lightning: Color(0xFFFFD54F),
    PokemonType.psychic: Color(0xFFB667E0),
    PokemonType.fighting: Color(0xFFCE6B3B),
    PokemonType.darkness: Color(0xFF5E6472),
    PokemonType.metal: Color(0xFF9FB0C3),
    PokemonType.fairy: Color(0xFFFF8FC8),
    PokemonType.dragon: Color(0xFF7C6FE0),
    PokemonType.colorless: Color(0xFFB8BEC9),
  };

  /// Couleur d'accent principale d'un type.
  static Color of(PokemonType type) =>
      _primary[type] ?? PokemonTypeColors._primary[PokemonType.colorless]!;

  /// Dégradé radial de lueur utilisé derrière l'image de la carte.
  static RadialGradient glow(PokemonType type) {
    final base = of(type);
    return RadialGradient(
      colors: [
        base.withValues(alpha: 0.45),
        base.withValues(alpha: 0.0),
      ],
      radius: 0.85,
    );
  }
}
