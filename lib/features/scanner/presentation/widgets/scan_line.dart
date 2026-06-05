import 'package:flutter/material.dart';

import 'scan_frame_overlay.dart';

/// Effet de « scan laser » : une ligne lumineuse qui balaie verticalement la
/// fenêtre de visée, en boucle. Confinée au [Rect] de la fenêtre pour rester
/// alignée avec l'overlay.
class ScanLine extends StatefulWidget {
  const ScanLine({super.key, required this.color});

  final Color color;

  @override
  State<ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<ScanLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final window = ScanFrameOverlay.windowRect(size);

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final dy = window.top + window.height * _controller.value;
            return Stack(
              children: [
                Positioned(
                  left: window.left,
                  top: dy,
                  width: window.width,
                  child: _LaserBar(color: widget.color),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _LaserBar extends StatelessWidget {
  const _LaserBar({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.0),
            color,
            color.withValues(alpha: 0.0),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.6),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}
