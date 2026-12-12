import 'package:flutter/material.dart';

/// Hanna Software Series — Cloth ka HD logo (app icon jaisa, series ka andaaz): gehra emerald background,
/// patli gold ring, gold "H" ke do sutoon, beech mein kapre ka than (lipta hua roll + latakta kapra, gold buti).
/// Asal design: app_icon/hanna_cloth_icon.svg (512 x 512) — yahan usi naap se CustomPaint.
class HannaClothLogo extends StatelessWidget {
  const HannaClothLogo({super.key, this.size = 64, this.glow = false});

  final double size;

  /// Gold chamak (hero / license / about par).
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: [
          if (glow) BoxShadow(color: const Color(0xFFE3B861).withValues(alpha: 0.35), blurRadius: size * 0.4),
          BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: size * 0.12, offset: Offset(0, size * 0.04)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: CustomPaint(size: Size.square(size), painter: const _LogoPainter()),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  static const _emerald = Color(0xFF17694B);

  Paint _vgrad(Rect r, List<Color> colors, [List<double>? stops]) => Paint()
    ..isAntiAlias = true
    ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors, stops: stops)
        .createShader(r);

  void _shadowPath(Canvas canvas, Path p) {
    canvas.drawPath(
      p.shift(const Offset(0, 5)),
      Paint()
        ..isAntiAlias = true
        ..color = Colors.black.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 512, size.height / 512);
    const full = Rect.fromLTWH(0, 0, 512, 512);

    // Background: emerald radial (Hanna series: har app ka apna rang)
    canvas.drawRect(
      full,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.24),
          radius: 0.75,
          colors: [Color(0xFF1C7A57), Color(0xFF0D4532), Color(0xFF041D15)],
          stops: [0, 0.6, 1],
        ).createShader(full),
    );

    // Patli gold ring
    canvas.drawCircle(
      const Offset(256, 256),
      222,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBE7A6), Color(0xFFE1B45A), Color(0xFFB98632), Color(0xFFF3D58C)],
          stops: [0, 0.45, 0.75, 1],
        ).createShader(const Rect.fromLTWH(34, 34, 444, 444)),
    );

    // Gold "H" sutoon
    final left = Path()
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(136, 124, 60, 264), const Radius.circular(30)));
    final right = Path()
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(316, 124, 60, 264), const Radius.circular(30)));
    const goldV = [Color(0xFFFCEBB3), Color(0xFFDDAE52), Color(0xFFA9772A)];
    _shadowPath(canvas, left);
    _shadowPath(canvas, right);
    canvas.drawPath(left, _vgrad(left.getBounds(), goldV, const [0, 0.5, 1]));
    canvas.drawPath(right, _vgrad(right.getBounds(), goldV, const [0, 0.5, 1]));

    // Beech mein than: latakta kapra (cream) + upar lipta roll
    final drape = clothDrapePath();
    final roll = clothRollPath();
    _shadowPath(canvas, drape);
    _shadowPath(canvas, roll);
    canvas.drawPath(drape, _vgrad(drape.getBounds(), const [Color(0xFFFFFBF2), Color(0xFFEADCC4)]));
    canvas.drawPath(roll, _vgrad(roll.getBounds(), const [Color(0xFFF4E7CF), Color(0xFFD8C19C)]));

    // Roll ki lipti tehein (patli lakeerein)
    final fold = Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFFB99A6A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    for (final x in const [232.0, 256.0, 280.0]) {
      canvas.drawLine(Offset(x, 222), Offset(x, 248), fold);
    }

    // Kapre par emerald buti (nuqte) — print / kadhai ka andaaz
    final dot = Paint()
      ..isAntiAlias = true
      ..color = _emerald;
    for (final o in const [
      Offset(232, 266), Offset(256, 266), Offset(280, 266),
      Offset(244, 282), Offset(268, 282),
    ]) {
      canvas.drawCircle(o, 3.4, dot);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) => false;
}

/// Lipta hua roll (512 x 512 icon ke naap mein).
Path clothRollPath() => Path()
  ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(206, 218, 104, 34), const Radius.circular(17)));

/// Roll se latakta kapra, neeche lehardar kinara (512 x 512 icon ke naap mein).
Path clothDrapePath() => Path()
  ..moveTo(214, 236)
  ..lineTo(298, 236)
  ..lineTo(298, 292)
  ..quadraticBezierTo(291, 302, 284, 294)
  ..quadraticBezierTo(277, 304, 270, 296)
  ..quadraticBezierTo(263, 306, 256, 298)
  ..quadraticBezierTo(249, 306, 242, 296)
  ..quadraticBezierTo(235, 304, 228, 294)
  ..quadraticBezierTo(221, 302, 214, 292)
  ..close();

/// Chhota ek-rang than (cards, watermark).
class ClothMark extends StatelessWidget {
  const ClothMark({super.key, this.size = 24, this.color = const Color(0xFF17694B)});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size * 0.86), painter: _ClothMarkPainter(color));
}

class _ClothMarkPainter extends CustomPainter {
  const _ClothMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Nishaan ka dabba: x 206..310, y 218..306 (104 x 88).
    final k = size.width / 104;
    canvas.save();
    canvas.translate(0, (size.height - 88 * k) / 2);
    canvas.scale(k);
    canvas.translate(-206, -218);
    final paint = Paint()
      ..isAntiAlias = true
      ..color = color;
    canvas.drawPath(clothRollPath(), paint);
    // Kapra roll se zara neeche se, taake ek-rang mein bhi roll alag dikhe.
    canvas.save();
    canvas.clipRect(const Rect.fromLTRB(200, 256, 320, 320));
    canvas.drawPath(clothDrapePath(), paint);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ClothMarkPainter old) => old.color != color;
}
