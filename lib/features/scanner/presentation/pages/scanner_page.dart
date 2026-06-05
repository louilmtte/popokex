import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/scanner_notifier.dart';
import '../widgets/scan_frame_overlay.dart';
import '../widgets/scan_line.dart';
import '../widgets/scan_result_sheet.dart';

/// Écran du **scanner intelligent**.
///
/// Empilement (de bas en haut) :
///  1. Aperçu caméra (placeholder ici — brancher `CameraPreview`).
///  2. Shimmer plein écran pendant l'inférence.
///  3. Overlay de cadrage (masque + équerres lumineuses).
///  4. Ligne de scan laser animée.
///  5. Contrôles (retour, torche, déclencheur).
///
/// La reconnaissance ouvre une bottom sheet de validation sans quitter la
/// caméra → scan « à la chaîne ».
class ScannerPage extends ConsumerStatefulWidget {
  const ScannerPage({super.key});

  @override
  ConsumerState<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends ConsumerState<ScannerPage> {
  bool _sheetOpen = false;

  @override
  Widget build(BuildContext context) {
    const accent = AppColors.accentSecondary;

    // Ouvre la bottom sheet dès qu'une carte est reconnue.
    ref.listen<ScanState>(scannerProvider, (prev, next) {
      if (next.phase == ScanPhase.recognized &&
          next.draft != null &&
          !_sheetOpen) {
        _presentSheet();
      }
    });

    final state = ref.watch(scannerProvider);
    final isRecognizing = state.phase == ScanPhase.recognizing;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1) Aperçu caméra (placeholder).
          const _CameraPlaceholder(),

          // 2) Shimmer pendant l'analyse.
          if (isRecognizing)
            Shimmer.fromColors(
              baseColor: Colors.white.withValues(alpha: 0.04),
              highlightColor: accent.withValues(alpha: 0.18),
              child: Container(color: Colors.white.withValues(alpha: 0.05)),
            ),

          // 3) Overlay de cadrage.
          const ScanFrameOverlay(cornerColor: accent),

          // 4) Ligne de scan laser.
          const ScanLine(color: accent),

          // 5) Contrôles.
          SafeArea(
            child: Column(
              children: [
                _TopBar(
                  torchOn: state.torchOn,
                  onBack: () => Navigator.of(context).maybePop(),
                  onTorch: () {
                    HapticFeedback.selectionClick();
                    ref.read(scannerProvider.notifier).toggleTorch();
                  },
                ),
                const Spacer(),
                _Hint(isRecognizing: isRecognizing),
                const SizedBox(height: 20),
                _ShutterButton(
                  busy: isRecognizing,
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    ref.read(scannerProvider.notifier).recognize();
                  },
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _presentSheet() async {
    _sheetOpen = true;
    HapticFeedback.heavyImpact();
    final draft = ref.read(scannerProvider).draft;
    if (draft == null) {
      _sheetOpen = false;
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (_) => ScanResultSheet(draft: draft),
    );

    _sheetOpen = false;
    // Si l'utilisateur a fermé sans valider, on réarme le scan.
    if (ref.read(scannerProvider).phase == ScanPhase.recognized) {
      ref.read(scannerProvider.notifier).dismiss();
    }
  }
}

/// Placeholder de l'aperçu caméra (dégradé sombre + icône).
///
/// TODO(camera): remplacer par `CameraPreview(controller)` (package `camera`).
class _CameraPlaceholder extends StatelessWidget {
  const _CameraPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: 1.1,
          colors: [Color(0xFF1A1F2B), Colors.black],
        ),
      ),
      child: Center(
        child: Icon(Icons.photo_camera_outlined,
            size: 64, color: Colors.white12),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.torchOn,
    required this.onBack,
    required this.onTorch,
  });

  final bool torchOn;
  final VoidCallback onBack;
  final VoidCallback onTorch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _CircleButton(icon: Icons.close_rounded, onTap: onBack),
          const Text(
            'Scanner une carte',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          _CircleButton(
            icon: torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            highlighted: torchOn,
            onTap: onTorch,
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted
          ? AppColors.accentSecondary
          : Colors.white.withValues(alpha: 0.12),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(
            icon,
            color: highlighted ? Colors.black : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.isRecognizing});
  final bool isRecognizing;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: Text(
        isRecognizing ? 'Analyse en cours…' : 'Aligne la carte dans le cadre',
        key: ValueKey<bool>(isRecognizing),
        style: const TextStyle(color: Colors.white70, fontSize: 14),
      ),
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: busy ? null : onTap,
      child: Container(
        width: 74,
        height: 74,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentSecondary.withValues(alpha: 0.5),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: busy
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: CircularProgressIndicator(
                    color: AppColors.accentSecondary,
                    strokeWidth: 3,
                  ),
                )
              : Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
