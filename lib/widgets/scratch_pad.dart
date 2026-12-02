import 'dart:math';
import 'package:flutter/material.dart';

// ゆびで かける「ノート」。けいさんの とちゅうを かいて かんがえる ための ばしょ。
class ScratchPad extends StatefulWidget {
  final double height;
  final String lang;
  const ScratchPad({super.key, this.height = 170, this.lang = 'ja'});

  @override
  State<ScratchPad> createState() => _ScratchPadState();
}

class _ScratchPadState extends State<ScratchPad> {
  final List<List<Offset>> _strokes = [];

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        Text(lang == 'ja' ? '📝 ここに かいて かんがえよう' : (lang == 'en' ? '📝 Write your working here' : '📝 Viết nháp vào đây'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF5D4037))),
        const Spacer(),
        TextButton.icon(
          style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 6)),
          onPressed: _strokes.isEmpty ? null : () => setState(_strokes.clear),
          icon: const Icon(Icons.backspace_outlined, size: 16),
          label: Text(lang == 'ja' ? 'けす' : (lang == 'en' ? 'Clear' : 'Xóa'), style: const TextStyle(fontSize: 13)),
        ),
      ]),
      Container(
        height: max(100.0, min(widget.height, MediaQuery.of(context).size.height * 0.22)),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFFB300), width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (d) => setState(() => _strokes.add([d.localPosition])),
            onPanUpdate: (d) => setState(() {
              if (_strokes.isNotEmpty) _strokes.last.add(d.localPosition);
            }),
            child: CustomPaint(painter: _PadPainter(_strokes), size: Size.infinite),
          ),
        ),
      ),
    ]);
  }
}

class _PadPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  _PadPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final pen = Paint()
      ..color = const Color(0xFF1565C0)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final s in strokes) {
      if (s.length == 1) {
        canvas.drawCircle(s.first, 1.8, Paint()..color = const Color(0xFF1565C0));
        continue;
      }
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (var i = 1; i < s.length; i++) {
        path.lineTo(s[i].dx, s[i].dy);
      }
      canvas.drawPath(path, pen);
    }
  }

  @override
  bool shouldRepaint(covariant _PadPainter old) => true;
}

// ひっさんの わく (こたえの ところは からっぽ)
class HissanGrid extends StatelessWidget {
  final int a;
  final String op; // '＋' | '−'
  final int b;
  const HissanGrid({super.key, required this.a, required this.op, required this.b});

  @override
  Widget build(BuildContext context) {
    final n = max(a.toString().length, b.toString().length) + 1;
    Widget cell(String s, {bool box = false}) => Container(
          width: 38,
          height: 42,
          alignment: Alignment.center,
          margin: const EdgeInsets.all(1),
          decoration: box
              ? BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFFFB300), width: 2),
                )
              : null,
          child: Text(s, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF3E2723))),
        );
    List<Widget> digits(String sign, int v) {
      final s = v.toString().padLeft(n, ' ');
      return [cell(sign), for (final c in s.split('')) cell(c.trim())];
    }

    return Center(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(12)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min, children: digits('', a)),
          Row(mainAxisSize: MainAxisSize.min, children: digits(op, b)),
          Container(height: 3, width: 38.0 * (n + 1) + 2 * (n + 1), color: const Color(0xFF3E2723)),
          Row(mainAxisSize: MainAxisSize.min, children: [cell(''), for (var i = 0; i < n; i++) cell('', box: true)]),
        ]),
      ),
    );
  }
}
