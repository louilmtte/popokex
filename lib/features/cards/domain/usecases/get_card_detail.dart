import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/pokemon_card.dart';
import '../repositories/card_repository.dart';

/// Cas d'usage : obtenir le détail d'une carte.
///
/// Une seule responsabilité, testable isolément, qui délègue au repository.
class GetCardDetail implements UseCase<PokemonCard, CardIdParams> {
  const GetCardDetail(this._repository);

  final CardRepository _repository;

  @override
  Future<Either<Failure, PokemonCard>> call(CardIdParams params) {
    return _repository.getCardDetail(params.cardId);
  }
}

/// Paramètres : l'identifiant de la carte demandée.
class CardIdParams {
  const CardIdParams(this.cardId);
  final String cardId;
}
