import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'parts.dart' show TextsOf;
import 'theme.dart';

/// Progress as slanted stitches.
class Weave extends StatelessWidget {
  const Weave(this.done, this.total, {super.key, this.onWall = false, this.quiet = false, this.height = 12});
  final int done, total;
  final bool onWall;

  /// The same is written next to it, so a screen reader need not say it twice.
  final bool quiet;
  final double height;
  @override
  Widget build(BuildContext context) {
    final l = context.look;
    return Semantics(
      label: quiet ? null : context.t.stepOf(done, total),
      child: CustomPaint(size: Size(double.infinity, height), painter: _WeavePainter(done, max(1, total), onWall ? l.a.on : l.a.ink, onWall ? null : l.c.line, onWall ? l.a.on : null)),
    );
  }
}

class _WeavePainter extends CustomPainter {
  _WeavePainter(this.done, this.total, this.on, this.off, this.edge);
  final int done, total;
  final Color on;
  final Color? off, edge;
  @override
  void paint(Canvas canvas, Size size) {
    const slant = 5.0;
    final gap = total > 40 ? 1.0 : 3.0, width = (size.width - slant - gap * (total - 1)) / total;
    for (var i = 0; i < total; i++) {
      final x = i * (width + gap);
      final stitch = Path()..addPolygon([Offset(x + slant, 0), Offset(x + slant + width, 0), Offset(x + width, size.height), Offset(x, size.height)], true);
      if (i < done || off != null) canvas.drawPath(stitch, Paint()..color = i < done ? on : off!);
      if (i >= done && edge != null) canvas.drawPath(stitch, Paint()..color = edge!..style = PaintingStyle.stroke);
    }
  }

  @override
  bool shouldRepaint(_WeavePainter old) => old.done != done || old.total != total || old.on != on || old.off != off;
}

/// A coiled basket seen from above. Progress fills it from the centre outwards.
/// What it means is always written next to it, so a screen reader passes it by.
class Basket extends StatelessWidget {
  const Basket(this.done, {super.key, this.size = 72});
  final double done, size;
  @override
  Widget build(BuildContext context) {
    final l = context.look;
    return ExcludeSemantics(
      child: TweenAnimationBuilder(
        tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? done : 0.0, end: done.clamp(0.0, 1.0)),
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 600),
        curve: const Cubic(.3, 0, 0, 1),
        builder: (_, value, _) => CustomPaint(size: Size.square(size), painter: _BasketPainter(value, l.a.ink, l.c.text, l.c.line)),
      ),
    );
  }
}

class _BasketPainter extends CustomPainter {
  _BasketPainter(this.done, this.star, this.dark, this.empty);
  final double done;
  final Color star, dark, empty;
  @override
  void paint(Canvas canvas, Size size) {
    const rings = 6, segments = 24;
    canvas.scale(size.width / 200);
    canvas.drawCircle(const Offset(100, 100), 8, Paint()..color = star);
    for (var r = 0; r < rings; r++) {
      final rect = Rect.fromCircle(center: const Offset(100, 100), radius: 16.5 + r * 15);
      for (var s = 0; s < segments; s++) {
        final on = r * segments + s < done * rings * segments, inStar = (s + r) % 6 < (r % 3) + 1;
        canvas.drawArc(rect, s / segments * 2 * pi - pi / 2, .92 / segments * 2 * pi, false, Paint()..color = on ? (inStar ? star : dark) : empty..style = PaintingStyle.stroke..strokeWidth = 13);
      }
    }
  }

  @override
  bool shouldRepaint(_BasketPainter old) => old.done != done || old.star != star || old.dark != dark || old.empty != empty;
}

/// The gate from the app icon.
class Gate extends StatelessWidget {
  const Gate({super.key, required this.size, required this.colour, required this.inside});
  final double size;
  final Color colour, inside;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: CustomPaint(size: Size.square(size), painter: _GatePainter(colour, inside)));
}

class _GatePainter extends CustomPainter {
  _GatePainter(this.colour, this.inside);
  final Color colour, inside;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    canvas.drawPath(Path()..addPolygon(const [Offset(8, 92), Offset(8, 34), Offset(20, 34), Offset(20, 22), Offset(32, 22), Offset(32, 34), Offset(42, 34), Offset(42, 14), Offset(58, 14), Offset(58, 34), Offset(68, 34), Offset(68, 22), Offset(80, 22), Offset(80, 34), Offset(92, 34), Offset(92, 92)], true), Paint()..color = colour);
    canvas.drawPath(Path()..moveTo(32, 92.5)..lineTo(32, 66)..arcToPoint(const Offset(68, 66), radius: const Radius.circular(18))..lineTo(68, 92.5)..close(), Paint()..color = inside);
  }

  @override
  bool shouldRepaint(_GatePainter old) => old.colour != colour || old.inside != inside;
}

/// A painted alley that leads to a gate.
class Alley extends StatelessWidget {
  const Alley({super.key});
  @override
  Widget build(BuildContext context) => const ExcludeSemantics(child: CustomPaint(painter: _AlleyPainter()));
}

class _AlleyPainter extends CustomPainter {
  const _AlleyPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 390, size.height / 350);
    void box(int colour, double l, double t, double r, double b) => canvas.drawRect(Rect.fromLTRB(l, t, r, b), Paint()..color = Color(colour));
    void arch(int colour, double l, double t, double r) => canvas.drawRRect(RRect.fromLTRBAndCorners(l, t, r, 350, topLeft: Radius.circular((r - l) / 2), topRight: Radius.circular((r - l) / 2)), Paint()..color = Color(colour));
    box(0xFFF5F2EB, 0, 0, 390, 350);
    box(0xFFB3206A, 0, 0, 96, 350);
    box(0xFFF5B21A, 96, 60, 150, 350);
    box(0xFF00776B, 294, 0, 390, 350);
    box(0xFF3F4DA8, 246, 80, 294, 350);
    box(0xFFBF431D, 150, 130, 246, 350);
    for (final x in [150.0, 218.0]) {
      box(0xFFBF431D, x, 116, x + 28, 130);
    }
    box(0xFFBF431D, 176, 108, 220, 130);
    arch(0xFF1B1A17, 172, 196, 224);
    arch(0xFF7D1249, 28, 188, 72);
    arch(0xFF00534B, 322, 166, 370);
    box(0xFFF5F2EB, 34, 90, 64, 134);
    box(0xFFF5F2EB, 330, 70, 360, 114);
    box(0xFF1B1A17, 110, 120, 134, 154);
    box(0xFF1B1A17, 258, 140, 280, 174);
  }

  @override
  bool shouldRepaint(_AlleyPainter old) => false;
}
