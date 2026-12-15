import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../widgets/magic_hint_anim.dart';
import '../models/step10_lesson.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import '../services/hint_tips.dart';
import 'reward_screen.dart';

// 小1後期10 の「かずを ますに かく」 もんだい:
//   かずの へんしん (やじるし) / まほうじん / ひっさんを かんせいさせよう
// ちがう ときは「ちがう ところが ある」だけ しらせる。ヒントは もんだいごとに 中身が かわる。
class FillPuzzleScreen extends StatefulWidget {
  final FillLesson lesson;
  const FillPuzzleScreen({super.key, required this.lesson});

  @override
  State<FillPuzzleScreen> createState() => _FillPuzzleScreenState();
}

class _FillPuzzleScreenState extends State<FillPuzzleScreen> {
  late List<List<int?>> _v;
  final Set<int> _locked = {}; // ヒントで こたえを みた もんだい
  int _tries = 0;

  FillLesson get _l => widget.lesson;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _v = [for (final p in _l.puzzles) List<int?>.from(p.given)];
  }

  String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  // ---------- にゅうりょく ----------
  Future<void> _enter(int pi, int si) async {
    if (_locked.contains(pi)) return;
    final p = _l.puzzles[pi];
    if (p.given[si] != null) return;
    final maxV = p.kind == 'hissan' ? 9 : 15;
    final lang = context.read<LocaleService>().lang;
    final n = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(_t(lang, 'いくつ？', 'Which number?', 'Số nào?'), style: const TextStyle(fontSize: 18)),
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
            for (var k = 0; k <= maxV; k++)
              SizedBox(
                width: 56,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, k),
                  child: Text('$k', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
              ),
            SizedBox(
              width: 56,
              height: 52,
              child: OutlinedButton(onPressed: () => Navigator.pop(ctx, -1), child: const Text('消す')),
            ),
          ]),
        ],
      ),
    );
    if (n == null) return;
    setState(() => _v[pi][si] = n == -1 ? null : n);
  }

  // ---------- こたえあわせ ----------
  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    if (_v.any((r) => r.any((x) => x == null))) {
      _snack(_t(lang, 'まだ かいていない ところが あるよ', 'Some boxes are still empty', 'Còn ô chưa điền'));
      return;
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    var ok = true;
    for (var i = 0; i < _l.puzzles.length; i++) {
      if (!_l.puzzles[i].valid(_v[i])) ok = false;
    }
    if (ok) {
      final stars = RewardService.calcStars(_tries);
      final rs = context.read<RewardService>();
      final ps = context.read<ProgressService>();
      await rs.addReward(stars);
      await ps.markCompleted(_l.id);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => RewardScreen(tries: _tries, starsEarned: stars)),
      );
      return;
    }
    _snack(_t(lang, 'ちがう ところが あるよ。もういちど たしかめよう', 'Something is wrong. Check again', 'Có chỗ chưa đúng. Hãy kiểm tra lại nhé'));
  }

  // ---------- ヒント ----------
  int get _ruleCount => _l.puzzles.where((p) => p.ruleArrow != null).length;

  String _label(int i) {
    final p = _l.puzzles[i];
    if (p.kind == 'henshin') {
      if (p.ruleArrow != null) return 'ひょう ${const ['①', '②', '③'][i < 3 ? i : 2]}';
      return '(${i - _ruleCount + 1})';
    }
    return '(${i + 1})';
  }

  Future<int?> _pickPuzzle(String title) async {
    if (_l.puzzles.length == 1) return 0;
    return showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title, style: const TextStyle(fontSize: 18)),
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _l.puzzles.length; i++)
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, i),
                  child: Text(_label(i), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
          ]),
        ],
      ),
    );
  }

  Widget _legend(String lang) {
    Widget one(String a) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            CustomPaint(size: const Size(70, 26), painter: _ArrowPainter(a)),
            const SizedBox(width: 10),
            Text(FillPuzzle.arrowSign(a), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ]),
        );
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_t(lang, 'やじるしの きまり', 'Arrow rules', 'Quy tắc mũi tên'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        one('A'),
        one('B'),
        one('C'),
      ]),
    );
  }

  void _showFreeHint(int pi, String lang) {
    final p = _l.puzzles[pi];
    HintLadder.tipSeen = true;
    final h = p.kind == 'henshin' ? p.henshinHint() : (p.hint ?? const {'ja': ''});
    showDialog(
      context: context,
      builder: (_) => KidHintDialog(
        lang: lang,
        text: h[lang] ?? h['ja'] ?? '',
        extra: (p.kind == 'henshin' && p.ruleArrow == null)
            ? _legend(lang)
            : (p.kind == 'magic' && p.steps != null)
                ? MagicHintAnim(lang: lang, given: p.given, steps: p.steps!)
                : null,
      ),
    );
  }

  void _onHint() {
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(
        full: true,
        animatable: false,
        onSelect: (opt) async {
          final title = opt.reveal
              ? _t(lang, 'どの もんだいの こたえを みる？', 'Which answer do you want to see?', 'Con muốn xem đáp án câu nào?')
              : _t(lang, 'どの もんだいの ヒントを みる？', 'Which problem do you want a hint for?', 'Con muốn xem gợi ý câu nào?');
          final pi = await _pickPuzzle(title);
          if (pi == null || !mounted) return;
          if (!opt.reveal) {
            _showFreeHint(pi, lang);
            return;
          }
          final rs = context.read<RewardService>();
          final before = HintLadder.penaltyCharged;
          final okc = await HintLadder.commit(rs, opt);
          if (!okc || !mounted) return;
          final lost = HintLadder.lastLost;
          final justCharged = HintLadder.penaltyCharged && !before;
          setState(() {
            _v[pi] = List<int?>.from(_l.puzzles[pi].solution);
            _locked.add(pi);
          });
          _snack(HintLadder.penaltyCharged && !justCharged
              ? _t(lang, 'こたえを みたので、この レッスンの ごほうびは ないよ。', 'No reward for this lesson.', 'Bài này không có thưởng.')
              : justCharged
                  ? _t(
                      lang,
                      'ためす まえに こたえを みたので ⭐が $lost へったよ。この レッスンの ごほうびも ないよ。つぎは まず じぶんで やってみよう！',
                      'You saw the answer before trying, so you lost $lost ⭐ and get no reward. Try on your own first next time!',
                      'Con xem đáp án trước khi thử nên bị trừ $lost ⭐ và không có thưởng. Lần sau hãy tự thử trước nhé!')
                  : _t(
                      lang,
                      'こたえを みたので、この レッスンの ごほうびは ないよ。でも がんばったね。つぎは じぶんで ちょうせん しよう！',
                      'You saw the answer, so there is no reward for this lesson, but you worked hard. Next time, try on your own!',
                      'Con đã xem đáp án nên bài này không có thưởng, nhưng con đã cố gắng. Lần sau hãy tự thử nhé!'));
        },
      ),
    );
  }

  // ---------- ひょうじ ----------
  Widget _box(int pi, int si, {double w = 60, double h = 50}) {
    final p = _l.puzzles[pi];
    final g = p.given[si];
    final locked = _locked.contains(pi);
    final v = _v[pi][si];
    if (g != null) {
      return Container(
        width: w,
        height: h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFEEEEEE),
          border: Border.all(color: Colors.black54, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text('$g', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      );
    }
    return GestureDetector(
      onTap: () => _enter(pi, si),
      child: Container(
        width: w,
        height: h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: locked ? const Color(0xFFE3F2FD) : Colors.white,
          border: Border.all(color: Colors.black87, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(v == null ? '' : '$v',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
      ),
    );
  }

  Widget _henshin(int pi) {
    final p = _l.puzzles[pi];
    var idx = 0;
    final rows = <Widget>[];
    for (var r = 0; r < p.rowLen.length; r++) {
      final n = p.rowLen[r];
      final ar = p.arrows[r];
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < n; i++) ...[
            _box(pi, idx + i, w: 52, h: 46),
            if (i < n - 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: CustomPaint(size: const Size(58, 26), painter: _ArrowPainter(ar[i])),
              ),
          ],
        ]),
      ));
      idx += n;
    }
    return Column(children: rows);
  }

  Widget _magic(int pi) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      for (var r = 0; r < 3; r++)
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (var c = 0; c < 3; c++)
            Padding(padding: const EdgeInsets.all(2), child: _box(pi, r * 3 + c, w: 62, h: 58)),
        ]),
    ]);
  }

  Widget _hissan(int pi) {
    final p = _l.puzzles[pi];
    final usedList = <int>[for (final x in _v[pi]) if (x != null) x];
    // ぜんぶの かずを つかって いるか ひょうじ (つかった かずは グレー)
    final chips = <Widget>[];
    for (final d in p.digits) {
      final isUsed = usedList.remove(d);
      chips.add(Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isUsed ? Colors.grey.shade300 : Colors.amber.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isUsed ? Colors.grey : Colors.amber.shade800),
        ),
        child: Text('$d',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: isUsed ? Colors.black38 : Colors.black87,
                decoration: isUsed ? TextDecoration.lineThrough : TextDecoration.none)),
      ));
    }
    Widget cell(int i) => Padding(padding: const EdgeInsets.all(2), child: _box(pi, i, w: 52, h: 50));
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Wrap(spacing: 4, runSpacing: 4, alignment: WrapAlignment.center, children: [
        const Text('【', style: TextStyle(fontSize: 20)),
        ...chips,
        const Text('】', style: TextStyle(fontSize: 20)),
      ]),
      const SizedBox(height: 8),
      Row(mainAxisSize: MainAxisSize.min, children: [const SizedBox(width: 30), cell(0), cell(1)]),
      Row(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: 30, child: Text(p.op == '+' ? '＋' : '−', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
        cell(2),
        cell(3),
      ]),
      Container(width: 140, height: 3, margin: const EdgeInsets.symmetric(vertical: 3), color: Colors.black87),
      Row(mainAxisSize: MainAxisSize.min, children: [const SizedBox(width: 30), cell(4), cell(5)]),
    ]);
  }

  Widget _card(int pi) {
    final p = _l.puzzles[pi];
    final locked = _locked.contains(pi);
    final body = p.kind == 'henshin' ? _henshin(pi) : (p.kind == 'magic' ? _magic(pi) : _hissan(pi));
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: locked ? Colors.green : Colors.grey.shade300, width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(_label(pi), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Spacer(),
          if (locked) const Icon(Icons.lightbulb, color: Colors.amber),
        ]),
        const SizedBox(height: 4),
        Center(child: body),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        title: Text(_l.title[lang] ?? '',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [
          ElapsedTimer(lessonId: _l.id, title: _l.title, difficulty: _l.difficulty),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Text(_l.question[lang] ?? '',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                itemCount: _l.puzzles.length,
                itemBuilder: (context, i) => _card(i),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          color: Colors.white,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _ToolBtn(
                icon: Icons.refresh,
                label: 'リセット',
                color: Colors.red,
                onTap: () => setState(() {
                      _reset();
                      _locked.clear();
                    })),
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
}

// やじるし: A = さきが とがった ぼう (＋3) / B = ほそく なる さんかく (−2) / C = あたまの ついた やじるし (−3)
class _ArrowPainter extends CustomPainter {
  final String kind;
  const _ArrowPainter(this.kind);

  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = const Color(0xFF424242)
      ..style = PaintingStyle.fill;
    final w = s.width;
    final h = s.height;
    final path = Path();
    switch (kind) {
      case 'A':
        path
          ..moveTo(0, h * 0.18)
          ..lineTo(w - h * 0.5, h * 0.18)
          ..lineTo(w, h * 0.5)
          ..lineTo(w - h * 0.5, h * 0.82)
          ..lineTo(0, h * 0.82)
          ..close();
        break;
      case 'B':
        path
          ..moveTo(0, h * 0.1)
          ..lineTo(w, h * 0.5)
          ..lineTo(0, h * 0.9)
          ..close();
        break;
      default:
        path
          ..moveTo(0, h * 0.3)
          ..lineTo(w * 0.68, h * 0.3)
          ..lineTo(w * 0.68, 0)
          ..lineTo(w, h * 0.5)
          ..lineTo(w * 0.68, h)
          ..lineTo(w * 0.68, h * 0.7)
          ..lineTo(0, h * 0.7)
          ..close();
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter old) => old.kind != kind;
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
            color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10), border: Border.all(color: color)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 20),
          Text(label, style: TextStyle(fontSize: 10, color: color)),
        ]),
      ),
    );
  }
}
