import 'package:equatable/equatable.dart';

/// Un point de l'historique de prix : une valeur de marché à une date donnée.
///
/// La série de [PricePoint] alimente le graphique d'évolution sur l'écran de
/// détail.
class PricePoint extends Equatable {
  const PricePoint({
    required this.date,
    required this.value,
  });

  final DateTime date;

  /// Valeur de marché (en euros) à cette date.
  final double value;

  @override
  List<Object?> get props => [date, value];
}

/// Helpers d'agrégation sur une série de points de prix.
extension PriceHistoryX on List<PricePoint> {
  double get minValue =>
      isEmpty ? 0 : map((p) => p.value).reduce((a, b) => a < b ? a : b);

  double get maxValue =>
      isEmpty ? 0 : map((p) => p.value).reduce((a, b) => a > b ? a : b);

  /// Variation en pourcentage entre le premier et le dernier point.
  double get changePercent {
    if (length < 2 || first.value == 0) return 0;
    return ((last.value - first.value) / first.value) * 100;
  }
}
