import 'package:equatable/equatable.dart';

/// Genre de variante d'une carte (impacte fortement la valeur marchande).
enum CardVariantType {
  normal,
  reverseHolo,
  holo,
  firstEdition,
  promo,
  graded; // Gradée (PSA/CGC...)

  String get label => switch (this) {
        CardVariantType.normal => 'Normal',
        CardVariantType.reverseHolo => 'Reverse',
        CardVariantType.holo => 'Holo',
        CardVariantType.firstEdition => '1ère Édition',
        CardVariantType.promo => 'Promo',
        CardVariantType.graded => 'Gradée',
      };
}

/// Une variante concrète d'une carte, avec son prix de marché courant.
///
/// Une même carte (`PokemonCard`) expose généralement plusieurs variantes
/// (ex: Normal et Reverse), chacune ayant son propre prix.
class CardVariant extends Equatable {
  const CardVariant({
    required this.type,
    required this.marketPrice,
    this.available = true,
  });

  final CardVariantType type;

  /// Prix de marché estimé (en euros) pour cette variante.
  final double marketPrice;

  /// Indique si cette variante existe pour la carte (certaines cartes n'ont
  /// pas de version Reverse, par exemple).
  final bool available;

  @override
  List<Object?> get props => [type, marketPrice, available];
}
