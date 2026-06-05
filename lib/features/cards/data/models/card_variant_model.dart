import '../../domain/entities/card_variant.dart';

/// DTO de [CardVariant].
class CardVariantModel extends CardVariant {
  const CardVariantModel({
    required super.type,
    required super.marketPrice,
    super.available,
  });

  factory CardVariantModel.fromJson(Map<String, dynamic> json) {
    return CardVariantModel(
      type: CardVariantType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => CardVariantType.normal,
      ),
      marketPrice: (json['marketPrice'] as num?)?.toDouble() ?? 0,
      available: json['available'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'marketPrice': marketPrice,
        'available': available,
      };
}
