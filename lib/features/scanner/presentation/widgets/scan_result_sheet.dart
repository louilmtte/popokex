import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/pokemon_type_colors.dart';
import '../../../../core/widgets/card_thumbnail.dart';
import '../../../cards/domain/entities/card_condition.dart';
import '../../../collection/domain/entities/collection_card.dart';
import '../providers/scanner_notifier.dart';

/// Feuille contextuelle de **validation immédiate** d'une carte scannée.
///
/// Glisse depuis le bas sans quitter la caméra : visuel + infos + ajustement
/// en 1 clic (quantité, état, Reverse/Holo), puis « Ajouter & continuer »
/// pour enchaîner les scans.
class ScanResultSheet extends ConsumerWidget {
  const ScanResultSheet({super.key, required this.draft});

  final CollectionCard draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(scannerProvider.notifier);
    // On observe le brouillon vivant : les +/- et toggles se reflètent ici.
    final draft = ref.watch(scannerProvider).draft ?? this.draft;
    final accent = PokemonTypeColors.of(draft.type);

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        20 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Poignée.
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardThumbnail(
                imageUrl: draft.imageUrl,
                width: 92,
                height: 128,
                heroTag: 'scan-${draft.cardId}',
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_rounded,
                            color: AppColors.success, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'Carte reconnue',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      draft.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${draft.expansion} · ${draft.number}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${draft.marketPrice.toStringAsFixed(2)} €',
                      style: TextStyle(
                        color: accent,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // --- Quantité ---
          _Label('Quantité'),
          const SizedBox(height: 8),
          _QuantityStepper(
            quantity: draft.quantity,
            accent: accent,
            onChanged: (q) {
              HapticFeedback.selectionClick();
              notifier.setQuantity(q);
            },
          ),
          const SizedBox(height: 18),

          // --- Variantes ---
          _Label('Variante'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: [
              _Toggle(
                label: 'Reverse',
                selected: draft.isReverse,
                accent: accent,
                onTap: notifier.toggleReverse,
              ),
              _Toggle(
                label: 'Holo',
                selected: draft.isHolo,
                accent: accent,
                onTap: notifier.toggleHolo,
              ),
            ],
          ),
          const SizedBox(height: 18),

          // --- État ---
          _Label('État'),
          const SizedBox(height: 8),
          _ConditionSelector(
            selected: draft.condition,
            accent: accent,
            onSelected: notifier.setCondition,
          ),
          const SizedBox(height: 24),

          // --- Actions ---
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: AppColors.surfaceOverlay),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    notifier.dismiss();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Ignorer',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    notifier.confirmAndContinue();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Ajouter & continuer'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      );
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    required this.accent,
    required this.onChanged,
  });

  final int quantity;
  final Color accent;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StepButton(
          icon: Icons.remove_rounded,
          onTap: quantity > 1 ? () => onChanged(quantity - 1) : null,
        ),
        Container(
          width: 56,
          alignment: Alignment.center,
          child: Text(
            '$quantity',
            style: TextStyle(
              color: accent,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          background: accent,
          onTap: () => onChanged(quantity + 1),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, this.background, this.onTap});

  final IconData icon;
  final Color? background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background ?? AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(
            icon,
            color: onTap == null ? AppColors.textTertiary : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.18)
              : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : AppColors.surfaceOverlay,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? accent : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ConditionSelector extends StatelessWidget {
  const _ConditionSelector({
    required this.selected,
    required this.accent,
    required this.onSelected,
  });

  final CardCondition selected;
  final Color accent;
  final ValueChanged<CardCondition> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: CardCondition.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final c = CardCondition.values[i];
          final isSel = c == selected;
          return GestureDetector(
            onTap: () => onSelected(c),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isSel
                    ? accent.withValues(alpha: 0.18)
                    : AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSel ? accent : AppColors.surfaceOverlay,
                ),
              ),
              child: Text(
                c.label,
                style: TextStyle(
                  color: isSel ? accent : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
