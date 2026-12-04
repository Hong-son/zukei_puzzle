import 'dart:math';
import 'package:flutter/material.dart';
import '../models/fold_lesson.dart';
import '../services/fold_engine.dart';
import 'fold_painter.dart';

// おった かみを 1かい ずつ ひらく うごく ヒント。
// かたちを きった ところは、おり目を さかいに かがみの ように はんたいがわへ うつるよ。
class FoldAnimView extends StatefulWidget {
  final FoldQuestion q;
  final double size;
  const FoldAnimView({super.key, required this.q, this.size = 240});


  @override
  State<FoldAnimView> createState() => _FoldAnimViewState();
}

class _FoldAnimViewState extends State<FoldAnimView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl; // 0 〜 2 (0=おった  1=1かいひらく  2=2かいひらく)

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, lowerBound: 0, upperBound: 2, duration: const Duration(milliseconds: 6000));
    _ctl.addStatusListener((_) {
      if (mounted) setState(() {});
    });
    _ctl.animateTo(widget.q.step.toDouble(), duration: Duration(milliseconds: 3000 * widget.q.step));
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      AnimatedBuilder(
        animation: _ctl,
        builder: (context, _) {
          final p = _ctl.value;
          final st = widget.q.step;
          final label = p < 0.02
              ? 'おった かたち'
              : (p < 1 - 0.02
                  ? '1かいめ ひらく'
                  : (st == 1 || p >= 1.98 ? '${st}かい ひらいた' : (p < 1.02 ? '1かい ひらいた' : '2かいめ ひらく')));
          return Column(children: [
            Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300, width: 2),
              ),
              child: CustomPaint(painter: _FoldAnimPainter(widget.q, p)),
            ),
          ]);
        },
      ),
      AnimatedBuilder(
        animation: _ctl,
        builder: (context, _) => Row(children: [
          IconButton(
            icon: Icon(_ctl.isAnimating ? Icons.pause_circle : Icons.play_circle, size: 34, color: const Color(0xFF00897B)),
            onPressed: () {
              if (_ctl.isAnimating) {
                _ctl.stop();
              } else if (_ctl.value >= widget.q.step - 0.01) {
                _ctl.animateTo(0, duration: Duration(milliseconds: 1500 * widget.q.step));
              } else {
                _ctl.animateTo(widget.q.step.toDouble(), duration: Duration(milliseconds: 3000 * widget.q.step));
              }
            },
          ),
          Expanded(
            child: Slider(
              min: 0,
              max: widget.q.step.toDouble(),
              divisions: 20 * widget.q.step,
              value: _ctl.value,
              onChanged: (v) {
                _ctl.stop();
                _ctl.value = v;
              },
            ),
          ),
        ]),
      ),
    ]);
  }
}

class _FoldAnimPainter extends CustomPainter {
  final FoldQuestion q;
  final double p; // 0〜2
  _FoldAnimPainter(this.q, this.p);

  Path _poly(FoldMap m, List<Offset> pts, double sx, double sy) {
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final o = m.toPx(pts[i].dx * sx, pts[i].dy * sy);
      if (i == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    path.close();
    return path;
  }

  void _piece(Canvas canvas, FoldMap m, int c, double sx, double sy, bool cut, double shade) {
    final path = _poly(m, FoldEngine.verts(c), sx, sy);
    final paper = Color.lerp(const Color(0xFFFFF8E1), const Color(0xFFD7CCC8), shade)!;
    canvas.drawPath(path, Paint()..color = paper);
    if (cut) {
      canvas.drawPath(path, Paint()..color = const Color(0x553F51B5));
      canvas.save();
      canvas.clipPath(path);
      final lp = Paint()
        ..color = const Color(0xFF3F51B5)
        ..strokeWidth = 1.2;
      final b = path.getBounds();
      for (var t = b.left - b.height; t < b.right; t += 5) {
        canvas.drawLine(Offset(t, b.bottom), Offset(t + b.height, b.top), lp);
      }
      canvas.restore();
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0x55000000)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8);
  }

  void _dash(Canvas c, Offset a, Offset b) {
    final pnt = Paint()
      ..color = const Color(0xFFEF6C00)
      ..strokeWidth = 2.5;
    final len = (b - a).distance;
    if (len == 0) return;
    final d = (b - a) / len;
    for (var t = 0.0; t < len; t += 10) {
      c.drawLine(a + d * t, a + d * min(t + 6, len), pnt);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final m = FoldMap(size, 2, pad: 10);
    final base = FoldEngine.paper(q.shape);
    final cut = q.cut.toSet();

    // 1だんかい: たて(上下) に ひらく。 き: 0〜1
    final p1 = p.clamp(0.0, 1.0).toDouble();
    final p2 = (p - 1).clamp(0.0, 1.0).toDouble();
    final flap1 = cos(pi * p1); // 1 → -1
    final flap2 = cos(pi * p2);

    // いまの ぜんたい (あとから ひらく ぶぶんの もとに なる)
    final s1 = FoldEngine.unionY(base);
    final a1 = FoldEngine.answer(q, 1);

    // ① もとの かみ (おった まま) と、1かいめの はね
    if (p2 <= 0) {
      for (final c in base) {
        _piece(canvas, m, c, 1, 1, cut.contains(c), 0);
      }
      for (final c in base) {
        final shade = (1 - flap1.abs()) * 0.35;
        _piece(canvas, m, c, 1, flap1, cut.contains(c), shade);
      }
      // おり目
      _dash(canvas, m.toPx(0, 0), m.toPx(1, 0));
    } else {
      // 2だんかい: 1かい ひらいた かみ ぜんたい が、x=0 を さかいに ひらく
      for (final c in s1) {
        _piece(canvas, m, c, 1, 1, a1.contains(c), 0);
      }
      for (final c in s1) {
        final shade = (1 - flap2.abs()) * 0.35;
        _piece(canvas, m, c, flap2, 1, a1.contains(c), shade);
      }
      _dash(canvas, m.toPx(0, -1), m.toPx(0, 1));
    }
  }

  @override
  bool shouldRepaint(covariant _FoldAnimPainter old) => old.p != p || old.q != q;
}

class FoldAnimDialog extends StatelessWidget {
  final String lang;
  final FoldQuestion q;
  final int number; // もんだい ばんごう (1〜)
  const FoldAnimDialog({super.key, required this.lang, required this.q, required this.number});

  String _t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFFFFDE7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🎬🐻', style: TextStyle(fontSize: 34)),
            Text(_t('ひらいて みよう！', 'Let\'s unfold it!', 'Cùng mở giấy nào!'),
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              _t('オレンジの てんせんが おり目。おり目を さかいに、きった ところが かがみのように はんたいがわに できるよ。スライダーで ゆっくり 見て、おなじ ところを ぬろう！',
                  'The orange dotted line is the fold. The cut part appears on the other side like a mirror. Slow it down with the slider, then paint the same places!',
                  'Đường chấm cam là nếp gấp. Phần bị cắt sẽ hiện ra đối xứng ở phía bên kia như trong gương. Hãy kéo thanh trượt xem chậm, rồi tô đúng những chỗ đó!'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            FoldAnimView(q: q, size: 250),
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
