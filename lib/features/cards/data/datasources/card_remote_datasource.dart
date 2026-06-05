import 'dart:async';

import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/theme/pokemon_type_colors.dart';
import '../../domain/entities/card_variant.dart';
import '../../domain/entities/pokemon_card.dart';
import '../models/pokemon_card_model.dart';
import '../models/price_point_model.dart';

/// Source de données distante : interroge l'API de cartes / de prix.
abstract interface class CardRemoteDataSource {
  Future<PokemonCardModel> fetchCard(String cardId);
  Future<List<PricePointModel>> fetchPriceHistory(
    String cardId, {
    int rangeInDays = 90,
  });
}

/// Implémentation réelle basée sur Dio.
///
/// NOTE: les endpoints sont des placeholders. Le scanner et les connecteurs
/// Cardmarket/PriceCharting viendront se brancher ici. En attendant, on
/// délègue à une implémentation mockée (voir [MockCardRemoteDataSource]) afin
/// que l'écran de détail soit pleinement fonctionnel sans backend.
class CardRemoteDataSourceImpl implements CardRemoteDataSource {
  const CardRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PokemonCardModel> fetchCard(String cardId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('cards/$cardId');
      final data = response.data?['data'] as Map<String, dynamic>?;
      if (data == null) throw const ServerException('Réponse vide');
      return PokemonCardModel.fromJson(data);
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Erreur réseau');
    }
  }

  @override
  Future<List<PricePointModel>> fetchPriceHistory(
    String cardId, {
    int rangeInDays = 90,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'cards/$cardId/prices',
        queryParameters: {'range': rangeInDays},
      );
      final list = response.data?['data'] as List<dynamic>? ?? const [];
      return list
          .map((e) => PricePointModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(e.message ?? 'Erreur réseau');
    }
  }
}

/// Implémentation mockée — fournit des données réalistes en local pour faire
/// tourner l'UI sans dépendre d'un backend. À retirer une fois l'API branchée.
class MockCardRemoteDataSource implements CardRemoteDataSource {
  const MockCardRemoteDataSource();

  @override
  Future<PokemonCardModel> fetchCard(String cardId) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return PokemonCardModel(
      id: cardId,
      name: 'Pikachu',
      number: '25/185',
      setId: 'swsh4',
      setName: 'Épée et Bouclier — Voltage Éclatant',
      rarity: CardRarity.rareHolo,
      type: PokemonType.lightning,
      imageUrl: 'https://images.pokemontcg.io/swsh4/25.png',
      largeImageUrl: 'https://images.pokemontcg.io/swsh4/25_hires.png',
      artist: 'Mitsuhiro Arita',
      variants: const [
        CardVariant(type: CardVariantType.normal, marketPrice: 4.50),
        CardVariant(type: CardVariantType.reverseHolo, marketPrice: 7.20),
        CardVariant(type: CardVariantType.holo, marketPrice: 12.90),
      ],
      priceHistory: _mockHistory(),
    );
  }

  @override
  Future<List<PricePointModel>> fetchPriceHistory(
    String cardId, {
    int rangeInDays = 90,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _mockHistory();
  }

  /// Génère une courbe de prix réaliste sur 90 jours (tendance + bruit).
  static List<PricePointModel> _mockHistory() {
    final now = DateTime.now();
    const base = 4.5;
    return List.generate(90, (i) {
      final day = now.subtract(Duration(days: 89 - i));
      final trend = base + (i * 0.04);
      final wave = 0.6 * (i % 7) / 7;
      return PricePointModel(date: day, value: trend + wave);
    });
  }
}
