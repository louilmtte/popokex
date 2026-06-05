import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/pokemon_card.dart';
import '../../domain/entities/price_point.dart';
import '../../domain/repositories/card_repository.dart';
import '../datasources/card_local_datasource.dart';
import '../datasources/card_remote_datasource.dart';

/// Implémentation du [CardRepository].
///
/// Stratégie « cache-then-network » : on tente d'abord le cache local pour un
/// affichage instantané, puis on rafraîchit depuis le réseau. Les exceptions
/// techniques sont converties en [Failure] métier.
class CardRepositoryImpl implements CardRepository {
  const CardRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final CardRemoteDataSource remote;
  final CardLocalDataSource local;

  @override
  Future<Either<Failure, PokemonCard>> getCardDetail(String cardId) async {
    try {
      final fresh = await remote.fetchCard(cardId);
      // Mise en cache asynchrone (best-effort, n'interrompt pas le flux).
      unawaited(local.cacheCard(fresh));
      return Right(fresh);
    } on ServerException catch (e) {
      // Repli sur le cache si le réseau échoue.
      final cached = await local.getCachedCard(cardId);
      if (cached != null) return Right(cached);
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      final cached = await local.getCachedCard(cardId);
      if (cached != null) return Right(cached);
      return Left(NetworkFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<PricePoint>>> getPriceHistory(
    String cardId, {
    int rangeInDays = 90,
  }) async {
    try {
      final history = await remote.fetchPriceHistory(
        cardId,
        rangeInDays: rangeInDays,
      );
      return Right(history);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
