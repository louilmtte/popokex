import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/card_variant.dart';

/// Sélecteur segmenté des variantes disponibles d'une carte (Normal / Reverse
/// / Holo...). Seules les variantes `available` sont proposées.
class VariantSelector extends StatelessWidget {
  const VariantSelector({
    super.key,
    required this.variants,
    required this.selected,
    required this.accent,
    required this.onSelected,
  });

  final List<CardVariant> variants;
  final CardVariantType selected;
  final Color accent;
  final ValueChanged<CardVariantType> onSelected;

  @override
  Widget build(BuildContext context) {
    final available = variants.where((v) => v.available).toList();

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final variant in available)
          _VariantChip(
            variant: variant,
            isSelected: variant.type == selected,
            accent: accent,
            onTap: () => onSelected(variant.type),
          ),
      ],
    );
  }
}

class _VariantChip extends StatelessWidget {
  const _VariantChip({
    required this.variant,
    required this.isSelected,
    required this.accent,
    required this.onTap,
  });

  final CardVariant variant;
  final bool isSelected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: isSelected
            ? accent.withValues(alpha: 0.18)
            : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? accent : AppColors.surfaceOverlay,
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  variant.type.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isSelected ? accent : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${variant.marketPrice.toStringAsFixed(2)} €',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
