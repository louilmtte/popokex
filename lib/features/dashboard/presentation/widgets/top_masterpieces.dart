import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/pokemon_type_colors.dart';
import '../../../../core/widgets/card_thumbnail.dart';
import '../../../collection/domain/entities/collection_card.dart';

/// Vitrine « Top Masterpieces » : liste classée des cartes les plus
/// précieuses de la collection (effet trophée avec rang doré/argenté).
class TopMasterpieces extends StatelessWidget {
  const TopMasterpieces({
    super.key,
    required this.cards,
    this.onTap,
  });

  final List<CollectionCard> cards;
  final ValueChanged<CollectionCard>? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _MasterpieceTile(
            rank: i + 1,
            card: cards[i],
            onTap: onTap == null ? null : () => onTap!(cards[i]),
          ),
        ],
      ],
    );
  }
}

class _MasterpieceTile extends StatelessWidget {
  const _MasterpieceTile({
    required this.rank,
    required this.card,
    this.onTap,
  });

  final int rank;
  final CollectionCard card;
  final VoidCallback? onTap;

  Color get _rankColor => switch (rank) {
        1 => const Color(0xFFFFD700),
        2 => const Color(0xFFC0C0C0),
        3 => const Color(0xFFCD7F32),
        _ => AppColors.textTertiary,
      };

  @override
  Widget build(BuildContext context) {
    final accent = PokemonTypeColors.of(card.type);

    return Material(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              SizedBox(
                width: 26,
                child: Text(
                  '#$rank',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _rankColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CardThumbnail(
                imageUrl: card.imageUrl,
                width: 44,
                height: 60,
                borderRadius: 8,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      card.variantLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${card.marketPrice.toStringAsFixed(0)} €',
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
