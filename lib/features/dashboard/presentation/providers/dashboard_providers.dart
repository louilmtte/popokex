import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/pokemon_type_colors.dart';
import '../../../cards/domain/entities/card_condition.dart';
import '../../../cards/domain/entities/pokemon_card.dart' show CardRarity;
import '../../../collection/domain/entities/collection_card.dart';
import '../../../collection/domain/entities/grading.dart';
import '../../domain/entities/dashboard_summary.dart';

/// Fournit le résumé du dashboard.
///
/// Aujourd'hui alimenté par des données mockées réalistes (UI pleinement
/// fonctionnelle sans backend). À terme : agréger la collection Isar + les
/// prix de marché via un use case `GetDashboardSummary`.
final dashboardSummaryProvider = FutureProvider<DashboardSummary>((ref) async {
  await Future<void>.delayed(const Duration(milliseconds: 500));
  return _mockSummary();
});

DashboardSummary _mockSummary() {
  final recent = <CollectionCard>[
    _card(
      id: 'c1',
      cardId: 'sv4-245',
      name: 'Charizard ex',
      expansion: 'Faille Paradoxe',
      rarity: CardRarity.secretRare,
      type: PokemonType.fire,
      img: 'https://images.pokemontcg.io/sv4/245_hires.png',
      qty: 1,
      market: 189.90,
      purchase: 150,
      holo: true,
      grading: const Grading(company: GradingCompany.psa, grade: 10),
    ),
    _card(
      id: 'c2',
      cardId: 'swsh4-25',
      name: 'Pikachu',
      expansion: 'Voltage Éclatant',
      rarity: CardRarity.rareHolo,
      type: PokemonType.lightning,
      img: 'https://images.pokemontcg.io/swsh4/25_hires.png',
      qty: 3,
      market: 12.90,
      reverse: true,
    ),
    _card(
      id: 'c3',
      cardId: 'sv3-205',
      name: 'Mewtwo ex',
      expansion: '151',
      rarity: CardRarity.ultraRare,
      type: PokemonType.psychic,
      img: 'https://images.pokemontcg.io/sv3pt5/150_hires.png',
      qty: 2,
      market: 34.50,
    ),
    _card(
      id: 'c4',
      cardId: 'base1-4',
      name: 'Dracaufeu',
      expansion: 'Set de Base',
      rarity: CardRarity.rareHolo,
      type: PokemonType.fire,
      img: 'https://images.pokemontcg.io/base1/4_hires.png',
      qty: 1,
      market: 420.00,
      purchase: 300,
      firstEd: true,
    ),
  ];

  final masterpieces = [...recent]
    ..sort((a, b) => b.marketPrice.compareTo(a.marketPrice));

  return DashboardSummary(
    userName: 'Dresseur_Devyn',
    avatarUrl: 'https://i.pravatar.cc/150?img=12',
    portfolio: const PortfolioValue(
      totalValue: 1842.37,
      change24h: 2.4,
      change7d: -1.1,
    ),
    globalCompletion: 0.68,
    uniqueCards: 1247,
    totalCards: 2310,
    recentExtensions: const [
      ExtensionProgress(
        setId: 'sv5',
        setName: 'Forces Temporelles',
        owned: 142,
        total: 218,
        logoUrl: '',
      ),
      ExtensionProgress(
        setId: 'sv4',
        setName: 'Faille Paradoxe',
        owned: 89,
        total: 266,
        logoUrl: '',
      ),
      ExtensionProgress(
        setId: 'sv3',
        setName: 'Flammes Obsidiennes',
        owned: 197,
        total: 230,
        logoUrl: '',
      ),
    ],
    recentlyAdded: recent,
    topMasterpieces: masterpieces.take(5).toList(),
  );
}

/// Fabrique compacte d'une [CollectionCard] mockée.
CollectionCard _card({
  required String id,
  required String cardId,
  required String name,
  required String expansion,
  required CardRarity rarity,
  required PokemonType type,
  required String img,
  required int qty,
  required double market,
  double? purchase,
  bool reverse = false,
  bool holo = false,
  bool firstEd = false,
  Grading grading = Grading.raw,
}) {
  return CollectionCard(
    id: id,
    cardId: cardId,
    name: name,
    expansion: expansion,
    number: '',
    rarity: rarity,
    type: type,
    imageUrl: img,
    quantity: qty,
    condition: CardCondition.nearMint,
    marketPrice: market,
    purchasePrice: purchase,
    isReverse: reverse,
    isHolo: holo,
    isFirstEdition: firstEd,
    grading: grading,
  );
}
