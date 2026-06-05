import 'dart:async';
import 'dart:typed_data';

import '../../domain/entities/scan_result.dart';

/// Contrat du moteur de reconnaissance visuelle de cartes.
///
/// L'implémentation future pourra reposer sur un modèle on-device (TFLite /
/// ML Kit) ou un service distant. Le reste de l'app ne dépend que de cette
/// abstraction.
abstract interface class CardScannerService {
  /// Analyse une image (octets JPEG/PNG) et tente d'identifier la carte.
  Future<ScanResult?> recognize(Uint8List imageBytes);
}

/// Implémentation **stub** : ne fait aucune vraie inférence, renvoie un
/// résultat factice après un court délai. Permet de développer et tester
/// l'UI du scanner dès maintenant.
class StubCardScannerService implements CardScannerService {
  const StubCardScannerService();

  @override
  Future<ScanResult?> recognize(Uint8List imageBytes) async {
    // Simule le temps d'inférence du modèle.
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    // TODO(scanner): brancher le vrai pipeline (prétraitement → modèle →
    // matching dans le référentiel de cartes).
    return const ScanResult(
      cardId: 'swsh4-25',
      confidence: 0.0,
      matchedName: 'Reconnaissance non implémentée',
    );
  }
}
