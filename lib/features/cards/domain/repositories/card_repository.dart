import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/pokemon_card.dart';
import '../entities/price_point.dart';

/// Contrat de la couche données vu par le domaine.
///
/// La présentation et les use cases ne dépendent que de cette abstraction :
/// l'implémentation concrète (API + cache Isar) est injectée via Riverpod.
abstract interface class CardRepository {
  /// Récupère le détail complet d'une carte par son identifiant.
  Future<Either<Failure, PokemonCard>> getCardDetail(String cardId);

  /// Récupère l'historique de prix d'une carte (optionnellement filtré sur
  /// une fenêtre temporelle en jours).
  Future<Either<Failure, List<PricePoint>>> getPriceHistory(
    String cardId, {
    int rangeInDays = 90,
  });
}
