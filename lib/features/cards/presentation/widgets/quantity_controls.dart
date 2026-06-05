import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Contrôle d'ajout rapide à la collection : boutons « − [quantité] + ».
///
/// Conçu pour l'« ajout en 1 clic » : appui sur + incrémente immédiatement,
/// l'état remonte au provider de collection via les callbacks.
class QuantityControls extends StatelessWidget {
  const QuantityControls({
    super.key,
    required this.quantity,
    required this.accent,
    required this.onIncrement,
    required this.onDecrement,
  });

  final int quantity;
  final Color accent;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final owned = quantity > 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: owned ? accent : AppColors.surfaceOverlay,
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _RoundButton(
            icon: Icons.remove_rounded,
            // Désactivé visuellement quand rien à retirer.
            color: owned ? AppColors.textPrimary : AppColors.textTertiary,
            onTap: owned ? onDecrement : null,
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: child,
            ),
            child: Container(
              key: ValueKey<int>(quantity),
              constraints: const BoxConstraints(minWidth: 44),
              alignment: Alignment.center,
              child: Text(
                '$quantity',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: owned ? accent : AppColors.textSecondary,
                ),
              ),
            ),
          ),
          _RoundButton(
            icon: Icons.add_rounded,
            color: Colors.white,
            background: accent,
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.color,
    this.background,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color? background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background ?? Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 22, color: color),
        ),
      ),
    );
  }
}
