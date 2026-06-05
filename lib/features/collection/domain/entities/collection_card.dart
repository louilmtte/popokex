import 'package:equatable/equatable.dart';

import '../../../cards/domain/entities/card_condition.dart';
import '../../../cards/domain/entities/pokemon_card.dart' show CardRarity;
import '../../../../core/theme/pokemon_type_colors.dart';
import 'grading.dart';

/// Statut de mise en vente / échange d'une carte (utile pour le module
/// « Doubles & Ventes »).
enum TradeStatus {
  none,
  forSale,
  forTrade;

  String get label => switch (this) {
        TradeStatus.none => '—',
        TradeStatus.forSale => 'À vendre',
        TradeStatus.forTrade => 'À échanger',
      };
}

/// Entité **centrale de la collection** : une carte possédée par
/// l'utilisateur, avec l'intégralité de ses attributs métier.
///
/// Immuable et indépendante de toute techno. C'est le modèle « enrichi »
/// demandé : il couvre identité, état, variantes, certification, prix d'achat
/// et valeur de marché, ainsi que les statuts vente/wishlist.
class CollectionCard extends Equatable {
  CollectionCard({
    required this.id,
    required this.cardId,
    required this.name,
    required this.expansion,
    required this.number,
    required this.rarity,
    required this.type,
    required this.imageUrl,
    required this.quantity,
    required this.condition,
    required this.marketPrice,
    this.isReverse = false,
    this.isHolo = false,
    this.isFirstEdition = false,
    this.grading = Grading.raw,
    this.purchasePrice,
    this.tradeStatus = TradeStatus.none,
    this.isWishlist = false,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? _epoch;

  static final DateTime _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  // --- Identité ------------------------------------------------------------
  /// Identifiant unique de la ligne de collection (≠ identifiant catalogue).
  final String id;

  /// Référence vers la carte du catalogue (ex: `swsh4-25`).
  final String cardId;
  final String name;
  final String expansion;
  final String number;
  final CardRarity rarity;
  final PokemonType type;
  final String imageUrl;

  // --- Possession & état ---------------------------------------------------
  final int quantity;
  final CardCondition condition;
  final bool isReverse;
  final bool isHolo;
  final bool isFirstEdition;

  // --- Certification -------------------------------------------------------
  final Grading grading;

  // --- Finance -------------------------------------------------------------
  /// Prix d'achat unitaire payé par l'utilisateur (optionnel).
  final double? purchasePrice;

  /// Valeur de marché unitaire estimée.
  final double marketPrice;

  // --- Statuts -------------------------------------------------------------
  final TradeStatus tradeStatus;
  final bool isWishlist;
  final DateTime addedAt;

  // --- Valeurs calculées ---------------------------------------------------
  bool get isGraded => grading.isGraded;

  /// Valeur de marché totale de la ligne (quantité × prix).
  double get totalValue => marketPrice * quantity;

  /// Plus-value latente unitaire (null si prix d'achat inconnu).
  double? get unitProfit =>
      purchasePrice == null ? null : marketPrice - purchasePrice!;

  /// Est-ce un double (quantité > 1) ?
  bool get isDuplicate => quantity > 1;

  /// Nombre d'exemplaires en surplus (au-delà du premier).
  int get duplicateCount => quantity > 1 ? quantity - 1 : 0;

  /// Libellé compact des variantes (ex: « Reverse · Holo · PSA 10 »).
  String get variantLabel {
    final parts = <String>[
      if (isFirstEdition) '1ère Éd.',
      if (isReverse) 'Reverse',
      if (isHolo) 'Holo',
      if (isGraded) grading.label,
    ];
    return parts.isEmpty ? 'Normal' : parts.join(' · ');
  }

  CollectionCard copyWith({
    int? quantity,
    CardCondition? condition,
    bool? isReverse,
    bool? isHolo,
    bool? isFirstEdition,
    Grading? grading,
    double? purchasePrice,
    double? marketPrice,
    TradeStatus? tradeStatus,
    bool? isWishlist,
  }) {
    return CollectionCard(
      id: id,
      cardId: cardId,
      name: name,
      expansion: expansion,
      number: number,
      rarity: rarity,
      type: type,
      imageUrl: imageUrl,
      quantity: quantity ?? this.quantity,
      condition: condition ?? this.condition,
      marketPrice: marketPrice ?? this.marketPrice,
      isReverse: isReverse ?? this.isReverse,
      isHolo: isHolo ?? this.isHolo,
      isFirstEdition: isFirstEdition ?? this.isFirstEdition,
      grading: grading ?? this.grading,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      tradeStatus: tradeStatus ?? this.tradeStatus,
      isWishlist: isWishlist ?? this.isWishlist,
      addedAt: addedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        cardId,
        quantity,
        condition,
        isReverse,
        isHolo,
        isFirstEdition,
        grading,
        purchasePrice,
        marketPrice,
        tradeStatus,
        isWishlist,
      ];
}
