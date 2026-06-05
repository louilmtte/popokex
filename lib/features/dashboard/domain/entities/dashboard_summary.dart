import 'package:equatable/equatable.dart';

import '../../../collection/domain/entities/collection_card.dart';

/// Valeur financière du portefeuille avec sa tendance.
class PortfolioValue extends Equatable {
  const PortfolioValue({
    required this.totalValue,
    required this.change24h,
    required this.change7d,
  });

  /// Valeur totale estimée de la collection (€).
  final double totalValue;

  /// Variation en pourcentage sur 24 h.
  final double change24h;

  /// Variation en pourcentage sur 7 jours.
  final double change7d;

  bool get isUp24h => change24h >= 0;

  @override
  List<Object?> get props => [totalValue, change24h, change7d];
}

/// Progression d'une extension (carte de progression sur le dashboard).
class ExtensionProgress extends Equatable {
  const ExtensionProgress({
    required this.setId,
    required this.setName,
    required this.owned,
    required this.total,
    required this.logoUrl,
  });

  final String setId;
  final String setName;
  final int owned;
  final int total;
  final String logoUrl;

  double get progress => total == 0 ? 0 : owned / total;

  @override
  List<Object?> get props => [setId, owned, total];
}

/// Agrégat complet alimentant la page d'accueil.
class DashboardSummary extends Equatable {
  const DashboardSummary({
    required this.userName,
    required this.avatarUrl,
    required this.portfolio,
    required this.globalCompletion,
    required this.uniqueCards,
    required this.totalCards,
    required this.recentExtensions,
    required this.recentlyAdded,
    required this.topMasterpieces,
  });

  final String userName;
  final String avatarUrl;
  final PortfolioValue portfolio;

  /// Complétion globale (0.0 → 1.0).
  final double globalCompletion;
  final int uniqueCards;
  final int totalCards;

  /// Les 3 dernières extensions à suivre.
  final List<ExtensionProgress> recentExtensions;

  /// Dernières cartes ajoutées (carrousel).
  final List<CollectionCard> recentlyAdded;

  /// Top 5 des cartes les plus précieuses (vitrine).
  final List<CollectionCard> topMasterpieces;

  @override
  List<Object?> get props => [
        userName,
        portfolio,
        globalCompletion,
        recentExtensions,
        recentlyAdded,
        topMasterpieces,
      ];
}
