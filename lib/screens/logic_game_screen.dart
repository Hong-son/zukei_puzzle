import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../services/hint_tips.dart';
import '../widgets/logic_painters.dart';
import '../models/logic_lesson.dart';
import '../services/logic_engine.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import 'reward_screen.dart';

// かんがえる パズル: えらぶ / すうじを いれる。ちがうときは「ちがう ところが ある」だけ しらせる。
class LogicGameScreen extends StatefulWidget {
  final LogicLesson lesson;
  const LogicGameScreen({super.key, required this.lesson});

  @override
  State<LogicGameScreen> createState() => _LogicGameScreenState();
}

class _LogicGameScreenState extends State<LogicGameScreen> {
  late List<Set<int>> _sel; // えらんだ ばんごう (ア=0, イ=1, …)
  late List<List<int?>> _nums; // すうじを いれる もんだい
  final Set<int> _locked = {};
  int _tries = 0;

  static const _kana = ['ア', 'イ', 'ウ', 'エ', 'オ', 'カ', 'キ', 'ク'];
  // ほんの ずの ほうけい (おりがみ ア〜エ)
  static const List<List<List<double>>> _foldOptions = [
    [[50, 0], [100, 86], [0, 86]], // ア さんかく
    [[0, 0], [60, 0], [60, 60], [0, 60]], // イ ましかく
    [[60, 0], [60, 60], [0, 100], [0, 40]], // ウ ひしがた
    [[0, 25], [60, 0], [60, 100], [0, 75]], // エ だいけい
  ];

  List<LogicQuestion> get _qs => widget.lesson.questions;

  @override
  void initState() {
    super.initState();
    _sel = List.generate(_qs.length, (_) => <int>{});
    _nums = [for (final q in _qs) List<int?>.filled(_numCount(q), null)];
  }

  int _numCount(LogicQuestion q) {
    if (q.type != 'path') return 0;
    return q.data['ask'] == 'order' ? 1 : (q.data['cells'] as num).toInt() - 2;
  }

  String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  // ---------- こたえあわせ ----------
  bool _isAnswered(int i) {
    final q = _qs[i];
    if (q.type == 'path') return _nums[i].every((n) => n != null);
    if (q.type == 'cubes1' || q.type == 'cubes2') return _sel[i].length == 2;
    return _sel[i].length == 1;
  }

  bool _isCorrect(int i) {
    final q = _qs[i];
    switch (q.type) {
      case 'tile':
        return setEquals(_sel[i], {LogicEngine.tileAnswer(q)});
      case 'foldcut':
        return setEquals(_sel[i], {(q.data['answer'] as num).toInt()});
      case 'cubes1':
        return setEquals(_sel[i], LogicEngine.cubes1Answer(q).toSet());
      case 'cubes2':
        return LogicEngine.cubes2Selected(q, _sel[i]);
      default:
        final a = LogicEngine.pathAnswers(q);
        return a.length == _nums[i].length && [for (var k = 0; k < a.length; k++) a[k] == _nums[i][k]].every((e) => e);
    }
  }

  void _fillAnswer(int i) {
    final q = _qs[i];
    setState(() {
      switch (q.type) {
        case 'tile':
          _sel[i] = {LogicEngine.tileAnswer(q)};
          break;
        case 'foldcut':
          _sel[i] = {(q.data['answer'] as num).toInt()};
          break;
        case 'cubes1':
          _sel[i] = LogicEngine.cubes1Answer(q).toSet();
          break;
        case 'cubes2':
          final a = LogicEngine.cubes2Answers(q);
          _sel[i] = a.isEmpty ? <int>{} : a.first.toSet();
          break;
        default:
          final a = LogicEngine.pathAnswers(q);
          for (var k = 0; k < a.length && k < _nums[i].length; k++) {
            _nums[i][k] = a[k];
          }
      }
      _locked.add(i);
    });
  }

  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    for (var i = 0; i < _qs.length; i++) {
      if (!_isAnswered(i)) {
        _snack(_t(lang, 'まだ こたえて いない もんだいが あるよ', 'Some questions are not answered yet', 'Còn câu chưa trả lời'));
        return;
      }
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    var ok = true;
    for (var i = 0; i < _qs.length; i++) {
      if (!_isCorrect(i)) ok = false;
    }
    if (ok) {
      final stars = RewardService.calcStars(_tries);
      final rs = context.read<RewardService>();
      final ps = context.read<ProgressService>();
      await rs.addReward(stars);
      await ps.markCompleted(widget.lesson.id);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => RewardScreen(tries: _tries, starsEarned: stars)),
      );
      return;
    }
    _snack(_t(lang, 'ちがう ところが あるよ。もういちど よく かんがえよう', 'Something is wrong. Think again carefully',
        'Có chỗ chưa đúng. Hãy suy nghĩ lại nhé'));
  }

  String _hintText(LogicQuestion q, String lang) {
    switch (q.type) {
      case 'tile':
        return _t(
            lang,
            'ピースを まわして（むきを かえて）4つ ならべてみよう。どうしても すきまが できてしまう かたちが こたえだよ。',
            'Rotate the piece and try placing 4 of them. The shape that always leaves gaps is the answer.',
            'Hãy xoay mảnh và thử xếp 4 cái. Hình nào luôn để lại khe hở là đáp án.');
      case 'foldcut':
        return _t(
            lang,
            'おった あとに 2まい かさなっている ところだけが のこるよ。それを ひらくと、おりめ（てんせん）を さかいに ひだりみぎ たいしょうな かたちに なるよ。',
            'Only the part where 2 layers overlap remains. When unfolded, it becomes symmetrical across the fold line.',
            'Chỉ phần chồng 2 lớp còn lại. Khi mở ra, hình đối xứng qua nếp gấp.');
      case 'cubes1':
        return _t(
            lang,
            'まえ・うしろ・左・右から 見た かたちが ぜんぶ おなじで、さらに 上から 見た かたちも それと おなじに なる つみ木を さがそう。',
            'Look for the blocks whose view from the front, back, left and right are the same, and whose top view is the same too.',
            'Tìm khối có hình nhìn từ trước, sau, trái, phải giống nhau và hình nhìn từ trên cũng giống như vậy.');
      case 'cubes2':
        return _t(
            lang,
            'つみ木の かずを たしてみよう。ぜんぶで 9こ。いまの くみあわせとは べつの 2つで 9こに なる ものを さがして、うらがえしに したり まわしたりして あうか かんがえよう。',
            'Add up the number of cubes (9 in total). Find another pair with 9 cubes and think whether they can fit when turned over or rotated.',
            'Hãy cộng số khối (tổng cộng 9). Tìm cặp khác có đủ 9 khối rồi nghĩ xem lật/xoay có ghép khít không.');
      default:
        return _t(
            lang,
            'ますを たてか よこに 1つずつ すすむよ（ひだりや うえに もどっても いいよ）。おなじ かずは 2どと とおれないから、1から じゅんに たどってみよう。',
            'Move one cell up, down, left or right. You cannot use the same number twice. Trace the path from 1.',
            'Đi mỗi lần 1 ô lên/xuống/trái/phải. Không được dùng một số 2 lần. Hãy lần theo đường đi từ số 1.');
    }
  }


  // ---------- ますの みち: もんだい せんようの ヒント ----------
  String _vals(List<List<int>> cells, List<List<int>> g, String lang) =>
      cells.map((c) => '「${g[c[0]][c[1]]}」').join(_t(lang, 'と', ' / ', ' / '));

  List<List<int>> _nbrs(List<List<int>> g, int r, int c, Set<int> bad) {
    final rows = g.length, cols = g[0].length;
    final out = <List<int>>[];
    for (final d in const [[1, 0], [0, 1], [-1, 0], [0, -1]]) {
      final nr = r + d[0], nc = c + d[1];
      if (nr < 0 || nr >= rows || nc < 0 || nc >= cols || bad.contains(nr * cols + nc)) continue;
      out.add([nr, nc]);
    }
    return out;
  }

  List<_PHStage> _pathStages(LogicQuestion q, String lang) {
    final g = LogicEngine.grid(q.data['grid']);
    final R = g.length, C = g[0].length;
    final k = (q.data['cells'] as num).toInt();
    final order = q.data['ask'] == 'order';
    final sv = g[0][0], gv = g[R - 1][C - 1];
    final slashed = <int>{};
    for (var r = 0; r < R; r++) {
      for (var c = 0; c < C; c++) {
        if ((r == 0 && c == 0) || (r == R - 1 && c == C - 1)) continue;
        if (g[r][c] == sv || g[r][c] == gv) slashed.add(r * C + c);
      }
    }
    final startId = 0, goalId = (R - 1) * C + (C - 1);
    final sn = _nbrs(g, 0, 0, {...slashed, goalId});
    final gn = _nbrs(g, R - 1, C - 1, {...slashed, startId});
    final stages = <_PHStage>[];

    // 1) スタートと ゴール、とおれない ます
    stages.add(_PHStage(
      _t(
            lang,
            'スタートは 左上の「$sv」、ゴールは 右下の「$gv」。みちは ぜんぶで $kます だよ。\nみちの ますの かずは ぜんぶ ちがう かずに なるよ。',
            'The start is the top-left 「$sv」 and the goal is the bottom-right 「$gv」. The path has $k cells.\nAll numbers on the path must be different.',
            'Xuất phát là ô trên-trái 「$sv」, đích là ô dưới-phải 「$gv」. Đường đi có $k ô.\nCác số trên đường đi phải khác nhau hết.',
          ) +
          (slashed.isEmpty
              ? ''
              : '\n' +
                  _t(
                    lang,
                    '「$sv」は スタートで、「$gv」は ゴールで もう つかって いるね。だから ほかの「$sv」「$gv」の ます（×じるし）は とおれないよ。',
                    '「$sv」 is already used by the start and 「$gv」 by the goal, so the other cells with $sv or $gv (marked ×) cannot be on the path.',
                    '「$sv」 đã dùng ở ô xuất phát, 「$gv」 đã dùng ở ô đích, nên các ô khác ghi $sv hoặc $gv (dấu ×) không thể nằm trên đường đi.',
                  )),
      {0, goalId},
      slashed,
    ));

    // 2) スタートと ゴールの となり
    stages.add(_PHStage(
      _t(
        lang,
        'スタート「$sv」の となりの ますは ${_vals(sn, g, lang)}。\nゴール「$gv」に はいれる ますは ${_vals(gn, g, lang)}。\nみちは かならず この ますを とおるよ（いろが ついた ます）。',
        'Cells next to the start 「$sv」: ${_vals(sn, g, lang)}.\nCells you can enter the goal 「$gv」 from: ${_vals(gn, g, lang)}.\nThe path must go through them (coloured cells).',
        'Các ô kề ô xuất phát 「$sv」: ${_vals(sn, g, lang)}.\nCác ô có thể đi vào đích 「$gv」: ${_vals(gn, g, lang)}.\nĐường đi chắc chắn đi qua các ô này (ô tô màu).',
      ),
      {0, goalId, for (final c in sn) c[0] * C + c[1], for (final c in gn) c[0] * C + c[1]},
      slashed,
    ));

    // 3) すすむ かいすう
    final minMoves = R + C - 2, moves = k - 1, extra = moves - minMoves;
    stages.add(_PHStage(
      extra <= 0
          ? _t(
              lang,
              'スタートから ゴールまで いちばん みじかく いくと $minMoves かい すすむよ（みぎ・した だけ）。\nこの みちは $k ますだから $moves かい。まわりみちは できないよ。みぎと した だけに すすむ みちだよ。',
              'The shortest way from start to goal is $minMoves moves (only right and down).\nThis path has $k cells = $moves moves, so there is no detour: only right and down moves.',
              'Đi ngắn nhất từ xuất phát đến đích là $minMoves bước (chỉ sang phải và xuống dưới).\nĐường này có $k ô = $moves bước nên không đi vòng: chỉ đi sang phải và xuống dưới.',
            )
          : _t(
              lang,
              'スタートから ゴールまで いちばん みじかく いくと $minMoves かい すすむよ。\nこの みちは $k ますだから $moves かい すすむ。だから ひだりや うえに もどる ステップが ${extra ~/ 2}かい ふくまれるよ。',
              'The shortest way from start to goal is $minMoves moves.\nThis path has $k cells = $moves moves, so it includes ${extra ~/ 2} step(s) going left or up.',
              'Đi ngắn nhất từ xuất phát đến đích là $minMoves bước.\nĐường này có $k ô = $moves bước nên có ${extra ~/ 2} bước đi sang trái hoặc đi lên.',
            ),
      {0, goalId},
      slashed,
    ));

    // 4) 1つずつ たどる
    final branch = <String>[];
    for (final n in sn) {
      final nv = g[n[0]][n[1]];
      final next = _nbrs(g, n[0], n[1], {...slashed, 0})
          .where((c) => g[c[0]][c[1]] != sv && g[c[0]][c[1]] != nv)
          .toList();
      branch.add(_t(
        lang,
        '「$nv」へ すすむと、つぎは ${next.isEmpty ? 'どこにも いけない（いきどまり）' : _vals(next, g, lang)}。',
        'Going to 「$nv」, the next cell can be ${next.isEmpty ? 'nowhere (dead end)' : _vals(next, g, lang)}.',
        'Đi vào 「$nv」 thì ô tiếp theo có thể là ${next.isEmpty ? 'không đâu cả (ngõ cụt)' : _vals(next, g, lang)}.',
      ));
    }
    stages.add(_PHStage(
      _t(lang, 'ゆびで 1つずつ たどって みよう。\n', 'Trace with your finger one cell at a time.\n', 'Hãy lần từng ô bằng ngón tay.\n') +
          branch.join('\n') +
          '\n' +
          _t(
            lang,
            'おなじ かずに ぶつかったり、ゴールに つけなかったり したら、もどって べつの みちを ためそう。',
            'If you meet the same number again or cannot reach the goal, go back and try another way.',
            'Nếu gặp lại số đã đi hoặc không tới được đích, hãy quay lại thử đường khác.',
          ) +
          '\n' +
          (order
              ? _t(
                  lang,
                  'みちが わかったら、スタートを 1ます目として かぞえて、「${q.data['target']}」は なんます目か こたえよう。（「${q.data['target']}」が 2つ ある ときは、みちの ほうの ものだよ）',
                  'Once you find the path, count the start as the 1st cell and answer which cell 「${q.data['target']}」 is. (If 「${q.data['target']}」 appears twice, use the one on the path.)',
                  'Khi tìm được đường, đếm ô xuất phát là ô thứ 1 rồi trả lời 「${q.data['target']}」 là ô thứ mấy. (Nếu có 2 số 「${q.data['target']}」 thì lấy số nằm trên đường đi.)',
                )
              : _t(
                  lang,
                  'みちが わかったら、とおった じゅんに かずを ならべて、ア・イ・ウ… に かこう。',
                  'Once you find the path, write the numbers in the order you pass them into the boxes.',
                  'Khi tìm được đường, ghi các số theo thứ tự đã đi qua vào các ô.',
                )),
      {0, goalId, for (final c in sn) c[0] * C + c[1]},
      slashed,
    ));
    return stages;
  }

  String _pathAnswerText(LogicQuestion q, String lang) {
    final nums = LogicEngine.pathNumbers(q);
    final route = nums.join('→');
    if (q.data['ask'] == 'order') {
      final t = (q.data['target'] as num).toInt();
      return _t(
        lang,
        'こたえの みちは「$route」だよ。\nスタートを 1ます目として かぞえると、「$t」は ${nums.indexOf(t) + 1}ます目。',
        'The path is 「$route」.\nCounting the start as the 1st cell, 「$t」 is the ${nums.indexOf(t) + 1}th cell.',
        'Đường đi là 「$route」.\nĐếm ô xuất phát là ô thứ 1 thì 「$t」 là ô thứ ${nums.indexOf(t) + 1}.',
      );
    }
    return _t(
      lang,
      'こたえの みちは「$route」だよ。\nまんなかの かずを じゅんに ア・イ・ウ… に いれよう。',
      'The path is 「$route」.\nPut the middle numbers into the boxes in order.',
      'Đường đi là 「$route」.\nĐiền các số ở giữa vào các ô theo thứ tự.',
    );
  }

  Widget _pathAnswerGrid(LogicQuestion q) {
    final g = LogicEngine.grid(q.data['grid']);
    final k = (q.data['cells'] as num).toInt();
    final ps = LogicEngine.findPaths(g, k, limit: 1);
    final C = g[0].length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Center(child: NumberGrid(grid: g, cell: C > 4 ? 40 : 46, shaded: ps.isEmpty ? const {} : {for (final p in ps.first) p[0] * C + p[1]})),
    );
  }

  void _onHint() {
    final rs = context.read<RewardService>();
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(full: true, onSelect: (opt) async {
        if (!opt.reveal) {
          // ますの みち: この もんだいの ますを つかった ヒント
          final cand = [
            for (var i = 0; i < _qs.length; i++)
              if (_qs[i].type == 'path' && !(_isAnswered(i) && _isCorrect(i))) i
          ];
          if (cand.isEmpty) {
            HintTips.show(context, context.read<LocaleService>().lang, 'logic');
            return;
          }
          int? pick = cand.first;
          if (cand.length > 1) {
            pick = await showDialog<int>(
              context: context,
              builder: (ctx) => SimpleDialog(
                title: Text(_t(lang, 'どの もんだいの ヒントを みる？', 'Which question do you want a hint for?', 'Con muốn xem gợi ý câu nào?'),
                    style: const TextStyle(fontSize: 18)),
                children: [
                  for (final i in cand)
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(ctx, i),
                      child: Text('${i + 1}もんめ  ' +
                          (_qs[i].data['ask'] == 'order'
                              ? _t(lang, '「${_qs[i].data['target']}」は なんます目？', 'Which cell is 「${_qs[i].data['target']}」?', '「${_qs[i].data['target']}」 là ô thứ mấy?')
                              : _t(lang, 'みちの かずを いれる', 'Fill in the path numbers', 'Điền các số trên đường đi')),
                          style: const TextStyle(fontSize: 17)),
                    ),
                ],
              ),
            );
          }
          if (pick == null || !mounted) return;
          HintLadder.tipSeen = true;
          final qq = _qs[pick];
          showDialog(
            context: context,
            builder: (_) => _PathHintDialog(lang: lang, grid: LogicEngine.grid(qq.data['grid']), stages: _pathStages(qq, lang)),
          );
          return;
        }
        var qi = -1;
        for (var i = 0; i < _qs.length; i++) {
          if (!_isAnswered(i) || !_isCorrect(i)) {
            qi = i;
            break;
          }
        }
        if (qi < 0) {
          _snack(_t(lang, 'ぜんぶ あっているよ！', 'All correct!', 'Đúng hết rồi!'));
          return;
        }
        final ok = await HintLadder.commit(rs, opt);
        if (!ok || !mounted) return;
        _fillAnswer(qi);
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (ctx) => KidHintDialog(
            lang: lang,
            text: '${_qs[qi].type == 'path' ? _pathAnswerText(_qs[qi], lang) : _hintText(_qs[qi], lang)}\n${_t(lang, '（${qi + 1}もんめの こたえを いれたよ）', '(The answer to question ${qi + 1} is filled in.)', '(Đã điền đáp án câu ${qi + 1}.)')}',
            extra: _qs[qi].type == 'path' ? _pathAnswerGrid(_qs[qi]) : null,
          ),
        );
      }),
    );
  }

  void _onReset() {
    setState(() {
      _sel = List.generate(_qs.length, (_) => <int>{});
      _nums = [for (final q in _qs) List<int?>.filled(_numCount(q), null)];
      _locked.clear();
    });
  }

  Future<void> _enter(int i, int k) async {
    if (_locked.contains(i)) return;
    final ctrl = TextEditingController(text: _nums[i][k] == null ? '' : '${_nums[i][k]}');
    final v = await showDialog<int?>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 3,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          decoration: const InputDecoration(counterText: ''),
          onSubmitted: (s) => Navigator.pop(ctx, int.tryParse(s)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, -1), child: const Text('消す')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text)), child: const Text('OK')),
        ],
      ),
    );
    if (v == null) return;
    setState(() => _nums[i][k] = v == -1 ? null : v);
  }

  void _choose(int i, int k, {required int max}) {
    if (_locked.contains(i)) return;
    setState(() {
      final s = _sel[i];
      if (max == 1) {
        s
          ..clear()
          ..add(k);
      } else if (!s.remove(k)) {
        if (s.length >= max) s.remove(s.first);
        s.add(k);
      }
    });
  }

  // ---------- がめん ----------
  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    final l = widget.lesson;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF5C6BC0),
        title: Text(l.title[lang] ?? '',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [
          ElapsedTimer(lessonId: widget.lesson.id, title: widget.lesson.title, difficulty: widget.lesson.difficulty),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.amber.shade700, borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.star, color: Colors.white, size: 18),
                const SizedBox(width: 4),
                Text('$stars', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ]),
            ),
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                children: [for (var i = 0; i < _qs.length; i++) _question(i, lang)],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          color: Colors.white,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _ToolBtn(icon: Icons.refresh, label: 'リセット', color: Colors.red, onTap: _onReset),
            HintGate(child: _ToolBtn(icon: Icons.lightbulb, label: 'ヒント', color: Colors.amber, onTap: _onHint)),
            ElevatedButton.icon(
              onPressed: _onCheck,
              icon: const Icon(Icons.check_circle, size: 18),
              label: const Text('こたえる', style: TextStyle(fontSize: 14)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3F51B5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _prompt(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(s, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, height: 1.5)),
      );

  Widget _card(int i, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _locked.contains(i) ? Colors.green : Colors.grey.shade300, width: 2),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('(${i + 1})', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          ...children,
        ]),
      );

  Widget _option(int i, int k, Widget fig, {required int max}) {
    final selected = _sel[i].contains(k);
    return GestureDetector(
      onTap: () => _choose(i, k, max: max),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF3E0) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? const Color(0xFFEF6C00) : Colors.grey.shade400, width: selected ? 3 : 1.5),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_kana[k], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          fig,
        ]),
      ),
    );
  }

  Widget _question(int i, String lang) {
    final q = _qs[i];
    switch (q.type) {
      case 'tile':
        return _tileQ(i, q, lang);
      case 'foldcut':
        return _foldQ(i, q, lang);
      case 'cubes1':
      case 'cubes2':
        return _cubesQ(i, q, lang);
      default:
        return _pathQ(i, q, lang);
    }
  }

  Widget _tileQ(int i, LogicQuestion q, String lang) {
    final ps = LogicEngine.pieces2(q.data['pieces']);
    return _card(i, [
      _prompt(_t(
          lang,
          '右の〈かたち〉は 4つ ならべると 16ますの ましかくを つくれます。ア〜ウのうち、4つ ならべても 16ますの ましかくを つくれないのは どれですか。1つ えらびましょう。',
          'The shape on the right makes a 16-cell square when 4 of them are placed together. Which of ア–ウ can NOT make a 16-cell square with 4 pieces? Choose one.',
          'Hình bên phải, xếp 4 cái sẽ thành hình vuông 16 ô. Trong ア–ウ, hình nào xếp 4 cái cũng KHÔNG thành hình vuông 16 ô? Chọn 1.')),
      Center(
        child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, children: [
          Text(_t(lang, '〈かたち〉', '(shape)', '〈hình〉'), style: const TextStyle(fontSize: 13)),
          const CellsFigure(cells: [[0, 0], [0, 1], [0, 2], [0, 3]], cell: 20),
          const Text('➡', style: TextStyle(fontSize: 20)),
          const GridSquare(n: 4, cell: 18),
        ]),
      ),
      const SizedBox(height: 10),
      Wrap(alignment: WrapAlignment.spaceEvenly, spacing: 12, runSpacing: 8, children: [
        for (var k = 0; k < ps.length; k++) _option(i, k, CellsFigure(cells: ps[k], cell: 26), max: 1),
      ]),
    ]);
  }

  Widget _foldQ(int i, LogicQuestion q, String lang) {
    return _card(i, [
      _prompt(_t(
          lang,
          '下のような おりがみを はんぶんにした かみを、てんせんで おりかえします。おった あとに かみが 2まい かさなっていない ところだけを きりおとします。きりおとしてから ひらくと、どのような かたちに なりますか。ア〜エから 1つ えらびましょう。',
          'A paper cut in half is folded back along the dotted line. After folding, cut off only the parts where the paper is not doubled. When you unfold it, what shape is it? Choose one from ア–エ.',
          'Tờ giấy đã cắt đôi được gấp lại theo đường chấm. Sau khi gấp, cắt bỏ phần giấy KHÔNG chồng 2 lớp. Mở ra thì được hình nào? Chọn 1 trong ア–エ.')),
      Center(
        child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, children: [
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_t(lang, '〈はんぶんの かみ〉', '(half sheet)', '〈nửa tờ giấy〉'), style: const TextStyle(fontSize: 12)),
            const FoldDiagram(step: 0),
          ]),
          const Text('➡', style: TextStyle(fontSize: 18)),
          const FoldDiagram(step: 1),
          const Text('➡', style: TextStyle(fontSize: 18)),
          const FoldDiagram(step: 2),
        ]),
      ),
      const SizedBox(height: 8),
      Wrap(alignment: WrapAlignment.spaceEvenly, spacing: 10, runSpacing: 8, children: [
        for (var k = 0; k < _foldOptions.length; k++) _option(i, k, PolyFigure(points: _foldOptions[k], size: 80), max: 1),
      ]),
    ]);
  }

  Widget _cubesQ(int i, LogicQuestion q, String lang) {
    final ps = LogicEngine.pieces3(q.data['pieces']);
    final two = q.type == 'cubes2';
    var prompt = '';
    if (!two) {
      prompt = _t(
          lang,
          'おなじ 大きさの さいころの かたちをした つみ木を はりあわせて、ア〜オの 5つの かたちを つくりました。どの かたちも まえ、うしろ、左、右の どの ほうこうから 見ても おなじ かたちに 見えるように はりあわせて あります。\nまえ、うしろ、左、右だけでなく、上から 見ても おなじ かたちに 見えるものが 2つ あります。その 2つを ア〜オから えらびましょう。',
          'Cube-shaped blocks of the same size are glued together to make five shapes ア–オ. Every shape looks the same from the front, back, left and right.\nTwo of them also look the same from above. Choose those 2.',
          'Các khối lập phương cùng cỡ được dán thành 5 hình ア–オ. Hình nào cũng trông giống nhau khi nhìn từ trước, sau, trái, phải.\nCó 2 hình nhìn từ trên xuống cũng giống như vậy. Hãy chọn 2 hình đó.');
    } else {
      final g = [for (final e in (q.data['given'] as List)) _kana[(e as num).toInt()]];
      prompt = _t(
          lang,
          'ア〜オの 5つの かたちのうち、${g[0]}と ${g[1]}を えらんで はりあわせたら、右のような かたちに なりました。この かたちは、ほかの くみあわせでも つくることが できます。その 2つを ア〜オから えらびましょう。',
          'Gluing ${g[0]} and ${g[1]} of the five shapes ア–オ gives the shape on the right. The same shape can be made with a different pair. Choose that pair.',
          'Dán ${g[0]} và ${g[1]} trong 5 hình ア–オ sẽ được hình bên phải. Hình này cũng có thể ghép từ một cặp khác. Hãy chọn cặp đó.');
    }
    return _card(i, [
      _prompt(prompt),
      if (two)
        Center(child: Padding(padding: const EdgeInsets.only(bottom: 10), child: CubeFigure(cells: LogicEngine.cells3(q.data['target']), unit: 32))),
      Wrap(alignment: WrapAlignment.spaceEvenly, spacing: 8, runSpacing: 8, children: [
        for (var k = 0; k < ps.length; k++) _option(i, k, CubeFigure(cells: ps[k], unit: 24), max: 2),
      ]),
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(_t(lang, '（2つ えらんでね）', '(Choose 2)', '(Chọn 2 hình)'), style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ),
    ]);
  }

  Widget _pathQ(int i, LogicQuestion q, String lang) {
    final g = LogicEngine.grid(q.data['grid']);
    final k = (q.data['cells'] as num).toInt();
    final order = q.data['ask'] == 'order';
    final ex = q.data['example'];
    final cols = g[0].length;
    final labels = _kana;
    final rule = _t(
        lang,
        'いちばん 左上の ますから いちばん 右下の ますまで、たてか よこに 1ますずつ すすんで、みちを つくります。みちの ますに かいてある かずは ぜんぶ ちがう かずに なるようにします。',
        'Make a path from the top-left cell to the bottom-right cell, moving one cell up, down, left or right at a time. All numbers on the path must be different.',
        'Tạo đường đi từ ô trên-trái đến ô dưới-phải, mỗi lần đi 1 ô theo chiều dọc hoặc ngang. Các số trên đường đi phải khác nhau hết.');
    return _card(i, [
      _prompt(rule),
      if (ex is Map)
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(_t(lang, '〈れい〉 7ますぶんの みちを つくる', '(Example) a 7-cell path', '〈Ví dụ〉 đường đi 7 ô'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            children: [
              Builder(builder: (_) {
                final eg = LogicEngine.grid(ex['grid']);
                final path = LogicEngine.grid(ex['path']);
                final ec = eg[0].length;
                return Column(children: [
                  NumberGrid(grid: eg, cell: 34, shaded: {for (final p in path) p[0] * ec + p[1]}),
                  const SizedBox(height: 4),
                  Text(path.map((p) => '${eg[p[0]][p[1]]}').join('→'), style: const TextStyle(fontSize: 14)),
                  Text(_t(lang, 'という みちが できる', 'is a valid path', 'là một đường đi hợp lệ'), style: const TextStyle(fontSize: 12)),
                ]);
              }),
            ],
          ),
        ),
      Center(child: NumberGrid(grid: g, cell: cols > 4 ? 44 : 50)),
      const SizedBox(height: 10),
      if (order) ...[
        _prompt(_t(
            lang,
            '$kますぶんの みちを かんがえます。いちばん 左上の ますを みちの 1ます目とすると、「${q.data['target']}」が かいてある ますは みちの なんます目に とおりますか。',
            'Think of a $k-cell path. If the top-left cell is the 1st cell of the path, which cell of the path is the one with "${q.data['target']}"?',
            'Xét đường đi $k ô. Nếu ô trên-trái là ô thứ 1, thì ô ghi số "${q.data['target']}" là ô thứ mấy của đường đi?')),
        Row(children: [
          _numBox(i, 0),
          const SizedBox(width: 8),
          Text(_t(lang, 'ます目', 'th cell', 'ô thứ'), style: const TextStyle(fontSize: 16)),
        ]),
      ] else ...[
        _prompt(_t(
            lang,
            'すすむ じゅんに すうじを ならべた「${g[0][0]}→${[for (var n = 0; n < k - 2; n++) labels[n]].join('→')}→${g[g.length - 1][cols - 1]}」の ${labels[0]}〜${labels[k - 3]}に あてはまる かずは それぞれ いくつですか。',
            'Write the numbers along the path "${g[0][0]}→${[for (var n = 0; n < k - 2; n++) labels[n]].join('→')}→${g[g.length - 1][cols - 1]}". What number goes in each of ${labels[0]}–${labels[k - 3]}?',
            'Các số theo đường đi "${g[0][0]}→${[for (var n = 0; n < k - 2; n++) labels[n]].join('→')}→${g[g.length - 1][cols - 1]}". Số nào điền vào từng ô ${labels[0]}–${labels[k - 3]}?')),
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, runSpacing: 8, children: [
          Text('${g[0][0]}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          for (var n = 0; n < k - 2; n++) ...[
            const Text('→', style: TextStyle(fontSize: 20)),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text(labels[n], style: const TextStyle(fontSize: 12)),
              _numBox(i, n),
            ]),
          ],
          const Text('→', style: TextStyle(fontSize: 20)),
          Text('${g[g.length - 1][cols - 1]}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ]),
      ],
    ]);
  }

  Widget _numBox(int i, int k) {
    final locked = _locked.contains(i);
    return GestureDetector(
      onTap: () => _enter(i, k),
      child: Container(
        width: 56,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: locked ? const Color(0xFFE3F2FD) : Colors.grey.shade100,
          border: Border.all(color: Colors.black87, width: 2),
        ),
        child: Text(_nums[i][k] == null ? '' : '${_nums[i][k]}',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
      ),
    );
  }
}

class _ToolBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ToolBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 20),
          Text(label, style: TextStyle(fontSize: 10, color: color)),
        ]),
      ),
    );
  }
}


class _PHStage {
  final String text;
  final Set<int> shaded;
  final Set<int> slashed;
  const _PHStage(this.text, this.shaded, this.slashed);
}

// ますの みち ヒント: 1コマずつ つぎへ すすめる (ますの ずつき)
class _PathHintDialog extends StatefulWidget {
  final String lang;
  final List<List<int>> grid;
  final List<_PHStage> stages;
  const _PathHintDialog({required this.lang, required this.grid, required this.stages});

  @override
  State<_PathHintDialog> createState() => _PathHintDialogState();
}

class _PathHintDialogState extends State<_PathHintDialog> {
  int _i = 0;

  String t(String ja, String en, String vi) => widget.lang == 'ja' ? ja : (widget.lang == 'en' ? en : vi);

  @override
  Widget build(BuildContext context) {
    final st = widget.stages[_i];
    final n = widget.stages.length;
    final C = widget.grid[0].length;
    return Dialog(
      backgroundColor: const Color(0xFFFFFDE7),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 660),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('🐻', style: TextStyle(fontSize: 30)),
              const SizedBox(width: 8),
              Text('${t('ヒント', 'Hint', 'Gợi ý')}  ${_i + 1} / $n',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(children: [
                  NumberGrid(grid: widget.grid, cell: C > 4 ? 42 : 50, shaded: st.shaded, slashed: st.slashed),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFFE082), width: 2),
                    ),
                    child: Text(st.text, style: const TextStyle(fontSize: 17, height: 1.6, color: Color(0xFF3E2723))),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _i == 0 ? null : () => setState(() => _i--),
                  child: Text(t('◀ まえ', '◀ Back', '◀ Trước')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _i < n - 1
                    ? ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFB300), foregroundColor: Colors.white),
                        onPressed: () => setState(() => _i++),
                        child: Text(t('つぎの ヒント ▶', 'Next hint ▶', 'Gợi ý tiếp ▶'), style: const TextStyle(fontWeight: FontWeight.bold)),
                      )
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF43A047), foregroundColor: Colors.white),
                        onPressed: () => Navigator.pop(context),
                        child: Text(t('👍 わかった！', '👍 Got it!', '👍 Hiểu rồi!'), style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
