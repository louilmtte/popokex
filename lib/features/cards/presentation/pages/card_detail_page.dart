import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/pokemon_type_colors.dart';
import '../../../collection/presentation/providers/collection_notifier.dart';
import '../../domain/entities/pokemon_card.dart';
import '../providers/card_detail_notifier.dart';
import '../widgets/card_image_hero.dart';
import '../widgets/price_history_chart.dart';
import '../widgets/quantity_controls.dart';
import '../widgets/variant_selector.dart';

/// Écran de **détail d'une carte**.
///
/// Orchestration : observe [cardDetailProvider] et gère les trois états
/// (chargement / erreur / données). Le contenu est délégué à des widgets
/// dédiés pour rester lisible et performant.
class CardDetailPage extends ConsumerWidget {
  const CardDetailPage({super.key, required this.cardId});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(cardDetailProvider(cardId));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: asyncState.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => _ErrorView(
              message: '$error',
              onRetry: () => ref.invalidate(cardDetailProvider(cardId)),
            ),
            data: (state) => _CardDetailContent(state: state),
          ),
        ),
      ),
    );
  }
}

/// Contenu principal une fois la carte chargée.
class _CardDetailContent extends ConsumerWidget {
  const _CardDetailContent({required this.state});

  final CardDetailState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = state.card;
    final accent = PokemonTypeColors.of(card.type);
    final notifier = ref.read(cardDetailProvider(card.id).notifier);

    // On observe la collection pour reconstruire à chaque mutation +/-.
    ref.watch(collectionProvider);
    final collectionNotifier = ref.read(collectionProvider.notifier);
    final quantity = collectionNotifier.quantityOf(
      card.id,
      state.selectedVariant,
    );

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: Colors.transparent,
          leading: const BackButton(),
          actions: [
            IconButton(
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: () {/* TODO: partage */},
            ),
          ],
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Image héro ---
                CardImageHero(
                  heroTag: 'card-${card.id}',
                  imageUrl: card.largeImageUrl,
                  type: card.type,
                ).animate().fadeIn(duration: 400.ms),

                const SizedBox(height: 24),

                // --- Titre + métadonnées ---
                _Header(card: card, accent: accent),

                const SizedBox(height: 28),

                _SectionTitle('Variante'),
                const SizedBox(height: 12),
                VariantSelector(
                  variants: card.variants,
                  selected: state.selectedVariant,
                  accent: accent,
                  onSelected: notifier.selectVariant,
                ),

                const SizedBox(height: 28),

                // --- Ajout rapide à la collection ---
                _SectionTitle('Ma collection'),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        quantity > 0
                            ? 'Tu possèdes $quantity exemplaire'
                                '${quantity > 1 ? 's' : ''} '
                                '(${state.selectedVariant.label})'
                            : 'Pas encore dans ta collection',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    QuantityControls(
                      quantity: quantity,
                      accent: accent,
                      onIncrement: () => collectionNotifier.increment(
                        card.id,
                        state.selectedVariant,
                      ),
                      onDecrement: () => collectionNotifier.decrement(
                        card.id,
                        state.selectedVariant,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // --- Historique de prix ---
                _SectionTitle('Cours du marché'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.surfaceOverlay),
                  ),
                  child: PriceHistoryChart(
                    history: card.priceHistory,
                    accent: accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// En-tête : nom de la carte, extension, numéro, badges rareté + type.
class _Header extends StatelessWidget {
  const _Header({required this.card, required this.accent});

  final PokemonCard card;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          card.name,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: 30,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          '${card.setName} · ${card.number}',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          children: [
            _Badge(label: card.type.label, color: accent),
            _Badge(label: card.rarity.label, color: AppColors.accentSecondary),
            if (card.artist != null)
              _Badge(
                label: '🎨 ${card.artist}',
                color: AppColors.textTertiary,
              ),
          ],
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: AppColors.danger),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}
