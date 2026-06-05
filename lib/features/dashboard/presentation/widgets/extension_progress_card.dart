import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/dashboard_summary.dart';
import 'circular_completion_gauge.dart';

/// Mini-carte de progression d'une extension récente (jauge circulaire + nom
/// + ratio possédées/total). Pensée pour un défilement horizontal.
class ExtensionProgressCard extends StatelessWidget {
  const ExtensionProgressCard({super.key, required this.extension});

  final ExtensionProgress extension;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceOverlay),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircularCompletionGauge(
            progress: extension.progress,
            size: 84,
            strokeWidth: 8,
            centerSubLabel: null,
          ),
          const SizedBox(height: 12),
          Text(
            extension.setName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${extension.owned} / ${extension.total}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
