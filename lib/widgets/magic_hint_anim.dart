import 'dart:async';
import 'package:flutter/material.dart';
import '../models/step10_lesson.dart';
import 'math_hint_widgets.dart';

// まほうじんの 「うごく ヒント」。もんだいと おなじ 3×3の ますで、
//   ① 2つの せんを 色で 見せる → ② どちらにも ある ますを とりのぞく → ③ のこりを くらべて かずを みつける
//   → ④ ごうけいが わかる
// を じどうで すすめる。ボタンで とめる・もどる・すすむ・もういちど。
class MagicHintAnim extends StatefulWidget {
  final String lang;
  final List<int?> given; // 9こ (null = あいてる)
  final List<MagicStep> steps;
  const MagicHintAnim({super.key, required this.lang, required this.given, required this.steps});

  @override
  State<MagicHintAnim> createState() => _MagicHintAnimState();
}

class _Frame {
  final int step;
  final int phase;
  const _Frame(this.step, this.phase);
}

class _MagicHintAnimState extends State<MagicHintAnim> {
  late final List<_Frame> _frames;
  int _f = 0;
  bool _playing = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _frames = [
      for (var s = 0; s < widget.steps.length; s++)
        for (var p = 0; p < (widget.steps[s].total ? 3 : 6); p++) _Frame(s, p),
    ];
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 2400), (_) {
      if (!mounted) return;
      if (_f >= _frames.length - 1) {
        setState(() => _playing = false);
        _timer?.cancel();
        return;
      }
      setState(() => _f++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _tr(String ja, String en, String vi) => hintTr(widget.lang, ja, en, vi);
  String _nm(List<String> n) => widget.lang == 'ja' ? n[0] : (widget.lang == 'en' ? n[1] : n[2]);

  // この フレームで わかっている かず
  List<int?> _known(_Frame fr) {
    final k = List<int?>.from(widget.given);
    for (var s = 0; s < fr.step; s++) {
      final st = widget.steps[s];
      if (!st.total) k[st.target] = _solve(st, k);
    }
    final cur = widget.steps[fr.step];
    if (!cur.total && fr.phase >= 5) k[cur.target] = _solve(cur, k);
    return k;
  }

  // ふたつの せんの ごうけいが おなじ → のこりを くらべて ターゲットを もとめる
  int _solve(MagicStep st, List<int?> k) {
    int sum(List<int> cells) {
      var t = 0;
      for (final c in cells) {
        if (c != st.common && c != st.target) t += k[c] ?? 0;
      }
      return t;
    }

    final inA = st.a.contains(st.target);
    // ターゲットが ある がわの たしざん + ターゲット = ぎゃくがわの たしざん
    return inA ? sum(st.b) - sum(st.a) : sum(st.a) - sum(st.b);
  }

  void _go(int f) {
    setState(() => _f = f.clamp(0, _frames.length - 1));
  }

  int _stepStart(int step) => _frames.indexWhere((x) => x.step == step);

  @override
  Widget build(BuildContext context) {
    final fr = _frames[_f];
    final st = widget.steps[fr.step];
    final known = _known(fr);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDE7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.shade300, width: 2),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('🎬 ${_tr('うごく ヒント', 'Moving hint', 'Gợi ý chuyển động')}  ${fr.step + 1}/${widget.steps.length}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF8D6E63))),
        const SizedBox(height: 6),
        _grid(fr, st, known),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Container(
            key: ValueKey('eq${fr.step}_${fr.phase}'),
            constraints: const BoxConstraints(minHeight: 34),
            alignment: Alignment.center,
            child: _equation(fr, st, known),
          ),
        ),
        const SizedBox(height: 4),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Container(
            key: ValueKey('cap${fr.step}_${fr.phase}'),
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Text(_caption(fr, st, known),
                style: const TextStyle(fontSize: 16, height: 1.45, color: Color(0xFF3E2723))),
          ),
        ),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(
            tooltip: _tr('まえの ステップ', 'Previous step', 'Bước trước'),
            icon: const Icon(Icons.skip_previous),
            onPressed: () {
              final s = fr.step;
              _go(fr.phase > 0 ? _stepStart(s) : (s > 0 ? _stepStart(s - 1) : 0));
            },
          ),
          IconButton(
            iconSize: 34,
            tooltip: _playing ? _tr('とめる', 'Pause', 'Dừng') : _tr('さいせい', 'Play', 'Phát'),
            icon: Icon(_playing ? Icons.pause_circle_filled : Icons.play_circle_fill, color: Colors.orange.shade700),
            onPressed: () {
              if (_playing) {
                _timer?.cancel();
                setState(() => _playing = false);
              } else {
                if (_f >= _frames.length - 1) _f = 0;
                setState(() => _playing = true);
                _startTimer();
              }
            },
          ),
          IconButton(
            tooltip: _tr('つぎの ステップ', 'Next step', 'Bước tiếp'),
            icon: const Icon(Icons.skip_next),
            onPressed: () {
              final s = fr.step;
              if (s + 1 < widget.steps.length) {
                _go(_stepStart(s + 1));
              } else {
                _go(_frames.length - 1);
              }
            },
          ),
          IconButton(
            tooltip: _tr('もういちど', 'Replay', 'Xem lại'),
            icon: const Icon(Icons.replay),
            onPressed: () {
              setState(() {
                _f = 0;
                _playing = true;
              });
              _startTimer();
            },
          ),
        ]),
      ]),
    );
  }

  // ---------- 3×3 の ます ----------
  Widget _grid(_Frame fr, MagicStep st, List<int?> known) {
    Widget cell(int i) {
      final inA = st.a.contains(i);
      final inB = st.b.contains(i);
      final isCommon = !st.total && i == st.common && fr.phase >= 1;
      final isTarget = !st.total && i == st.target;
      var bg = Colors.white;
      var border = Colors.grey.shade400;
      if (st.total) {
        if (inA) {
          bg = const Color(0xFFC8E6C9);
          border = Colors.green;
        }
      } else {
        if (inA) {
          bg = const Color(0xFFBBDEFB);
          border = Colors.blue;
        }
        if (inB && fr.phase >= 1) {
          bg = const Color(0xFFFFE0B2);
          border = Colors.orange;
        }
        if (isCommon) {
          bg = const Color(0xFFE1BEE7);
          border = Colors.purple;
        }
        if (isTarget && fr.phase >= 3) border = Colors.red;
      }
      final v = known[i];
      final solvedNow = !st.total && isTarget && fr.phase >= 5;
      final solvedBefore = v != null && widget.given[i] == null && !solvedNow;
      final crossed = isCommon && fr.phase >= 2;
      String label = v != null ? '$v' : '';
      if (v == null && isTarget && !st.total && fr.phase >= 3) label = '？';
      if (crossed && v == null) label = '✕';
      return AnimatedScale(
        scale: solvedNow ? 1.12 : 1.0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.elasticOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          width: 56,
          height: 52,
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: solvedNow || solvedBefore ? const Color(0xFFDCEDC8) : bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: solvedNow ? Colors.green : border, width: 2.4),
          ),
          child: AnimatedOpacity(
            opacity: crossed ? 0.5 : 1,
            duration: const Duration(milliseconds: 300),
            child: Text(label,
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: label == '？' ? Colors.red : (crossed ? Colors.purple : Colors.black87))),
          ),
        ),
      );
    }

    return Column(mainAxisSize: MainAxisSize.min, children: [
      for (var r = 0; r < 3; r++) Row(mainAxisSize: MainAxisSize.min, children: [for (var c = 0; c < 3; c++) cell(r * 3 + c)]),
    ]);
  }

  // ---------- しき ----------
  Widget _equation(_Frame fr, MagicStep st, List<int?> known) {
    const base = TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87);
    if (st.total) {
      final vals = [for (final c in st.a) known[c] ?? 0];
      final sum = vals.fold<int>(0, (a, b) => a + b);
      if (fr.phase == 0) return Text(vals.map((x) => '$x').join(' ＋ ') , style: base.copyWith(color: Colors.transparent));
      final left = vals.map((x) => '$x').join(' ＋ ');
      return Text(fr.phase == 1 ? left : '$left ＝ $sum', style: base.copyWith(color: Colors.green.shade800));
    }
    String tok(int c, {bool target = false}) {
      final v = known[c];
      if (v != null) return '$v';
      return (target && fr.phase >= 3) ? '？' : '□';
    }

    final a = st.a, b = st.b;
    if (fr.phase <= 2) {
      // ぜんぶの ますを ならべる。phase2 では きょうつうの ますに 取り消し線
      List<InlineSpan> side(List<int> cells, Color col) {
        final out = <InlineSpan>[];
        for (var i = 0; i < cells.length; i++) {
          final c = cells[i];
          if (i > 0) out.add(TextSpan(text: ' ＋ ', style: base.copyWith(color: col)));
          final isCommon = c == st.common;
          out.add(TextSpan(
            text: tok(c),
            style: base.copyWith(
              color: isCommon ? Colors.purple : col,
              decoration: (isCommon && fr.phase >= 2) ? TextDecoration.lineThrough : TextDecoration.none,
              decorationThickness: 3,
            ),
          ));
        }
        return out;
      }

      return Text.rich(TextSpan(children: [
        ...side(a, Colors.blue.shade800),
        if (fr.phase >= 1) ...[
          TextSpan(text: '  ＝  ', style: base),
          ...side(b, Colors.orange.shade800),
        ],
      ]));
    }
    // phase 3〜5: きょうつうの ますを のぞいた あと
    final ra = [for (final c in a) if (c != st.common) c];
    final rb = [for (final c in b) if (c != st.common) c];
    final inA = a.contains(st.target);
    int sumKnown(List<int> cells) => cells.fold<int>(0, (t, c) => t + (c == st.target ? 0 : (known[c] ?? 0)));
    String line(List<int> cells) => cells.map((c) => tok(c, target: true)).join(' ＋ ');
    final other = inA ? rb : ra;
    final mine = inA ? ra : rb;
    final s = sumKnown(other);
    final k = sumKnown(mine);
    final t = s - k;
    if (fr.phase == 3) {
      return Text('${line(ra)}  ＝  ${line(rb)}', style: base.copyWith(color: Colors.indigo.shade700));
    }
    if (fr.phase == 4) {
      final l = inA ? line(ra) : '$s';
      final r = inA ? '$s' : line(rb);
      return Text('$l  ＝  $r', style: base.copyWith(color: Colors.indigo.shade700));
    }
    final calc = k == 0 ? '？ ＝ $s' : '？ ＝ $s − $k ＝ $t';
    return Text(calc, style: base.copyWith(color: Colors.green.shade800));
  }

  // ---------- せつめい ----------
  String _caption(_Frame fr, MagicStep st, List<int?> known) {
    final la = _nm(st.la);
    final lb = st.lb.isEmpty ? '' : _nm(st.lb);
    if (st.total) {
      final sum = st.a.fold<int>(0, (t, c) => t + (known[c] ?? 0));
      switch (fr.phase) {
        case 0:
          return _tr('「$la」の かずが ぜんぶ わかったね。この 3つを 足すと ごうけいに なるよ。',
              'All numbers of "$la" are known now. Adding these three gives the total.',
              'Giờ đã biết hết các số của "$la". Cộng 3 số này sẽ ra tổng.');
        case 1:
          return _tr('3つの かずを 足してみよう。', 'Let us add the three numbers.', 'Hãy cộng 3 số lại.');
        default:
          return _tr('ごうけいは $sum！ たて・よこ・ななめ ぜんぶ $sum に なるように、のこりの ますを 1つずつ うめよう。',
              'The total is $sum! Fill the other squares one by one so every line makes $sum.',
              'Tổng là $sum! Hãy điền nốt từng ô sao cho mọi đường đều bằng $sum.');
      }
    }
    switch (fr.phase) {
      case 0:
        return _tr('ごうけいが まだ わからない ときは、2つの せんを くらべよう。まず「$la」（あおい ます）。',
            'When the total is unknown, compare two lines. First "$la" (blue squares).',
            'Khi chưa biết tổng, hãy so sánh hai đường. Trước hết là "$la" (ô xanh dương).');
      case 1:
        return _tr('つぎに「$lb」（オレンジの ます）。2つの せんは ごうけいが おなじ！ むらさきの ますは どちらにも 入って いるね。',
            'Next "$lb" (orange squares). Both lines have the same total! The purple square is in both.',
            'Tiếp theo là "$lb" (ô cam). Hai đường có cùng tổng! Ô tím nằm trong cả hai.');
      case 2:
        return _tr('どちらにも ある むらさきの ますを とりのぞこう。のこりの かずを くらべても、おなじに なるよ。',
            'Remove the purple square that is in both. What is left must still be equal.',
            'Bỏ ô tím có trong cả hai đi. Phần còn lại vẫn phải bằng nhau.');
      case 3:
        return _tr('のこりを しきに すると、こう なるね。？が 知りたい かずだよ。',
            'The rest makes this equation. The ? is the number we want.',
            'Phần còn lại tạo thành phép tính này. Dấu ? là số cần tìm.');
      case 4:
        return _tr('たしざんの できる ほうを けいさん しよう。', 'Work out the side we can add.', 'Hãy tính vế có thể cộng được.');
      default:
        final t = known[st.target];
        return _tr('わかった！ ？に 入る かずは $t だよ。', 'Found it! The ? is $t.', 'Tìm được rồi! Số ở dấu ? là $t.');
    }
  }
}
