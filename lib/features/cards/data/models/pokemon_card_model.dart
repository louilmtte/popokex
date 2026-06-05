import '../../../../core/theme/pokemon_type_colors.dart';
import '../../domain/entities/pokemon_card.dart';
import 'card_variant_model.dart';
import 'price_point_model.dart';

/// DTO de [PokemonCard] : pont entre le JSON de l'API et l'entité du domaine.
class PokemonCardModel extends PokemonCard {
  const PokemonCardModel({
    required super.id,
    required super.name,
    required super.number,
    required super.setId,
    required super.setName,
    required super.rarity,
    required super.type,
    required super.imageUrl,
    required super.largeImageUrl,
    required super.variants,
    super.artist,
    super.priceHistory,
  });

  factory PokemonCardModel.fromJson(Map<String, dynamic> json) {
    final images = json['images'] as Map<String, dynamic>? ?? const {};
    final setJson = json['set'] as Map<String, dynamic>? ?? const {};
    final types = json['types'] as List<dynamic>?;
    final firstType =
        (types != null && types.isNotEmpty) ? types.first as String : null;

    return PokemonCardModel(
      id: json['id'] as String,
      name: json['name'] as String,
      number: json['number'] as String? ?? '',
      setId: setJson['id'] as String? ?? '',
      setName: setJson['name'] as String? ?? '',
      rarity: _parseRarity(json['rarity'] as String?),
      type: PokemonType.fromApi(firstType),
      imageUrl: images['small'] as String? ?? '',
      largeImageUrl: images['large'] as String? ?? images['small'] as String? ?? '',
      artist: json['artist'] as String?,
      variants: (json['variants'] as List<dynamic>?)
              ?.map((e) => CardVariantModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      priceHistory: (json['priceHistory'] as List<dynamic>?)
              ?.map((e) => PricePointModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  static CardRarity _parseRarity(String? raw) {
    return switch (raw?.toLowerCase()) {
      'common' => CardRarity.common,
      'uncommon' => CardRarity.uncommon,
      'rare' => CardRarity.rare,
      'rare holo' => CardRarity.rareHolo,
      'ultra rare' => CardRarity.ultraRare,
      'secret rare' => CardRarity.secretRare,
      'illustration rare' => CardRarity.illustrationRare,
      _ => CardRarity.common,
    };
  }
}
