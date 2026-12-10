import 'package:flutter/material.dart';

// 3げんご の えらびかた
String hintTr(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

// ヒント用の ちいさい ピラミッド。
// rows[r][c] = かず (null は からっぽ)。target = オレンジ、srcs = あお でかこむ。
class MiniPyramid extends StatelessWidget {
  final List<List<int?>> rows;
  final List<int>? target; // [r, c]
  final List<List<int>> srcs; // [[r, c], ...]
  final double cell;
  const MiniPyramid({super.key, required this.rows, this.target, this.srcs = const [], this.cell = 40});

  bool _isSrc(int r, int c) => srcs.any((s) => s[0] == r && s[1] == c);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE082), width: 2),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (int r = 0; r < rows.length; r++)
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (int c = 0; c <= r && c < rows[r].length; c++) _cell(r, c),
          ]),
      ]),
    );
  }

  Widget _cell(int r, int c) {
    final isT = target != null && target![0] == r && target![1] == c;
    final isS = _isSrc(r, c);
    final v = rows[r][c];
    return Container(
      width: cell,
      height: cell * 0.78,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isT ? const Color(0xFFFFE082) : (isS ? const Color(0xFFBBDEFB) : Colors.white),
        border: Border.all(
            color: isT ? Colors.deepOrange : (isS ? const Color(0xFF1565C0) : Colors.grey.shade600),
            width: (isT || isS) ? 3 : 1.2),
      ),
      child: Text(isT && v == null ? '？' : (v == null ? '' : '$v'),
          style: TextStyle(
              fontSize: cell * 0.42,
              fontWeight: FontWeight.bold,
              color: isT ? Colors.deepOrange : const Color(0xFF263238))),
    );
  }
}

// ヒント用の「じかんの ものさし」。stops = [もじ...]、gaps = stops の あいだの ラベル (stops.length - 1 こ)。
// '？' を ふくむ ラベルは オレンジで めだたせる。
class HintTimeLine extends StatelessWidget {
  final List<String> stops;
  final List<String> gaps;
  const HintTimeLine({super.key, required this.stops, required this.gaps});

  @override
  Widget build(BuildContext context) {
    final kids = <Widget>[];
    for (int i = 0; i < stops.length; i++) {
      kids.add(Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFE3F2FD),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF1565C0), width: 2),
        ),
        child: Text(stops[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
      ));
      if (i < gaps.length) {
        final q = gaps[i].contains('？');
        kids.add(Column(mainAxisSize: MainAxisSize.min, children: [
          Text(gaps[i],
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold, color: q ? Colors.deepOrange : const Color(0xFF2E7D32))),
          Text('──▶', style: TextStyle(fontSize: 16, color: q ? Colors.deepOrange : const Color(0xFF2E7D32))),
        ]));
      }
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE082), width: 2),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(mainAxisSize: MainAxisSize.min, children: kids),
      ),
    );
  }
}

// ヒント用の ちいさい カレンダー (1つきぶん)。
// marks: ひづけ -> 1 スタート(オレンジ) / 2 7にちごとの めじるし(きいろ) / 3 ゴール(みどり) / 4 はんい(うすい きいろ)
class HintMonthGrid extends StatelessWidget {
  final int month;
  final int days;
  final int firstWeekday; // 0=月 ... 6=日
  final Map<int, int> marks;
  const HintMonthGrid({super.key, required this.month, required this.days, required this.firstWeekday, this.marks = const {}});

  static const List<String> _wk = ['月', '火', '水', '木', '金', '土', '日'];

  Color _bg(int? k) {
    switch (k) {
      case 1:
        return const Color(0xFFFFCC80);
      case 2:
        return const Color(0xFFFFF176);
      case 3:
        return const Color(0xFFA5D6A7);
      case 4:
        return const Color(0xFFFFF9C4);
      default:
        return Colors.grey.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    const w = 34.0;
    final rows = <Widget>[];
    rows.add(Row(mainAxisSize: MainAxisSize.min, children: [
      for (int i = 0; i < 7; i++)
        SizedBox(
            width: w,
            child: Center(
                child: Text(_wk[i],
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: i == 6 ? Colors.red : (i == 5 ? Colors.blue : Colors.black))))),
    ]));
    int d = 1;
    final total = firstWeekday + days;
    final nRows = (total + 6) ~/ 7;
    for (int r = 0; r < nRows; r++) {
      final cells = <Widget>[];
      for (int c = 0; c < 7; c++) {
        final idx = r * 7 + c;
        if (idx < firstWeekday || d > days) {
          cells.add(const SizedBox(width: w, height: 28));
        } else {
          final k = marks[d];
          cells.add(Container(
            width: w - 3,
            height: 25,
            margin: const EdgeInsets.all(1.5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _bg(k),
              borderRadius: BorderRadius.circular(6),
              border: k == 1 ? Border.all(color: Colors.deepOrange, width: 2) : (k == 3 ? Border.all(color: Colors.green, width: 2) : null),
            ),
            child: Text('$d', style: TextStyle(fontSize: 13, fontWeight: (k == 1 || k == 3) ? FontWeight.bold : FontWeight.normal)),
          ));
          d++;
        }
      }
      rows.add(Row(mainAxisSize: MainAxisSize.min, children: cells));
    }
    return Container(
      padding: const EdgeInsets.all(6),
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal, width: 2),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('$month月', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.teal)),
        ...rows,
      ]),
    );
  }
}

// ヒント用の てんの あみ。square = 4つの てん [x, y] (オレンジの ましかく)、box = はこ [x0, y0, size] (てんせん)。
class HintDotGrid extends StatelessWidget {
  final int cols;
  final int rows;
  final List<List<int>>? square;
  final List<int>? box;
  final double cs;
  const HintDotGrid({super.key, required this.cols, required this.rows, this.square, this.box, this.cs = 28});

  @override
  Widget build(BuildContext context) {
    const pad = 14.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400, width: 2),
      ),
      child: CustomPaint(
        size: Size(pad * 2 + (cols - 1) * cs, pad * 2 + (rows - 1) * cs),
        painter: _HintDotPainter(cols, rows, cs, pad, square, box),
      ),
    );
  }
}

class _HintDotPainter extends CustomPainter {
  final int cols, rows;
  final double cs, pad;
  final List<List<int>>? sq;
  final List<int>? box;
  _HintDotPainter(this.cols, this.rows, this.cs, this.pad, this.sq, this.box);

  Offset _p(num x, num y) => Offset(pad + x * cs, pad + y * cs);

  @override
  void paint(Canvas canvas, Size size) {
    final b = box;
    if (b != null) {
      final r = Rect.fromPoints(_p(b[0], b[1]), _p(b[0] + b[2], b[1] + b[2]));
      canvas.drawRect(r, Paint()..color = const Color(0x221565C0));
      // てんせん
      final dash = Paint()
        ..color = const Color(0xFF1565C0)
        ..strokeWidth = 2;
      void dl(Offset a, Offset c) {
        final len = (c - a).distance;
        final dir = (c - a) / len;
        double t = 0;
        while (t < len) {
          canvas.drawLine(a + dir * t, a + dir * (t + 5 < len ? t + 5 : len), dash);
          t += 9;
        }
      }

      dl(r.topLeft, r.topRight);
      dl(r.topRight, r.bottomRight);
      dl(r.bottomRight, r.bottomLeft);
      dl(r.bottomLeft, r.topLeft);
    }
    final s = sq;
    if (s != null && s.length >= 3) {
      final path = Path()..moveTo(_p(s[0][0], s[0][1]).dx, _p(s[0][0], s[0][1]).dy);
      for (int i = 1; i < s.length; i++) {
        final q = _p(s[i][0], s[i][1]);
        path.lineTo(q.dx, q.dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = const Color(0x55FF9800));
      canvas.drawPath(
          path,
          Paint()
            ..color = Colors.deepOrange
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5
            ..strokeJoin = StrokeJoin.round);
    }
    final dot = Paint()..color = Colors.black;
    for (int y = 0; y < rows; y++) {
      for (int x = 0; x < cols; x++) {
        canvas.drawCircle(_p(x, y), 4.5, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HintDotPainter old) => true;
}
