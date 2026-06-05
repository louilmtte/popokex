import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/card_variant.dart';
import '../../domain/entities/pokemon_card.dart';
import '../../domain/usecases/get_card_detail.dart';
import 'card_providers.dart';

/// État immuable de l'écran de détail : la carte chargée + la variante
/// actuellement sélectionnée par l'utilisateur.
class CardDetailState extends Equatable {
  const CardDetailState({
    required this.card,
    required this.selectedVariant,
  });

  final PokemonCard card;
  final CardVariantType selectedVariant;

  /// Variante effectivement sélectionnée (objet complet, prix inclus).
  CardVariant get currentVariant => card.variants.firstWhere(
        (v) => v.type == selectedVariant,
        orElse: () => card.defaultVariant,
      );

  CardDetailState copyWith({CardVariantType? selectedVariant}) {
    return CardDetailState(
      card: card,
      selectedVariant: selectedVariant ?? this.selectedVariant,
    );
  }

  @override
  List<Object?> get props => [card, selectedVariant];
}

/// Notifier asynchrone, paramétré par l'identifiant de la carte (`.family`).
///
/// - `build` charge la carte via le use case et initialise l'état.
/// - `selectVariant` met à jour la variante sans recharger le réseau.
class CardDetailNotifier
    extends FamilyAsyncNotifier<CardDetailState, String> {
  @override
  Future<CardDetailState> build(String cardId) async {
    final GetCardDetail getCardDetail = ref.watch(getCardDetailProvider);
    final result = await getCardDetail(CardIdParams(cardId));

    return result.fold(
      // On relance l'échec : Riverpod le capture en AsyncError, géré par l'UI.
      (failure) => throw Exception(failure.message),
      (card) => CardDetailState(
        card: card,
        selectedVariant: card.defaultVariant.type,
      ),
    );
  }

  /// Change la variante affichée (Normal/Reverse/Holo...).
  void selectVariant(CardVariantType type) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData(current.copyWith(selectedVariant: type));
  }
}

/// Provider exposé à l'UI : `ref.watch(cardDetailProvider(cardId))`.
final cardDetailProvider = AsyncNotifierProvider.family<CardDetailNotifier,
    CardDetailState, String>(CardDetailNotifier.new);
