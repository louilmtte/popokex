import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cards/domain/entities/card_condition.dart';
import '../../../cards/domain/entities/card_variant.dart';
import '../../domain/entities/collection_entry.dart';

/// Gère la collection de l'utilisateur en mémoire (et, à terme, persistée
/// dans Isar). Indexée par `CollectionEntry.key` pour des mises à jour O(1).
///
/// On utilise un [Notifier] synchrone : les mutations +/- doivent être
/// instantanées côté UI. La persistance Isar se fera en write-behind.
class CollectionNotifier extends Notifier<Map<String, CollectionEntry>> {
  @override
  Map<String, CollectionEntry> build() => {};

  /// Quantité possédée pour une carte/variante/état donné (0 si absente).
  int quantityOf(
    String cardId,
    CardVariantType variant, {
    CardCondition condition = CardCondition.nearMint,
  }) {
    final key = '$cardId|${variant.name}|${condition.name}';
    return state[key]?.quantity ?? 0;
  }

  /// Ajoute une unité (création de l'entrée si nécessaire).
  void increment(
    String cardId,
    CardVariantType variant, {
    CardCondition condition = CardCondition.nearMint,
  }) {
    final entry = CollectionEntry(
      cardId: cardId,
      variant: variant,
      condition: condition,
      quantity: 1,
    );
    final existing = state[entry.key];
    final updated = existing == null
        ? entry
        : existing.copyWith(quantity: existing.quantity + 1);
    state = {...state, entry.key: updated};
    // TODO(persistence): persister `updated` dans Isar (write-behind).
  }

  /// Retire une unité ; supprime l'entrée si elle tombe à zéro.
  void decrement(
    String cardId,
    CardVariantType variant, {
    CardCondition condition = CardCondition.nearMint,
  }) {
    final key = '$cardId|${variant.name}|${condition.name}';
    final existing = state[key];
    if (existing == null) return;

    final newQuantity = existing.quantity - 1;
    final next = {...state};
    if (newQuantity <= 0) {
      next.remove(key);
    } else {
      next[key] = existing.copyWith(quantity: newQuantity);
    }
    state = next;
  }
}

/// Provider global de la collection.
final collectionProvider =
    NotifierProvider<CollectionNotifier, Map<String, CollectionEntry>>(
  CollectionNotifier.new,
);
