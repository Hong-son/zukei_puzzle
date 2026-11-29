import 'dart:math';
import 'package:flutter/material.dart';

const Color _ink = Color(0xFF424242);

// ---- ピース (ますを ならべた かたち) ----
class CellsFigure extends StatelessWidget {
  final List<List<int>> cells; // [[x,y],...]
  final double cell;
  const CellsFigure({super.key, required this.cells, this.cell = 22});

  @override
  Widget build(BuildContext context) {
    final w = cells.map((e) => e[0]).reduce(max) + 1;
    final h = cells.map((e) => e[1]).reduce(max) + 1;
    return CustomPaint(size: Size(w * cell + 4, h * cell + 4), painter: _CellsPainter(cells, cell));
  }
}

class _CellsPainter extends CustomPainter {
  final List<List<int>> cells;
  final double cell;
  _CellsPainter(this.cells, this.cell);

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = const Color(0xFFE3E3E3);
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final c in cells) {
      final r = Rect.fromLTWH(2 + c[0] * cell, 2 + c[1] * cell, cell, cell);
      canvas.drawRect(r, fill);
      canvas.drawRect(r, line);
    }
  }

  @override
  bool shouldRepaint(covariant _CellsPainter old) => old.cells.toString() != cells.toString() || old.cell != cell;
}

// 4×4 の ましかく (なかに 4つ ならべた れい)
class GridSquare extends StatelessWidget {
  final int n;
  final double cell;
  const GridSquare({super.key, this.n = 4, this.cell = 18});

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: Size(n * cell + 4, n * cell + 4),
      painter: _CellsPainter([for (var y = 0; y < n; y++) for (var x = 0; x < n; x++) [x, y]], cell));
}

// ---- たげんけい (しかく・さんかく…) ----
class PolyFigure extends StatelessWidget {
  final List<List<double>> points;
  final double size;
  const PolyFigure({super.key, required this.points, this.size = 90});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _PolyPainter(points));
}

class _PolyPainter extends CustomPainter {
  final List<List<double>> pts;
  _PolyPainter(this.pts);

  @override
  void paint(Canvas canvas, Size size) {
    final minX = pts.map((e) => e[0]).reduce(min), maxX = pts.map((e) => e[0]).reduce(max);
    final minY = pts.map((e) => e[1]).reduce(min), maxY = pts.map((e) => e[1]).reduce(max);
    final sc = min((size.width - 8) / (maxX - minX), (size.height - 8) / (maxY - minY));
    final ox = (size.width - (maxX - minX) * sc) / 2, oy = (size.height - (maxY - minY) * sc) / 2;
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final p = Offset(ox + (pts[i][0] - minX) * sc, oy + (pts[i][1] - minY) * sc);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
        path,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _PolyPainter old) => old.pts.toString() != pts.toString();
}

// ---- おりがみ: ながほうけい → てんせんで おる → おった かたち ----
// step 0: かみ / 1: てんせん(おりめ) と やじるし / 2: おった かたち
class FoldDiagram extends StatelessWidget {
  final int step;
  final double h;
  const FoldDiagram({super.key, required this.step, this.h = 110});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(h * 1.0, h * 1.15), painter: _FoldDiagramPainter(step));
}

class _FoldDiagramPainter extends CustomPainter {
  final int step;
  _FoldDiagramPainter(this.step);

  @override
  void paint(Canvas canvas, Size size) {
    // かみ: よこ 1 × たて 2
    final u = size.height / 2.5;
    final ox = size.width * 0.12, oy = size.height * 0.2;
    Offset p(double x, double y) => Offset(ox + x * u, oy + y * u);
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round;
    final white = Paint()..color = Colors.white;
    final tl = const Offset(0, 0), tr = const Offset(1, 0), bl = const Offset(0, 2), br = const Offset(1, 2);
    if (step == 0 || step == 1) {
      final r = Rect.fromPoints(p(0, 0), p(1, 2));
      canvas.drawRect(r, white);
      canvas.drawRect(r, line);
    }
    if (step == 1) {
      // てんせん: みぎうえの かどから ひだりしたの かどへ
      final a = p(tr.dx, tr.dy), b = p(bl.dx, bl.dy);
      final d = (b - a) / (b - a).distance;
      final s = a - d * 0.45 * u, e = b + d * 0.45 * u;
      final len = (e - s).distance;
      var t = 0.0;
      final dash = Paint()
        ..color = _ink
        ..strokeWidth = 1.5;
      while (t < len) {
        canvas.drawLine(s + d * t, s + d * min(t + 5, len), dash);
        t += 9;
      }
      // おる むきの やじるし
      final c = p(0.5, 1.0);
      final arc = Path()..moveTo(c.dx - 0.22 * u, c.dy - 0.05 * u)..quadraticBezierTo(c.dx, c.dy - 0.35 * u, c.dx + 0.22 * u, c.dy + 0.12 * u);
      canvas.drawPath(arc, line);
      canvas.drawLine(c + Offset(0.22 * u, 0.12 * u), c + Offset(0.08 * u, 0.1 * u), line);
      canvas.drawLine(c + Offset(0.22 * u, 0.12 * u), c + Offset(0.21 * u, -0.02 * u), line);
    }
    if (step == 2) {
      // ひだりうえの さんかく (tl, tr, bl) を てんせんで うらがえす
      final ax = tr, bx = bl; // てんせんの りょうはし
      Offset reflect(Offset q) {
        final d = (bx - ax) / (bx - ax).distance;
        final v = q - ax;
        final proj = d * (v.dx * d.dx + v.dy * d.dy);
        return ax + proj * 2 - v;
      }

      final tl2 = reflect(tl);
      final rest = Path()..moveTo(p(tr.dx, tr.dy).dx, p(tr.dx, tr.dy).dy)..lineTo(p(bl.dx, bl.dy).dx, p(bl.dx, bl.dy).dy)..lineTo(p(br.dx, br.dy).dx, p(br.dx, br.dy).dy)..close();
      final flap = Path()..moveTo(p(tr.dx, tr.dy).dx, p(tr.dx, tr.dy).dy)..lineTo(p(bl.dx, bl.dy).dx, p(bl.dx, bl.dy).dy)..lineTo(p(tl2.dx, tl2.dy).dx, p(tl2.dx, tl2.dy).dy)..close();
      canvas.drawPath(rest, white);
      canvas.drawPath(rest, line);
      canvas.drawPath(flap, white);
      canvas.drawPath(flap, line);
    }
  }

  @override
  bool shouldRepaint(covariant _FoldDiagramPainter old) => old.step != step;
}

// ---- つみ木 (ななめうえから みた ず) ----
class CubeFigure extends StatelessWidget {
  final List<List<int>> cells; // [[x,y,z],...]  x=みぎ y=おく z=うえ
  final double unit;
  const CubeFigure({super.key, required this.cells, this.unit = 26});

  static const double _dx = 0.5, _dy = -0.4;

  static Offset _proj(double x, double y, double z) => Offset(x + y * _dx, -z + y * _dy);

  @override
  Widget build(BuildContext context) {
    var minX = 1e9, maxX = -1e9, minY = 1e9, maxY = -1e9;
    for (final c in cells) {
      for (final dx in const [0, 1]) {
        for (final dy in const [0, 1]) {
          for (final dz in const [0, 1]) {
            final p = _proj((c[0] + dx).toDouble(), (c[1] + dy).toDouble(), (c[2] + dz).toDouble());
            minX = min(minX, p.dx);
            maxX = max(maxX, p.dx);
            minY = min(minY, p.dy);
            maxY = max(maxY, p.dy);
          }
        }
      }
    }
    final w = (maxX - minX) * unit + 8, h = (maxY - minY) * unit + 8;
    return CustomPaint(size: Size(w, h), painter: _CubePainter(cells, unit, Offset(minX, minY)));
  }
}

class _CubePainter extends CustomPainter {
  final List<List<int>> cells;
  final double unit;
  final Offset origin;
  _CubePainter(this.cells, this.unit, this.origin);

  Offset _p(double x, double y, double z) {
    final q = CubeFigure._proj(x, y, z);
    return Offset(4 + (q.dx - origin.dx) * unit, 4 + (q.dy - origin.dy) * unit);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final order = [...cells]..sort((a, b) => (a[0] - a[1] + a[2]).compareTo(b[0] - b[1] + b[2]));
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;
    void face(List<Offset> pts, Color fill) {
      final path = Path()..moveTo(pts[0].dx, pts[0].dy);
      for (final q in pts.skip(1)) {
        path.lineTo(q.dx, q.dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(path, line);
    }

    for (final c in order) {
      final x = c[0].toDouble(), y = c[1].toDouble(), z = c[2].toDouble();
      face([_p(x, y, z), _p(x + 1, y, z), _p(x + 1, y, z + 1), _p(x, y, z + 1)], const Color(0xFFF7F7F7)); // まえ
      face([_p(x, y, z + 1), _p(x + 1, y, z + 1), _p(x + 1, y + 1, z + 1), _p(x, y + 1, z + 1)], Colors.white); // うえ
      face([_p(x + 1, y, z), _p(x + 1, y + 1, z), _p(x + 1, y + 1, z + 1), _p(x + 1, y, z + 1)], const Color(0xFFEAEAEA)); // みぎ
    }
  }

  @override
  bool shouldRepaint(covariant _CubePainter old) => old.cells.toString() != cells.toString() || old.unit != unit;
}

// ---- すうじの ます ----
class NumberGrid extends StatelessWidget {
  final List<List<int>> grid;
  final double cell;
  final Set<int> shaded; // r*cols+c
  final Set<int> slashed; // x を かく ます (れい)
  const NumberGrid({super.key, required this.grid, this.cell = 40, this.shaded = const {}, this.slashed = const {}});

  @override
  Widget build(BuildContext context) {
    final cols = grid[0].length;
    return Container(
      decoration: BoxDecoration(border: Border.all(color: Colors.black87, width: 2), color: Colors.white),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var r = 0; r < grid.length; r++)
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (var c = 0; c < cols; c++)
              Container(
                width: cell,
                height: cell,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: shaded.contains(r * cols + c) ? const Color(0xFFD7D7D7) : Colors.white,
                  border: Border.all(color: Colors.black54, width: 1),
                ),
                child: Stack(alignment: Alignment.center, children: [
                  if (slashed.contains(r * cols + c))
                    Positioned.fill(child: CustomPaint(painter: _SlashPainter())),
                  Text('${grid[r][c]}',
                      style: TextStyle(fontSize: cell * 0.48, fontWeight: FontWeight.w500, color: Colors.black87)),
                ]),
              ),
          ]),
      ]),
    );
  }
}

class _SlashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(Offset(0, size.height), Offset(size.width, 0),
      Paint()
        ..color = Colors.black87
        ..strokeWidth = 1.5);

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
