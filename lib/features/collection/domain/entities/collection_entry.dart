import 'package:equatable/equatable.dart';

import '../../../cards/domain/entities/card_condition.dart';
import '../../../cards/domain/entities/card_variant.dart';

/// Une ligne de la collection de l'utilisateur : une quantité d'une carte,
/// pour une variante et un état donnés.
///
/// La clé d'unicité est le triplet (cardId, variant, condition) — détenir 2
/// Reverse « Neuf » et 1 Reverse « Joué » donne deux entrées distinctes.
class CollectionEntry extends Equatable {
  const CollectionEntry({
    required this.cardId,
    required this.variant,
    required this.condition,
    required this.quantity,
    this.isGraded = false,
    this.gradeScore,
  });

  final String cardId;
  final CardVariantType variant;
  final CardCondition condition;
  final int quantity;
  final bool isGraded;

  /// Note de gradation (ex: 9.5) si la carte est gradée.
  final double? gradeScore;

  /// Clé de regroupement unique.
  String get key => '$cardId|${variant.name}|${condition.name}';

  CollectionEntry copyWith({int? quantity}) {
    return CollectionEntry(
      cardId: cardId,
      variant: variant,
      condition: condition,
      quantity: quantity ?? this.quantity,
      isGraded: isGraded,
      gradeScore: gradeScore,
    );
  }

  @override
  List<Object?> get props =>
      [cardId, variant, condition, quantity, isGraded, gradeScore];
}
