import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/card_thumbnail.dart';
import '../../../cards/presentation/pages/card_detail_page.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';

/// Page **Recherche / Catalogue** : barre de recherche prédictive, accès aux
/// filtres avancés (bottom sheet) et grille de résultats.
///
/// La logique de recherche/filtrage réelle se branchera sur un provider
/// `searchQueryProvider` + use case ; ici on affiche un catalogue mocké.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(dashboardSummaryProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Expanded(child: _SearchField(
                      controller: _controller,
                      onChanged: (v) => setState(() => _query = v),
                    )),
                    const SizedBox(width: 12),
                    _FilterButton(onTap: _openFilters),
                  ],
                ),
              ),
              Expanded(
                child: summary.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (data) {
                    final all = [
                      ...data.recentlyAdded,
                      ...data.topMasterpieces,
                    ];
                    final results = _query.isEmpty
                        ? all
                        : all
                            .where((c) => c.name
                                .toLowerCase()
                                .contains(_query.toLowerCase()))
                            .toList();

                    if (results.isEmpty) {
                      return const _EmptyResults();
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: results.length,
                      itemBuilder: (context, i) {
                        final card = results[i];
                        return GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  CardDetailPage(cardId: card.cardId),
                            ),
                          ),
                          child: CardThumbnail(imageUrl: card.imageUrl),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Ouvre la bottom sheet des filtres avancés (stub structurel).
  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _FiltersSheet(),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: 'Nom, numéro, artiste, capacité…',
        hintStyle: const TextStyle(color: AppColors.textTertiary),
        prefixIcon: const Icon(Icons.search_rounded,
            color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.all(14),
          child: Icon(Icons.tune_rounded, color: Colors.white),
        ),
      ),
    );
  }
}

class _FiltersSheet extends StatelessWidget {
  const _FiltersSheet();

  @override
  Widget build(BuildContext context) {
    const groups = {
      'Rareté': ['Commune', 'Rare', 'Ultra Rare', 'Secrète', 'Full Art'],
      'Type': ['Feu', 'Eau', 'Plante', 'Psy', 'Combat'],
      'Type de carte': ['Pokémon', 'Dresseur', 'Énergie'],
      'Possession': ['Possédée', 'Manquante', 'En double', 'Wishlist'],
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.surfaceOverlay,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Filtres avancés',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          for (final entry in groups.entries) ...[
            Text(
              entry.key,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in entry.value)
                  Chip(
                    label: Text(v),
                    backgroundColor: AppColors.surfaceElevated,
                    labelStyle: const TextStyle(color: AppColors.textPrimary),
                    side: const BorderSide(color: AppColors.surfaceOverlay),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Appliquer les filtres'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded,
              size: 48, color: AppColors.textTertiary),
          SizedBox(height: 12),
          Text('Aucune carte trouvée',
              style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
