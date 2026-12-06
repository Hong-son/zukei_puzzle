import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../models/step9_lesson.dart';
import '../services/hint_tips.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import 'reward_screen.dart';

// しきを かんせい: かずを □に いれて、こたえが きまった かずに なる しきを つくる。
// 1つの しきの なかでは おなじ かずは 1かいだけ。おなじ しきは 2かい つかえない。
class ShikiGameScreen extends StatefulWidget {
  final ShikiLesson lesson;
  const ShikiGameScreen({super.key, required this.lesson});

  @override
  State<ShikiGameScreen> createState() => _ShikiGameScreenState();
}

class _ShikiGameScreenState extends State<ShikiGameScreen> {
  late List<List<List<int>>> _v; // [pattern][row][slot] (0 = まだ)
  final Set<String> _locked = {}; // 'p:r' ヒントで うめた しき
  int _tries = 0;

  ShikiLesson get _l => widget.lesson;

  @override
  void initState() {
    super.initState();
    _v = [
      for (var p = 0; p < _l.pats.length; p++) [for (var r = 0; r < _l.counts[p]; r++) [0, 0, 0]]
    ];
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  bool _rowFilled(int p, int r) => !_v[p][r].contains(0);

  Future<void> _pick(int p, int r, int s) async {
    if (_locked.contains('$p:$r')) return;
    final n = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(context.read<LocaleService>().lang == 'ja' ? 'どの かずを いれる？' : 'Which number?', style: const TextStyle(fontSize: 18)),
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (final k in _l.nums)
              SizedBox(
                width: 60,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, k),
                  child: Text('$k', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                ),
              ),
            SizedBox(
              width: 60,
              height: 56,
              child: OutlinedButton(onPressed: () => Navigator.pop(ctx, 0), child: const Text('消す')),
            ),
          ]),
        ],
      ),
    );
    if (n == null) return;
    setState(() => _v[p][r][s] = n);
  }

  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    for (var p = 0; p < _v.length; p++) {
      for (var r = 0; r < _v[p].length; r++) {
        if (!_rowFilled(p, r)) {
          _snack(lang == 'ja'
              ? 'まだ かいていない ところが あるよ'
              : lang == 'en'
                  ? 'Some boxes are still empty'
                  : 'Còn ô chưa điền');
          return;
        }
      }
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    var ok = true;
    var dup = false;
    for (var p = 0; p < _v.length; p++) {
      final seen = <String>{};
      for (var r = 0; r < _v[p].length; r++) {
        if (!_l.valid(_l.pats[p], _v[p][r])) ok = false;
        if (!seen.add(_v[p][r].join(','))) {
          ok = false;
          dup = true;
        }
      }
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
    _snack(dup
        ? (lang == 'ja'
            ? 'おなじ しきが あるよ。ちがう しきを つくろう'
            : lang == 'en'
                ? 'There are two equal equations. Make different ones'
                : 'Có hai phép tính giống nhau. Hãy làm phép tính khác nhau nhé')
        : (lang == 'ja'
            ? 'ちがう ところが あるよ。けいさんして たしかめよう'
            : lang == 'en'
                ? 'Something is wrong. Calculate to check'
                : 'Có chỗ chưa đúng. Hãy tính lại để kiểm tra nhé'));
  }

  void _onReset() {
    setState(() {
      for (final p in _v) {
        for (final r in p) {
          for (var s = 0; s < 3; s++) {
            r[s] = 0;
          }
        }
      }
      _locked.clear();
    });
  }

  // ---------- ヒント ----------
  void _onHint() {
    final rs = context.read<RewardService>();
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(onSelect: (opt) async {
        if (!opt.reveal) {
          HintLadder.tipSeen = true;
          _showTip(lang);
          return;
        }
        // まだ できて いない しきを 1つ さがす
        int tp = -1, tr = -1;
        for (var p = 0; p < _v.length && tp < 0; p++) {
          for (var r = 0; r < _v[p].length; r++) {
            if (_locked.contains('$p:$r')) continue;
            final okRow = _rowFilled(p, r) && _l.valid(_l.pats[p], _v[p][r]);
            if (!okRow) {
              tp = p;
              tr = r;
              break;
            }
          }
        }
        if (tp < 0) {
          _snack(lang == 'ja' ? 'ぜんぶ あっているよ！ 「おなじ しき」が ないか たしかめよう' : (lang == 'en' ? 'All correct! Check there are no equal equations.' : 'Đúng hết rồi! Hãy kiểm tra xem có phép tính nào trùng nhau không.'));
          return;
        }
        final ok = await HintLadder.commit(rs, opt);
        if (!ok || !mounted) return;
        final others = <String>{
          for (var r = 0; r < _v[tp].length; r++)
            if (r != tr && _rowFilled(tp, r) && _l.valid(_l.pats[tp], _v[tp][r])) _v[tp][r].join(','),
        };
        final cands = _l.all(_l.pats[tp]).where((f) => !others.contains(f.join(','))).toList();
        if (cands.isEmpty) return;
        setState(() {
          _v[tp][tr] = List<int>.from(cands.first);
          _locked.add('$tp:$tr');
        });
        _snack(lang == 'ja'
            ? 'しきを 1つ うめたよ（⭐-1）。ほかの しきは じぶんで かんがえて みよう！'
            : lang == 'en'
                ? 'One equation was filled in (⭐-1). Try the others yourself!'
                : 'Đã điền sẵn 1 phép tính (⭐-1). Các phép tính còn lại hãy tự nghĩ nhé!');
      }),
    );
  }

  void _showTip(String lang) {
    String t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);
    final ns = _l.nums.join(' ');
    final tg = _l.target;
    final text = t(
        'まず、$ns の うち 3つを えらぶよ。\n'
            'しきは まず ひだりから じゅんばんに けいさんしよう。\n'
            'たとえば 4 ＋ 2 − 1 は、4＋2＝6、6−1＝5 だね。\n'
            '「$tg」に なったら せいかい！ ならびを かえると、ちがう しきが できるよ。\n'
            '1つの しきで おなじ かずは 1かいだけ。おなじ しきを 2かい かかないように きを つけよう！',
        'Choose three of the numbers $ns.\n'
            'Calculate from the left, step by step.\n'
            'For example 4 + 2 − 1: 4+2=6, then 6−1=5.\n'
            'If you get $tg, it is right! Changing the order makes a different equation.\n'
            'Use each number once in one equation, and do not write the same equation twice!',
        'Hãy chọn 3 trong các số $ns.\n'
            'Tính lần lượt từ trái sang phải.\n'
            'Ví dụ 4 + 2 − 1: 4+2=6, rồi 6−1=5.\n'
            'Ra $tg là đúng! Đổi thứ tự sẽ được phép tính khác.\n'
            'Trong một phép tính mỗi số chỉ dùng một lần, và đừng viết hai phép tính giống nhau nhé!');
    showDialog(context: context, builder: (_) => KidHintDialog(lang: lang, text: text));
  }

  // ---------- ひょうじ ----------
  Widget _box(int p, int r, int s) {
    final val = _v[p][r][s];
    final locked = _locked.contains('$p:$r');
    return GestureDetector(
      onTap: () => _pick(p, r, s),
      child: Container(
        width: 46,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: locked ? const Color(0xFFE3F2FD) : Colors.white,
          border: Border.all(color: Colors.black87, width: 2),
        ),
        child: Text(val == 0 ? '' : '$val',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
      ),
    );
  }

  Widget _row(int p, int r) {
    final ops = ShikiLesson.opsOf(_l.pats[p]);
    const op = TextStyle(fontSize: 26, fontWeight: FontWeight.bold);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _box(p, r, 0),
        Text(' ${ops[0]} ', style: op),
        _box(p, r, 1),
        Text(' ${ops[1]} ', style: op),
        _box(p, r, 2),
        Text(' ＝ ${_l.target}', style: op),
        if (_locked.contains('$p:$r')) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.lightbulb, color: Colors.amber, size: 18)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    final l = _l;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        title: Text(l.title[lang] ?? '',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [
          ElapsedTimer(lessonId: l.id, title: l.title, difficulty: l.difficulty),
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
                children: [
                  Text(l.question[lang] ?? '',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black87, width: 2),
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (final n in l.nums)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text('$n', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      lang == 'ja'
                          ? 'れい： ${_l.example[0]}　と　${_l.example[1]} は、ちがう しきだよ'
                          : (lang == 'en'
                              ? 'Example: ${_l.example[0]} and ${_l.example[1]} are different equations'
                              : 'Ví dụ: ${_l.example[0]} và ${_l.example[1]} là hai phép tính khác nhau'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade300, width: 2),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 28,
                      runSpacing: 8,
                      children: [
                        for (var p = 0; p < _v.length; p++)
                          Column(mainAxisSize: MainAxisSize.min, children: [
                            for (var r = 0; r < _l.counts[p]; r++) _row(p, r),
                          ]),
                      ],
                    ),
                  ),
                ],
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
