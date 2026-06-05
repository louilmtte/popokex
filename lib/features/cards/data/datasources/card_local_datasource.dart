import 'dart:async';

import '../models/pokemon_card_model.dart';

/// Cache local des cartes consultées (Isar).
///
/// Permet d'afficher instantanément une carte déjà vue, hors-ligne. L'écriture
/// concrète Isar sera branchée au bootstrap ; on expose ici une implémentation
/// en mémoire pour ne pas bloquer le développement de l'UI.
abstract interface class CardLocalDataSource {
  Future<PokemonCardModel?> getCachedCard(String cardId);
  Future<void> cacheCard(PokemonCardModel card);
}

/// Implémentation en mémoire (simple `Map`).
///
/// TODO(persistence): remplacer par une implémentation Isar — ouvrir
/// l'instance dans `main()`, l'exposer via un provider et l'injecter ici.
class InMemoryCardLocalDataSource implements CardLocalDataSource {
  final Map<String, PokemonCardModel> _cache = {};

  @override
  Future<PokemonCardModel?> getCachedCard(String cardId) async =>
      _cache[cardId];

  @override
  Future<void> cacheCard(PokemonCardModel card) async {
    _cache[card.id] = card;
  }
}
