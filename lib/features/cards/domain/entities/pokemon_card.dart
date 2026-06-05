import 'package:equatable/equatable.dart';

import '../../../../core/theme/pokemon_type_colors.dart';
import 'card_variant.dart';
import 'price_point.dart';

/// Rareté d'une carte (sous-ensemble représentatif du jeu).
enum CardRarity {
  common,
  uncommon,
  rare,
  rareHolo,
  ultraRare,
  secretRare,
  illustrationRare;

  String get label => switch (this) {
        CardRarity.common => 'Commune',
        CardRarity.uncommon => 'Peu commune',
        CardRarity.rare => 'Rare',
        CardRarity.rareHolo => 'Rare Holo',
        CardRarity.ultraRare => 'Ultra Rare',
        CardRarity.secretRare => 'Secrète',
        CardRarity.illustrationRare => 'Illustration Rare',
      };
}

/// Entité métier centrale : une carte Pokémon.
///
/// Immuable et indépendante de toute couche technique (pas de JSON, pas
/// d'Isar ici). C'est le type manipulé par le domaine et la présentation.
class PokemonCard extends Equatable {
  const PokemonCard({
    required this.id,
    required this.name,
    required this.number,
    required this.setId,
    required this.setName,
    required this.rarity,
    required this.type,
    required this.imageUrl,
    required this.largeImageUrl,
    required this.variants,
    this.artist,
    this.priceHistory = const [],
  });

  /// Identifiant unique (ex: `swsh4-25`).
  final String id;
  final String name;

  /// Numéro dans l'extension (ex: `25/185`).
  final String number;
  final String setId;
  final String setName;
  final CardRarity rarity;
  final PokemonType type;

  /// Vignette (listes).
  final String imageUrl;

  /// Image haute résolution (écran de détail).
  final String largeImageUrl;

  /// Variantes disponibles (Normal, Reverse, Holo...).
  final List<CardVariant> variants;
  final String? artist;

  /// Historique de prix de la variante par défaut.
  final List<PricePoint> priceHistory;

  /// Variante par défaut affichée (Normal si dispo, sinon la première).
  CardVariant get defaultVariant => variants.firstWhere(
        (v) => v.type == CardVariantType.normal && v.available,
        orElse: () => variants.first,
      );

  @override
  List<Object?> get props => [id, name, number, setId, variants];
}
