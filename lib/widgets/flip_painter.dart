import 'dart:math';
import 'package:flutter/material.dart';

const Color _ink = Color(0xFF424242);

// 4つに わけた えんの なかに や じるしが ある かたち。tokens = [うえ, みぎ, した, ひだり]
// token: むき(u d l r) + ぬり(f=くろ, o=しろ)
class ArrowCircle extends StatelessWidget {
  final List<String> tokens;
  final double size;
  const ArrowCircle({super.key, required this.tokens, this.size = 130});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _ArrowCirclePainter(tokens));
}

class _ArrowCirclePainter extends CustomPainter {
  final List<String> tokens;
  _ArrowCirclePainter(this.tokens);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 2;
    canvas.drawCircle(c, r, Paint()..color = Colors.white);
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(c, r, line);
    final d = r / sqrt2;
    canvas.drawLine(c + Offset(-d, -d), c + Offset(d, d), line);
    canvas.drawLine(c + Offset(d, -d), c + Offset(-d, d), line);
    final centers = [Offset(0, -0.52 * r), Offset(0.52 * r, 0), Offset(0, 0.52 * r), Offset(-0.52 * r, 0)];
    for (var i = 0; i < 4 && i < tokens.length; i++) {
      _arrow(canvas, c + centers[i], r * 0.62, tokens[i]);
    }
  }

  void _arrow(Canvas canvas, Offset at, double len, String t) {
    final ang = t[0] == 'r' ? 0.0 : (t[0] == 'd' ? pi / 2 : (t[0] == 'l' ? pi : -pi / 2));
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(ang);
    final path = Path()
      ..moveTo(-0.5 * len, -0.13 * len)
      ..lineTo(0.05 * len, -0.13 * len)
      ..lineTo(0.05 * len, -0.32 * len)
      ..lineTo(0.5 * len, 0)
      ..lineTo(0.05 * len, 0.32 * len)
      ..lineTo(0.05 * len, 0.13 * len)
      ..lineTo(-0.5 * len, 0.13 * len)
      ..close();
    final filled = t[1] == 'f';
    canvas.drawPath(path, Paint()..color = filled ? _ink : Colors.white);
    canvas.drawPath(
        path,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArrowCirclePainter old) => old.tokens.join() != tokens.join();
}

// 2x2 の タイル。tokens = [ひだりうえ, みぎうえ, ひだりした, みぎした]
// token: c=○  d=◇  tl=◀  tr=▶  tu=▲  td=▼
class TileGrid extends StatelessWidget {
  final List<String> tokens;
  final double size;
  const TileGrid({super.key, required this.tokens, this.size = 110});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _TilePainter(tokens));
}

class _TilePainter extends CustomPainter {
  final List<String> tokens;
  _TilePainter(this.tokens);

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    canvas.drawRect(Offset.zero & size, line);
    canvas.drawLine(Offset(size.width / 2, 0), Offset(size.width / 2, size.height), line);
    canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), line);
    final cs = size.width / 2;
    for (var i = 0; i < 4 && i < tokens.length; i++) {
      final cx = (i % 2) * cs + cs / 2;
      final cy = (i ~/ 2) * cs + cs / 2;
      _symbol(canvas, Offset(cx, cy), cs, tokens[i], line);
    }
  }

  void _symbol(Canvas canvas, Offset at, double cs, String t, Paint line) {
    final k = cs * 0.28;
    if (t == 'c') {
      canvas.drawCircle(at, k, line);
    } else if (t == 'd') {
      final p = Path()
        ..moveTo(at.dx, at.dy - k * 1.2)
        ..lineTo(at.dx + k * 1.2, at.dy)
        ..lineTo(at.dx, at.dy + k * 1.2)
        ..lineTo(at.dx - k * 1.2, at.dy)
        ..close();
      canvas.drawPath(p, line);
    } else {
      final ang = t == 'tr' ? 0.0 : (t == 'td' ? pi / 2 : (t == 'tl' ? pi : -pi / 2));
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(ang);
      final p = Path()
        ..moveTo(k * 1.0, 0)
        ..lineTo(-k * 0.9, -k * 1.0)
        ..lineTo(-k * 0.9, k * 1.0)
        ..close();
      canvas.drawPath(p, Paint()..color = _ink);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _TilePainter old) => old.tokens.join() != tokens.join();
}

// てんせんの しかく (ころがした あとの ばしょ)
class DashedSquare extends StatelessWidget {
  final double size;
  const DashedSquare({super.key, required this.size});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _DashedPainter());
}

class _DashedPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = _ink
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    void dash(Offset a, Offset b) {
      final len = (b - a).distance;
      final dir = (b - a) / len;
      var d = 0.0;
      while (d < len) {
        canvas.drawLine(a + dir * d, a + dir * min(d + 5, len), p);
        d += 9;
      }
    }

    dash(Offset(0, 0), Offset(size.width, 0));
    dash(Offset(size.width, 0), Offset(size.width, size.height));
    dash(Offset(0, 0), Offset(0, size.height));
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
