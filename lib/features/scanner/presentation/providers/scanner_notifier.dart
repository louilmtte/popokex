import 'dart:async';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/pokemon_type_colors.dart';
import '../../../cards/domain/entities/card_condition.dart';
import '../../../cards/domain/entities/pokemon_card.dart' show CardRarity;
import '../../../collection/domain/entities/collection_card.dart';
import '../../data/datasources/card_scanner_service.dart';

/// Phases du cycle de scan.
enum ScanPhase {
  /// En attente, caméra active, recherche d'une carte dans le cadre.
  searching,

  /// Carte détectée, inférence en cours (shimmer + laser).
  recognizing,

  /// Carte reconnue : la bottom sheet de validation peut s'ouvrir.
  recognized,
}

/// État de l'écran de scan.
class ScanState extends Equatable {
  const ScanState({
    this.phase = ScanPhase.searching,
    this.torchOn = false,
    this.draft,
    this.confidence = 0,
  });

  final ScanPhase phase;
  final bool torchOn;

  /// Brouillon éditable de la carte reconnue (quantité, état, variantes...).
  final CollectionCard? draft;
  final double confidence;

  ScanState copyWith({
    ScanPhase? phase,
    bool? torchOn,
    CollectionCard? draft,
    double? confidence,
    bool clearDraft = false,
  }) {
    return ScanState(
      phase: phase ?? this.phase,
      torchOn: torchOn ?? this.torchOn,
      draft: clearDraft ? null : (draft ?? this.draft),
      confidence: confidence ?? this.confidence,
    );
  }

  @override
  List<Object?> get props => [phase, torchOn, draft, confidence];
}

/// Service de reconnaissance injecté (stub pour l'instant).
final cardScannerServiceProvider = Provider<CardScannerService>(
  (ref) => const StubCardScannerService(),
);

/// Pilote le cycle de scan : détection → reconnaissance → validation.
class ScannerNotifier extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanState();

  /// Bascule la torche (flash).
  void toggleTorch() => state = state.copyWith(torchOn: !state.torchOn);

  /// Déclenche une reconnaissance sur la frame courante.
  ///
  /// En production, [frameBytes] proviendrait du flux caméra. Ici on accepte
  /// un paramètre optionnel pour rester testable et démontrable sans caméra.
  Future<void> recognize([Uint8List? frameBytes]) async {
    if (state.phase == ScanPhase.recognizing) return;
    state = state.copyWith(phase: ScanPhase.recognizing);

    final service = ref.read(cardScannerServiceProvider);
    await service.recognize(frameBytes ?? Uint8List(0));

    // Le stub ne reconnaît rien : on simule une reconnaissance plausible pour
    // démontrer le flux de validation à la chaîne.
    state = state.copyWith(
      phase: ScanPhase.recognized,
      confidence: 0.97,
      draft: _mockRecognizedDraft(),
    );
  }

  // --- Édition du brouillon (depuis la bottom sheet) -----------------------
  void setQuantity(int quantity) {
    final d = state.draft;
    if (d == null) return;
    state = state.copyWith(draft: d.copyWith(quantity: quantity.clamp(1, 999)));
  }

  void setCondition(CardCondition condition) {
    final d = state.draft;
    if (d == null) return;
    state = state.copyWith(draft: d.copyWith(condition: condition));
  }

  void toggleReverse() {
    final d = state.draft;
    if (d == null) return;
    state = state.copyWith(draft: d.copyWith(isReverse: !d.isReverse));
  }

  void toggleHolo() {
    final d = state.draft;
    if (d == null) return;
    state = state.copyWith(draft: d.copyWith(isHolo: !d.isHolo));
  }

  /// Valide l'ajout puis réarme immédiatement le scan (scan « à la chaîne »).
  void confirmAndContinue() {
    // TODO(persistence): persister `state.draft` dans la collection (Isar).
    state = const ScanState(phase: ScanPhase.searching);
  }

  /// Annule la reconnaissance et réarme le scan.
  void dismiss() => state = state.copyWith(
        phase: ScanPhase.searching,
        clearDraft: true,
      );

  CollectionCard _mockRecognizedDraft() {
    return CollectionCard(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      cardId: 'swsh4-25',
      name: 'Pikachu',
      expansion: 'Voltage Éclatant',
      number: '25/185',
      rarity: CardRarity.rareHolo,
      type: PokemonType.lightning,
      imageUrl: 'https://images.pokemontcg.io/swsh4/25_hires.png',
      quantity: 1,
      condition: CardCondition.nearMint,
      marketPrice: 12.90,
    );
  }
}

final scannerProvider =
    NotifierProvider<ScannerNotifier, ScanState>(ScannerNotifier.new);
