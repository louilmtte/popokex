import 'package:equatable/equatable.dart';

/// Résultat d'un scan de carte : l'identifiant reconnu et un indice de
/// confiance renvoyé par le moteur de reconnaissance visuelle.
class ScanResult extends Equatable {
  const ScanResult({
    required this.cardId,
    required this.confidence,
    this.matchedName,
  });

  final String cardId;

  /// Score de confiance entre 0 et 1.
  final double confidence;
  final String? matchedName;

  @override
  List<Object?> get props => [cardId, confidence, matchedName];
}
