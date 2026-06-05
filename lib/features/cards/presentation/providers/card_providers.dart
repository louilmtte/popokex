import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/card_local_datasource.dart';
import '../../data/datasources/card_remote_datasource.dart';
import '../../data/repositories/card_repository_impl.dart';
import '../../domain/repositories/card_repository.dart';
import '../../domain/usecases/get_card_detail.dart';
import '../../domain/usecases/get_price_history.dart';

/// --------------------------------------------------------------------------
/// Injection de dépendances de la feature `cards`, câblée avec Riverpod.
///
/// Chaque couche est exposée derrière un provider, ce qui rend le graphe
/// entièrement testable : on peut surcharger n'importe quel maillon (ex:
/// brancher la vraie API) via `ProviderScope(overrides: [...])`.
/// --------------------------------------------------------------------------

/// Source distante. On démarre sur le mock pour une UI fonctionnelle sans
/// backend ; remplacer par `CardRemoteDataSourceImpl(ref.watch(dioProvider))`
/// une fois l'API branchée.
final cardRemoteDataSourceProvider = Provider<CardRemoteDataSource>(
  (ref) => const MockCardRemoteDataSource(),
);

/// Cache local (en mémoire pour l'instant, Isar ensuite).
final cardLocalDataSourceProvider = Provider<CardLocalDataSource>(
  (ref) => InMemoryCardLocalDataSource(),
);

/// Repository concret assemblant les deux sources.
final cardRepositoryProvider = Provider<CardRepository>(
  (ref) => CardRepositoryImpl(
    remote: ref.watch(cardRemoteDataSourceProvider),
    local: ref.watch(cardLocalDataSourceProvider),
  ),
);

/// Use cases.
final getCardDetailProvider = Provider<GetCardDetail>(
  (ref) => GetCardDetail(ref.watch(cardRepositoryProvider)),
);

final getPriceHistoryProvider = Provider<GetPriceHistory>(
  (ref) => GetPriceHistory(ref.watch(cardRepositoryProvider)),
);
