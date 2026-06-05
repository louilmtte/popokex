import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/pokemon_type_colors.dart';
import '../../../../core/widgets/card_thumbnail.dart';
import '../../../collection/domain/entities/collection_card.dart';

/// Carrousel horizontal des dernières cartes ajoutées à la collection.
///
/// Utilise une `ListView` horizontale paresseuse (`builder`) pour ne
/// construire que les éléments visibles → défilement fluide.
class RecentActivityCarousel extends StatelessWidget {
  const RecentActivityCarousel({
    super.key,
    required this.cards,
    this.onTap,
  });

  final List<CollectionCard> cards;
  final ValueChanged<CollectionCard>? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        clipBehavior: Clip.none,
        itemCount: cards.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final card = cards[index];
          return _RecentTile(
            card: card,
            onTap: onTap == null ? null : () => onTap!(card),
          );
        },
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const _RecentTile({required this.card, this.onTap});

  final CollectionCard card;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = PokemonTypeColors.of(card.type);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 124,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CardThumbnail(
                  imageUrl: card.imageUrl,
                  width: 124,
                  height: 150,
                  heroTag: 'recent-${card.id}',
                ),
                if (card.quantity > 1)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: _QtyBadge(quantity: card.quantity, color: accent),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              card.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${card.marketPrice.toStringAsFixed(2)} €',
              style: TextStyle(color: accent, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyBadge extends StatelessWidget {
  const _QtyBadge({required this.quantity, required this.color});
  final int quantity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '×$quantity',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
