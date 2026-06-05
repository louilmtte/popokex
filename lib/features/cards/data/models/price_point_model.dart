import '../../domain/entities/price_point.dart';

/// DTO de [PricePoint] : (dé)sérialisation JSON depuis l'API de prix.
class PricePointModel extends PricePoint {
  const PricePointModel({
    required super.date,
    required super.value,
  });

  factory PricePointModel.fromJson(Map<String, dynamic> json) {
    return PricePointModel(
      date: DateTime.parse(json['date'] as String),
      value: (json['value'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'value': value,
      };
}
