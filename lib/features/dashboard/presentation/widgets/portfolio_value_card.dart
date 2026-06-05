import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glow_card.dart';
import '../../domain/entities/dashboard_summary.dart';

/// Carte vedette : valeur financière totale de la collection + tendances
/// 24 h / 7 j. Élément le plus « premium » du dashboard (lueur violette).
class PortfolioValueCard extends StatelessWidget {
  const PortfolioValueCard({super.key, required this.portfolio});

  final PortfolioValue portfolio;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

    return GlowCard(
      glowColor: AppColors.accent,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Valeur de la collection',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.account_balance_wallet_rounded,
                    color: AppColors.accent, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            currency.format(portfolio.totalValue),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _TrendChip(label: '24h', change: portfolio.change24h),
              const SizedBox(width: 10),
              _TrendChip(label: '7j', change: portfolio.change7d),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendChip extends StatelessWidget {
  const _TrendChip({required this.label, required this.change});

  final String label;
  final double change;

  @override
  Widget build(BuildContext context) {
    final isUp = change >= 0;
    final color = isUp ? AppColors.success : AppColors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUp ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            color: color,
            size: 16,
          ),
          const SizedBox(width: 5),
          Text(
            '${isUp ? '+' : ''}${change.toStringAsFixed(1)}% · $label',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
