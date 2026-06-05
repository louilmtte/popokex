import 'package:flutter/material.dart';

/// Overlay de cadrage du scanner : assombrit toute la surface SAUF une fenêtre
/// rectangulaire centrale (ratio carte ~ 1:1.4) aux coins arrondis, puis
/// dessine des équerres lumineuses à chaque coin.
///
/// Dessiné au [CustomPainter] pour combiner le masque (clip evenOdd) et les
/// équerres en un seul passage de rendu performant.
class ScanFrameOverlay extends StatelessWidget {
  const ScanFrameOverlay({
    super.key,
    required this.cornerColor,
    this.windowWidthFactor = 0.78,
    this.aspectRatio = 1 / 1.4,
  });

  /// Couleur des équerres lumineuses.
  final Color cornerColor;

  /// Largeur de la fenêtre relative à la largeur de l'écran.
  final double windowWidthFactor;

  /// Ratio largeur/hauteur de la fenêtre.
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _FramePainter(
          cornerColor: cornerColor,
          windowWidthFactor: windowWidthFactor,
          aspectRatio: aspectRatio,
        ),
      ),
    );
  }

  /// Calcule le [Rect] de la fenêtre de visée pour une taille d'écran donnée
  /// (réutilisé par la ligne de scan pour s'aligner parfaitement).
  static Rect windowRect(
    Size size, {
    double widthFactor = 0.78,
    double aspectRatio = 1 / 1.4,
  }) {
    final w = size.width * widthFactor;
    final h = w / aspectRatio;
    final left = (size.width - w) / 2;
    final top = (size.height - h) / 2;
    return Rect.fromLTWH(left, top, w, h);
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter({
    required this.cornerColor,
    required this.windowWidthFactor,
    required this.aspectRatio,
  });

  final Color cornerColor;
  final double windowWidthFactor;
  final double aspectRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final window = ScanFrameOverlay.windowRect(
      size,
      widthFactor: windowWidthFactor,
      aspectRatio: aspectRatio,
    );
    const radius = Radius.circular(22);
    final rrect = RRect.fromRectAndRadius(window, radius);

    // 1) Masque sombre avec découpe (evenOdd).
    final scrim = Path()
      ..addRect(Offset.zero & size)
      ..addRRect(rrect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(scrim, Paint()..color = Colors.black.withValues(alpha: 0.6));

    // 2) Liseré fin autour de la fenêtre.
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = cornerColor.withValues(alpha: 0.35),
    );

    // 3) Équerres lumineuses (avec lueur via maskFilter).
    const len = 30.0;
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = cornerColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // Équerres alignées sur les coins (en tenant compte de l'arrondi).
    _bracket(canvas, glow, window.topLeft + const Offset(8, 22), len,
        right: true, down: true);
    _bracket(canvas, glow, window.topRight + const Offset(-8, 22), len,
        right: false, down: true);
    _bracket(canvas, glow, window.bottomLeft + const Offset(8, -22), len,
        right: true, down: false);
    _bracket(canvas, glow, window.bottomRight + const Offset(-8, -22), len,
        right: false, down: false);
  }

  /// Dessine une équerre en « L » à partir d'un sommet.
  void _bracket(
    Canvas canvas,
    Paint paint,
    Offset origin,
    double len, {
    required bool right,
    required bool down,
  }) {
    final dx = right ? len : -len;
    final dy = down ? len : -len;
    canvas
      ..drawLine(origin, origin + Offset(dx, 0), paint)
      ..drawLine(origin, origin + Offset(0, dy), paint);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.cornerColor != cornerColor ||
      old.windowWidthFactor != windowWidthFactor ||
      old.aspectRatio != aspectRatio;
}
