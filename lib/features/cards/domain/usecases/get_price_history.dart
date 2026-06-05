import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/price_point.dart';
import '../repositories/card_repository.dart';

/// Cas d'usage : obtenir l'historique de prix d'une carte sur une fenêtre.
class GetPriceHistory implements UseCase<List<PricePoint>, PriceHistoryParams> {
  const GetPriceHistory(this._repository);

  final CardRepository _repository;

  @override
  Future<Either<Failure, List<PricePoint>>> call(PriceHistoryParams params) {
    return _repository.getPriceHistory(
      params.cardId,
      rangeInDays: params.rangeInDays,
    );
  }
}

class PriceHistoryParams {
  const PriceHistoryParams({
    required this.cardId,
    this.rangeInDays = 90,
  });

  final String cardId;
  final int rangeInDays;
}
