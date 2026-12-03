import 'dart:math';
import 'package:flutter/material.dart';
import '../models/stack_lesson.dart';
import 'dice3d_painter.dart';

// つみあげた さいころを ゆびで まわして 見る うごく ヒント。
// 「まえ・うしろ・ひだり・みぎ・うえ」の ボタンで、その むきから 見た ところへ ゆっくり うごく。
// 見えない めん (した・うしろ・ひだり) は「あわせて 7」で きまる めを だす。シールの めんは めが 見えない。
class Stack3DView extends StatefulWidget {
  final StackLesson lesson;
  final double height;
  const Stack3DView({super.key, required this.lesson, this.height = 280});

  @override
  State<Stack3DView> createState() => _Stack3DViewState();
}

class _Stack3DViewState extends State<Stack3DView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl;
  double _yaw = -0.6;
  double _pitch = 0.6;
  double _fromYaw = -0.6, _fromPitch = 0.6, _toYaw = -0.6, _toPitch = 0.6;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _ctl.addListener(() {
      final k = Curves.easeInOut.transform(_ctl.value);
      setState(() {
        _yaw = _fromYaw + (_toYaw - _fromYaw) * k;
        _pitch = _fromPitch + (_toPitch - _fromPitch) * k;
      });
    });
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _goto(double yaw, double pitch) {
    _fromYaw = _yaw;
    _fromPitch = _pitch;
    // いちばん ちかい むきへ (ぐるっと 1しゅう しない ように)
    var d = yaw - _yaw;
    while (d > pi) {
      d -= 2 * pi;
    }
    while (d < -pi) {
      d += 2 * pi;
    }
    _toYaw = _yaw + d;
    _toPitch = pitch;
    _ctl
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        height: widget.height,
        child: GestureDetector(
          onPanStart: (_) => _ctl.stop(),
          onPanUpdate: (d) => setState(() {
            _yaw += d.delta.dx * 0.012;
            _pitch = (_pitch + d.delta.dy * 0.012).clamp(-1.5, 1.5).toDouble();
          }),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              color: const Color(0xFFE8EAF6),
              child: CustomPaint(size: Size.infinite, painter: _StackPainter(widget.lesson, _yaw, _pitch)),
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Wrap(spacing: 6, runSpacing: 4, alignment: WrapAlignment.center, children: [
        _btn('まえ', 0.0, 0.12),
        _btn('みぎ', -pi / 2, 0.12),
        _btn('うしろ', pi, 0.12),
        _btn('ひだり', pi / 2, 0.12),
        _btn('うえ', 0.0, 1.45),
        _btn('ななめ', -0.6, 0.6),
      ]),
    ]);
  }

  Widget _btn(String label, double yaw, double pitch) => OutlinedButton(
        onPressed: () => _goto(yaw, pitch),
        style: OutlinedButton.styleFrom(
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      );
}

class _P {
  final double x, y, z;
  const _P(this.x, this.y, this.z);
}

class _FaceDef {
  final int dx, dy, dz; // となりの ほうこう (そとむき)
  final List<double> o, u, v; // ずけいの はし と 2つの じく (すべて 0/1)
  final int which; // 0=うえ 1=まえ 2=みぎ 3=した 4=うしろ 5=ひだり
  const _FaceDef(this.dx, this.dy, this.dz, this.o, this.u, this.v, this.which);
}

// x=みぎ  y=おく  z=うえ。 (ox,oy,oz) は ますの かど からの ずれ。
const _faceDefs = <_FaceDef>[
  _FaceDef(0, 0, 1, [0, 1, 1], [1, 0, 0], [0, -1, 0], 0), // うえ
  _FaceDef(0, -1, 0, [0, 0, 1], [1, 0, 0], [0, 0, -1], 1), // まえ
  _FaceDef(1, 0, 0, [1, 0, 1], [0, 1, 0], [0, 0, -1], 2), // みぎ
  _FaceDef(0, 0, -1, [0, 0, 0], [1, 0, 0], [0, 1, 0], 3), // した
  _FaceDef(0, 1, 0, [1, 1, 1], [-1, 0, 0], [0, 0, -1], 4), // うしろ
  _FaceDef(-1, 0, 0, [0, 1, 1], [0, -1, 0], [0, 0, -1], 5), // ひだり
];

class _Quad {
  final List<Offset> pts;
  final double depth;
  final int value; // 0 = シール
  final bool sticker;
  final Color base;
  _Quad(this.pts, this.depth, this.value, this.sticker, this.base);
}

class _StackPainter extends CustomPainter {
  final StackLesson l;
  final double yaw, pitch;
  _StackPainter(this.l, this.yaw, this.pitch);

  // せかい → がめん。 depth が おおきい ほど てまえ。
  List<double> _proj(double x, double y, double z) {
    final cy = cos(yaw), sy = sin(yaw);
    final x1 = x * cy - y * sy;
    final y1 = x * sy + y * cy;
    final cp = cos(pitch), sp = sin(pitch);
    return [x1, -(z * cp + y1 * sp), -y1 * cp + z * sp];
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (l.cells.isEmpty) return;
    final occupied = <int>{for (final c in l.cells) c[0] * 10000 + c[1] * 100 + c[2]};
    bool has(int x, int y, int z) => occupied.contains(x * 10000 + y * 100 + z);

    var minX = 99, maxX = -99, minY = 99, maxY = -99, minZ = 99, maxZ = -99;
    for (final c in l.cells) {
      minX = min(minX, c[0]);
      maxX = max(maxX, c[0] + 1);
      minY = min(minY, c[1]);
      maxY = max(maxY, c[1] + 1);
      minZ = min(minZ, c[2]);
      maxZ = max(maxZ, c[2] + 1);
    }
    final cx = (minX + maxX) / 2, cy = (minY + maxY) / 2, cz = (minZ + maxZ) / 2;
    final dx = (maxX - minX).toDouble(), dy = (maxY - minY).toDouble(), dz = (maxZ - minZ).toDouble();
    final radius = 0.5 * sqrt(dx * dx + dy * dy + dz * dz);
    final scale = min(size.width, size.height) / (radius * 2 * 1.15);
    final ox = size.width / 2, oy = size.height / 2;

    final quads = <_Quad>[];
    for (var i = 0; i < l.cells.length; i++) {
      final c = l.cells[i];
      final f = l.faces[i];
      final cov = l.covered[i];
      for (final d in _faceDefs) {
        if (has(c[0] + d.dx, c[1] + d.dy, c[2] + d.dz)) continue; // となりと くっついた めん
        // そとむき の ほうこうが かめらに むいて いるか
        final nn = _proj(d.dx.toDouble(), d.dy.toDouble(), d.dz.toDouble());
        final n0 = _proj(0, 0, 0);
        if (nn[2] - n0[2] <= 0.0001) continue;
        List<Offset> pts = [];
        double depthSum = 0;
        for (final k in const [[0, 0], [1, 0], [1, 1], [0, 1]]) {
          final wx = c[0] + d.o[0] + d.u[0] * k[0] + d.v[0] * k[1] - cx;
          final wy = c[1] + d.o[1] + d.u[1] * k[0] + d.v[1] * k[1] - cy;
          final wz = c[2] + d.o[2] + d.u[2] * k[0] + d.v[2] * k[1] - cz;
          final p = _proj(wx, wy, wz);
          pts.add(Offset(ox + p[0] * scale, oy + p[1] * scale));
          depthSum += p[2];
        }
        int value;
        bool sticker = false;
        switch (d.which) {
          case 0:
            value = f[0];
            sticker = cov[0];
            break;
          case 1:
            value = f[1];
            sticker = cov[1];
            break;
          case 2:
            value = f[2];
            sticker = cov[2];
            break;
          case 3:
            value = 7 - f[0];
            break;
          case 4:
            value = 7 - f[1];
            break;
          default:
            value = 7 - f[2];
        }
        quads.add(_Quad(pts, depthSum / 4, value, sticker, Colors.white));
      }
    }
    quads.sort((a, b) => a.depth.compareTo(b.depth));
    for (final q in quads) {
      final path = Path()..addPolygon(q.pts, true);
      canvas.drawPath(path, Paint()..color = q.sticker ? const Color(0xFFFFE082) : q.base);
      canvas.drawPath(
          path,
          Paint()
            ..color = Colors.black87
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..strokeJoin = StrokeJoin.round);
      final o = q.pts[0];
      final u = q.pts[1] - q.pts[0];
      final v = q.pts[3] - q.pts[0];
      Offset at(double a, double b) => Offset(o.dx + u.dx * a + v.dx * b, o.dy + u.dy * a + v.dy * b);
      if (q.sticker) {
        final tp = TextPainter(
          text: const TextSpan(text: 'シール', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF6D4C41))),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, at(0.5, 0.5) - Offset(tp.width / 2, tp.height / 2));
        continue;
      }
      final dots = Dice3DPainter.dots[q.value];
      if (dots == null) continue;
      final rr = (u.distance + v.distance) * 0.06;
      final pp = Paint()..color = Colors.black;
      for (final dd in dots) {
        canvas.drawCircle(at(dd[0], dd[1]), rr, pp);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StackPainter old) => old.yaw != yaw || old.pitch != pitch || old.l != l;
}

class Stack3DDialog extends StatelessWidget {
  final String lang;
  final StackLesson lesson;
  const Stack3DDialog({super.key, required this.lang, required this.lesson});

  String _t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFFFFDE7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🎬🐻', style: TextStyle(fontSize: 34)),
            Text(_t('まわして 見よう！', 'Turn it and look!', 'Cùng xoay để xem nào!'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              _t('ゆびで ドラッグすると まわるよ。「まえ・みぎ・うしろ・ひだり・うえ」の ボタンで、その むきから 見えるよ。さいころの むかいあう めんは あわせて 7！',
                  'Drag to turn it. The buttons show it from the front, right, back, left and top. Opposite faces of a dice add up to 7!',
                  'Kéo ngón tay để xoay. Các nút cho xem từ trước, phải, sau, trái, trên. Hai mặt đối diện của xúc xắc cộng lại bằng 7!'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Stack3DView(lesson: lesson),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_t('とじる', 'Close', 'Đóng')),
            ),
          ]),
        ),
      ),
    );
  }
}
