import '../../../cards/domain/entities/card_condition.dart';
import '../../../cards/domain/entities/pokemon_card.dart' show CardRarity;
import '../../../../core/theme/pokemon_type_colors.dart';
import '../../domain/entities/collection_card.dart';
import '../../domain/entities/grading.dart';

/// DTO de [CollectionCard] : (dé)sérialisation JSON et préparation à la
/// persistance Isar.
///
/// Pour Isar : annoter cette classe avec `@collection` et un `Id` auto, puis
/// lancer `build_runner`. Les enums sont stockés par leur `name` (stable).
class CollectionCardModel extends CollectionCard {
  CollectionCardModel({
    required super.id,
    required super.cardId,
    required super.name,
    required super.expansion,
    required super.number,
    required super.rarity,
    required super.type,
    required super.imageUrl,
    required super.quantity,
    required super.condition,
    required super.marketPrice,
    super.isReverse,
    super.isHolo,
    super.isFirstEdition,
    super.grading,
    super.purchasePrice,
    super.tradeStatus,
    super.isWishlist,
    super.addedAt,
  });

  factory CollectionCardModel.fromJson(Map<String, dynamic> json) {
    return CollectionCardModel(
      id: json['id'] as String,
      cardId: json['cardId'] as String,
      name: json['name'] as String,
      expansion: json['expansion'] as String? ?? '',
      number: json['number'] as String? ?? '',
      rarity: _rarityFrom(json['rarity'] as String?),
      type: PokemonType.fromApi(json['type'] as String?),
      imageUrl: json['imageUrl'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 1,
      condition: _conditionFrom(json['condition'] as String?),
      marketPrice: (json['marketPrice'] as num?)?.toDouble() ?? 0,
      isReverse: json['isReverse'] as bool? ?? false,
      isHolo: json['isHolo'] as bool? ?? false,
      isFirstEdition: json['isFirstEdition'] as bool? ?? false,
      grading: Grading(
        company: GradingCompany.fromName(json['gradingCompany'] as String?),
        grade: (json['gradingNote'] as num?)?.toDouble() ?? 0,
        certNumber: json['certNumber'] as String?,
      ),
      purchasePrice: (json['purchasePrice'] as num?)?.toDouble(),
      tradeStatus: _tradeFrom(json['tradeStatus'] as String?),
      isWishlist: json['isWishlist'] as bool? ?? false,
      addedAt: json['addedAt'] != null
          ? DateTime.parse(json['addedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'cardId': cardId,
        'name': name,
        'expansion': expansion,
        'number': number,
        'rarity': rarity.name,
        'type': type.name,
        'imageUrl': imageUrl,
        'quantity': quantity,
        'condition': condition.name,
        'marketPrice': marketPrice,
        'isReverse': isReverse,
        'isHolo': isHolo,
        'isFirstEdition': isFirstEdition,
        'gradingCompany': grading.company.name,
        'gradingNote': grading.grade,
        'certNumber': grading.certNumber,
        'purchasePrice': purchasePrice,
        'tradeStatus': tradeStatus.name,
        'isWishlist': isWishlist,
        'addedAt': addedAt.toIso8601String(),
      };

  /// Ligne CSV pour l'export (colonnes alignées avec [csvHeader]).
  List<String> toCsvRow() => [
        cardId,
        name,
        expansion,
        number,
        rarity.name,
        '$quantity',
        condition.shortLabel,
        isReverse ? 'oui' : 'non',
        isHolo ? 'oui' : 'non',
        grading.company.label,
        isGraded ? '${grading.grade}' : '',
        grading.certNumber ?? '',
        purchasePrice?.toStringAsFixed(2) ?? '',
        marketPrice.toStringAsFixed(2),
        totalValue.toStringAsFixed(2),
        tradeStatus.name,
      ];

  /// En-tête CSV correspondant à [toCsvRow].
  static const List<String> csvHeader = [
    'cardId',
    'name',
    'expansion',
    'number',
    'rarity',
    'quantity',
    'condition',
    'reverse',
    'holo',
    'gradingCompany',
    'gradingNote',
    'certNumber',
    'purchasePrice',
    'marketPrice',
    'totalValue',
    'tradeStatus',
  ];

  static CardRarity _rarityFrom(String? raw) => CardRarity.values.firstWhere(
        (r) => r.name == raw,
        orElse: () => CardRarity.common,
      );

  static CardCondition _conditionFrom(String? raw) =>
      CardCondition.values.firstWhere(
        (c) => c.name == raw,
        orElse: () => CardCondition.nearMint,
      );

  static TradeStatus _tradeFrom(String? raw) => TradeStatus.values.firstWhere(
        (t) => t.name == raw,
        orElse: () => TradeStatus.none,
      );
}
