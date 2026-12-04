import 'dart:math';
import 'package:flutter/material.dart';
import 'dice3d_painter.dart';

// てんかいず を ゆっくり おって さいころ(はこ) に する うごく ヒント。
// - スライダー / ▶ で おりたたみ ぐあいを かえられる。ゆびで ドラッグ すると まわして 見られる。
// - おると かさなって しまう かたちは、かさなった ところが そのまま 見える。
class NetFoldView extends StatefulWidget {
  final List<List<int>> cells; // [row, col]
  final Map<int, int> values; // ますの ばんごう -> さいころの め (1〜6)
  final Set<int> hidden; // ? を だす ます
  final Map<int, String> cellLabels; // ? の かわりに だす きごう (ア・イ・ウ…)
  final Set<int> marks; // ◎ を だす ます
  final bool tint; // め が ない とき、ますごとに いろを つける
  final double height;
  const NetFoldView({
    super.key,
    required this.cells,
    this.values = const {},
    this.hidden = const {},
    this.cellLabels = const {},
    this.marks = const {},
    this.tint = true,
    this.height = 260,
  });

  @override
  State<NetFoldView> createState() => _NetFoldViewState();
}

class _V {
  final double x, y, z;
  const _V(this.x, this.y, this.z);
  _V operator +(_V o) => _V(x + o.x, y + o.y, z + o.z);
  _V operator -(_V o) => _V(x - o.x, y - o.y, z - o.z);
  _V operator *(double k) => _V(x * k, y * k, z * k);
  double dot(_V o) => x * o.x + y * o.y + z * o.z;
  _V cross(_V o) => _V(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
}

class _NetFoldViewState extends State<NetFoldView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl;
  double _yaw = -0.5;
  double _pitch = 0.75;
  // ぜんぶ の ます の おや (-1 = はじめの ます) と ちょうつがい
  late List<int> _parent;
  late List<_V> _hingeA;
  late List<_V> _hingeD;

  @override
  void initState() {
    super.initState();
    _ctl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200));
    _ctl.addStatusListener((_) {
      if (mounted) setState(() {});
    });
    _build();
    _ctl.forward();
  }

  @override
  void didUpdateWidget(covariant NetFoldView old) {
    super.didUpdateWidget(old);
    if (old.cells != widget.cells) {
      _build();
      _ctl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _build() {
    final cells = widget.cells;
    final n = cells.length;
    _parent = List.filled(n, -1);
    _hingeA = List.filled(n, const _V(0, 0, 0));
    _hingeD = List.filled(n, const _V(0, 0, 0));
    final seen = List.filled(n, false);
    for (var s = 0; s < n; s++) {
      if (seen[s]) continue;
      seen[s] = true;
      final queue = <int>[s];
      while (queue.isNotEmpty) {
        final p = queue.removeAt(0);
        final pr = cells[p][0], pc = cells[p][1];
        for (var k = 0; k < n; k++) {
          if (seen[k]) continue;
          final dr = cells[k][0] - pr, dc = cells[k][1] - pc;
          if (dr.abs() + dc.abs() != 1) continue;
          seen[k] = true;
          _parent[k] = p;
          // ちょうつがい (ふたつの ますの さかいめ)
          late _V a, b;
          if (dc == 1) {
            a = _V(pc + 1.0, pr.toDouble(), 0);
            b = _V(pc + 1.0, pr + 1.0, 0);
          } else if (dc == -1) {
            a = _V(pc.toDouble(), pr.toDouble(), 0);
            b = _V(pc.toDouble(), pr + 1.0, 0);
          } else if (dr == 1) {
            a = _V(pc.toDouble(), pr + 1.0, 0);
            b = _V(pc + 1.0, pr + 1.0, 0);
          } else {
            a = _V(pc.toDouble(), pr.toDouble(), 0);
            b = _V(pc + 1.0, pr.toDouble(), 0);
          }
          // ほうこう n = おや → こ。 じく d = z × n (うらがわ(した)へ おる)
          final nx = dc.toDouble(), ny = dr.toDouble();
          _hingeA[k] = a;
          _hingeD[k] = _V(-ny, nx, 0);
          queue.add(k);
        }
      }
    }
  }

  _V _rot(_V v, _V a, _V d, double th) {
    final r = v - a;
    final c = cos(th), s = sin(th);
    final k = d.cross(r) * s;
    final dd = d * (d.dot(r) * (1 - c));
    return a + r * c + k + dd;
  }

  _V _world(int f, _V p, double th) {
    var cur = p;
    var i = f;
    while (i >= 0 && _parent[i] >= 0) {
      cur = _rot(cur, _hingeA[i], _hingeD[i], th);
      i = _parent[i];
    }
    return cur;
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _ctl,
          builder: (context, _) => GestureDetector(
            onPanUpdate: (d) => setState(() {
              _yaw += d.delta.dx * 0.01;
              _pitch = (_pitch - d.delta.dy * 0.01).clamp(-1.4, 1.4).toDouble();
            }),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: const Color(0xFFF1F8E9),
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _NetFoldPainter(this, _ctl.value),
                ),
              ),
            ),
          ),
        ),
      ),
      AnimatedBuilder(
        animation: _ctl,
        builder: (context, _) => Row(children: [
          IconButton(
            icon: Icon(_ctl.isAnimating ? Icons.pause_circle : Icons.play_circle, size: 34, color: const Color(0xFF2E7D32)),
            onPressed: () {
              if (_ctl.isAnimating) {
                _ctl.stop();
              } else if (_ctl.value >= 0.999) {
                _ctl.reverse();
              } else {
                _ctl.forward();
              }
            },
          ),
          Expanded(
            child: Slider(
              value: _ctl.value,
              onChanged: (v) {
                _ctl.stop();
                _ctl.value = v;
              },
            ),
          ),
          const SizedBox(width: 4),
        ]),
      ),
    ]);
  }
}

class _NetFoldPainter extends CustomPainter {
  final _NetFoldViewState st;
  final double t;
  _NetFoldPainter(this.st, this.t);

  static const _tints = [
    Color(0xFFFFCDD2),
    Color(0xFFBBDEFB),
    Color(0xFFC8E6C9),
    Color(0xFFFFF9C4),
    Color(0xFFE1BEE7),
    Color(0xFFFFE0B2),
    Color(0xFFB2EBF2),
    Color(0xFFD7CCC8),
  ];

  // ゆらぎ: ゆっくり おる ほど ていねいに
  _V _view(_V p) {
    // z まわり (yaw) → x まわり (pitch)
    final cy = cos(st._yaw), sy = sin(st._yaw);
    final x1 = p.x * cy - p.y * sy;
    final y1 = p.x * sy + p.y * cy;
    final cp = cos(st._pitch), sp = sin(st._pitch);
    final y2 = y1 * cp - p.z * sp;
    final z2 = y1 * sp + p.z * cp;
    return _V(x1, y2, z2);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = st.widget;
    final cells = w.cells;
    if (cells.isEmpty) return;
    final th = t * pi / 2;
    final rows = cells.map((c) => c[0]).reduce(max) + 1;
    final cols = cells.map((c) => c[1]).reduce(max) + 1;
    final span = max(max(rows, cols).toDouble(), 3.0);
    final scale = min(size.width, size.height) / (span * 1.25);

    // 各 ますの 4つの かど (せかい ざひょう → かめら ざひょう)
    final faces = <_Face>[];
    var sum = const _V(0, 0, 0);
    for (var i = 0; i < cells.length; i++) {
      final r = cells[i][0].toDouble(), c = cells[i][1].toDouble();
      final flat = [_V(c, r, 0), _V(c + 1, r, 0), _V(c + 1, r + 1, 0), _V(c, r + 1, 0)];
      final world = [for (final p in flat) st._world(i, p, th)];
      final cam = [for (final p in world) _view(p)];
      faces.add(_Face(i, cam));
      for (final p in cam) {
        sum = sum + p;
      }
    }
    final mid = sum * (1 / (cells.length * 4));
    final ox = size.width / 2, oy = size.height / 2;
    Offset px(_V p) => Offset(ox + (p.x - mid.x) * scale, oy + (p.y - mid.y) * scale);

    faces.sort((a, b) => a.depth.compareTo(b.depth));
    for (final f in faces) {
      final pts = [for (final p in f.cam) px(p)];
      final front = f.normalZ > 0;
      final path = Path()..addPolygon(pts, true);
      Color fill;
      if (!front) {
        fill = const Color(0xFFCFD8DC); // うらがわ
      } else if (w.values.containsKey(f.idx) && !w.hidden.contains(f.idx)) {
        fill = Colors.white;
      } else if (w.tint) {
        fill = _tints[f.idx % _tints.length];
      } else {
        fill = Colors.white;
      }
      if (front && w.marks.contains(f.idx)) fill = const Color(0xFFFFF59D);
      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(
          path,
          Paint()
            ..color = Colors.black87
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeJoin = StrokeJoin.round);
      if (!front) continue;
      // め (ドット) / ? / ◎
      final o = pts[0];
      final u = pts[1] - pts[0];
      final v = pts[3] - pts[0];
      Offset at(double a, double b) => Offset(o.dx + u.dx * a + v.dx * b, o.dy + u.dy * a + v.dy * b);
      if (w.hidden.contains(f.idx)) {
        final lb = w.cellLabels[f.idx] ?? '?';
        _text(canvas, lb, at(0.5, 0.5), u.distance * 0.6, const Color(0xFF6A1B9A));
      } else if (w.values.containsKey(f.idx)) {
        final dots = Dice3DPainter.dots[w.values[f.idx]];
        if (dots != null) {
          final rr = (u.distance + v.distance) * 0.06;
          final pp = Paint()..color = Colors.black;
          for (final d in dots) {
            canvas.drawCircle(at(d[0], d[1]), rr, pp);
          }
        }
      }
      if (w.marks.contains(f.idx)) {
        final c = at(0.5, 0.5);
        canvas.drawCircle(
            c,
            u.distance * 0.28,
            Paint()
              ..color = const Color(0xFFD81B60)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3);
        canvas.drawCircle(c, u.distance * 0.12, Paint()..color = const Color(0xFFD81B60));
      }
    }
  }

  void _text(Canvas canvas, String s, Offset c, double fs, Color color) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: fs, fontWeight: FontWeight.bold, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _NetFoldPainter old) => true;
}

class _Face {
  final int idx;
  final List<_V> cam; // かめら ざひょう (z が おおきい ほど てまえ)
  _Face(this.idx, this.cam);
  double get depth => (cam[0].z + cam[1].z + cam[2].z + cam[3].z) / 4;
  double get normalZ {
    final a = cam[1] - cam[0];
    final b = cam[3] - cam[0];
    return a.x * b.y - a.y * b.x; // (a × b).z
  }
}

// ダイアログ: いくつかの てんかいず から えらんで おってみる。
class NetFoldDialog extends StatefulWidget {
  final String lang;
  final List<List<List<int>>> nets;
  final List<Map<int, int>> values; // nets と おなじ ながさ (なければ 空)
  final List<Set<int>> hidden;
  final List<Map<int, String>> cellLabels;
  final List<Set<int>> marks;
  final List<String> labels;
  final int initial;
  const NetFoldDialog({
    super.key,
    required this.lang,
    required this.nets,
    this.values = const [],
    this.hidden = const [],
    this.cellLabels = const [],
    this.marks = const [],
    this.labels = const [],
    this.initial = 0,
  });

  @override
  State<NetFoldDialog> createState() => _NetFoldDialogState();
}

class _NetFoldDialogState extends State<NetFoldDialog> {
  late int _sel = widget.initial.clamp(0, widget.nets.length - 1).toInt();

  String _t(String ja, String en, String vi) => widget.lang == 'ja' ? ja : (widget.lang == 'en' ? en : vi);

  @override
  Widget build(BuildContext context) {
    final i = _sel;
    return Dialog(
      backgroundColor: const Color(0xFFFFFDE7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🎬🐻', style: TextStyle(fontSize: 34)),
            Text(_t('おって みよう！', 'Let\'s fold it!', 'Cùng gấp thử nào!'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              _t('スライダーを うごかすと、てんかいずが さいころに なるよ。ゆびで ドラッグすると まわして 見られるよ。かさなって しまう ところが ないか 見てみよう！',
                  'Move the slider to fold the net into a dice. Drag to rotate the view. Look for squares that land on top of each other!',
                  'Kéo thanh trượt để gấp hình khai triển thành xúc xắc. Kéo ngón tay để xoay. Hãy xem có ô nào bị chồng lên nhau không!'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            if (widget.nets.length > 1)
              Wrap(spacing: 6, runSpacing: 4, alignment: WrapAlignment.center, children: [
                for (var k = 0; k < widget.nets.length; k++)
                  ChoiceChip(
                    label: Text(k < widget.labels.length ? widget.labels[k] : '${k + 1}'),
                    selected: k == _sel,
                    onSelected: (_) => setState(() => _sel = k),
                  ),
              ]),
            const SizedBox(height: 6),
            NetFoldView(
              key: ValueKey('net$i'),
              cells: widget.nets[i],
              values: i < widget.values.length ? widget.values[i] : const {},
              hidden: i < widget.hidden.length ? widget.hidden[i] : const {},
              cellLabels: i < widget.cellLabels.length ? widget.cellLabels[i] : const {},
              marks: i < widget.marks.length ? widget.marks[i] : const {},
              tint: i >= widget.values.length || widget.values[i].isEmpty,
            ),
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
