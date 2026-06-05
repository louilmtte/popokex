import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';

/// Écran du scanner de cartes (interface préparée).
///
/// L'aperçu caméra et le pipeline de reconnaissance (via
/// `CardScannerService`) seront branchés ultérieurement. Pour l'instant on
/// présente le cadre de visée et l'état « bientôt disponible ».
class ScannerPage extends ConsumerWidget {
  const ScannerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Scanner une carte')),
      body: Stack(
        alignment: Alignment.center,
        children: [
          // TODO(scanner): remplacer par le `CameraPreview`.
          const ColoredBox(color: Colors.black),
          // Cadre de visée.
          Container(
            width: 280,
            height: 392, // ratio carte ~ 1:1.4
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.accentSecondary, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const Positioned(
            bottom: 60,
            child: Text(
              'Aligne la carte dans le cadre',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
