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

// 【 】の かずを ぜんぶ つかって、ただしい しきを 1つ つくる。
// かずを ぜんぶ 1かいずつ つかう。ひだりから じゅんばんに けいさんして、さいごの こたえに なれば せいかい。
// ＋ と − は タップで きりかえる。
class ShikiFreeScreen extends StatefulWidget {
  final ShikiFreeLesson lesson;
  const ShikiFreeScreen({super.key, required this.lesson});

  @override
  State<ShikiFreeScreen> createState() => _ShikiFreeScreenState();
}

class _ShikiFreeScreenState extends State<ShikiFreeScreen> {
  late List<List<int>> _op; // [もん][こすう] (0 = まだ)
  late List<List<String>> _sign; // [もん][こすう-1]
  late List<int> _res; // [もん]
  final Set<int> _locked = {};
  int _tries = 0;

  ShikiFreeLesson get _l => widget.lesson;

  @override
  void initState() {
    super.initState();
    _op = [for (final s in _l.sets) List<int>.filled(s.length - 1, 0)];
    _sign = [for (final s in _l.sets) List<String>.filled(s.length - 2, '＋')];
    _res = List<int>.filled(_l.sets.length, 0);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  bool _filled(int q) => !_op[q].contains(0) && _res[q] != 0;
  bool _ok(int q) => _filled(q) && _l.valid(q, _op[q], _sign[q], _res[q]);

  Future<int?> _askNumber(int q) {
    return showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(context.read<LocaleService>().lang == 'ja' ? 'どの かずを いれる？' : 'Which number?', style: const TextStyle(fontSize: 18)),
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (final k in _l.sets[q])
              SizedBox(
                width: 64,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, k),
                  child: Text('$k', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
              ),
            SizedBox(
              width: 64,
              height: 56,
              child: OutlinedButton(onPressed: () => Navigator.pop(ctx, 0), child: const Text('消す')),
            ),
          ]),
        ],
      ),
    );
  }

  Future<void> _pickOperand(int q, int i) async {
    if (_locked.contains(q)) return;
    final n = await _askNumber(q);
    if (n == null) return;
    setState(() => _op[q][i] = n);
  }

  Future<void> _pickResult(int q) async {
    if (_locked.contains(q)) return;
    final n = await _askNumber(q);
    if (n == null) return;
    setState(() => _res[q] = n);
  }

  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    for (var q = 0; q < _l.sets.length; q++) {
      if (!_filled(q)) {
        _snack(lang == 'ja'
            ? 'まだ かいていない ところが あるよ'
            : lang == 'en'
                ? 'Some boxes are still empty'
                : 'Còn ô chưa điền');
        return;
      }
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    var ok = true;
    for (var q = 0; q < _l.sets.length; q++) {
      if (!_ok(q)) ok = false;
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
    _snack(lang == 'ja'
        ? 'ちがう ところが あるよ。かずを ぜんぶ つかったか、けいさんが あうか たしかめよう'
        : lang == 'en'
            ? 'Something is wrong. Did you use every number once? Does the calculation match?'
            : 'Có chỗ chưa đúng. Con đã dùng hết các số chưa? Phép tính có khớp không?');
  }

  void _onReset() {
    setState(() {
      for (var q = 0; q < _l.sets.length; q++) {
        _op[q] = List<int>.filled(_l.sets[q].length - 1, 0);
        _sign[q] = List<String>.filled(_l.sets[q].length - 2, '＋');
        _res[q] = 0;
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
        var tq = -1;
        for (var q = 0; q < _l.sets.length; q++) {
          if (!_locked.contains(q) && !_ok(q)) {
            tq = q;
            break;
          }
        }
        if (tq < 0) {
          _snack(lang == 'ja' ? 'ぜんぶ あっているよ！' : (lang == 'en' ? 'All correct!' : 'Đúng hết rồi!'));
          return;
        }
        final ok = await HintLadder.commit(rs, opt);
        if (!ok || !mounted) return;
        final sols = _l.solutions(tq);
        if (sols.isEmpty) return;
        final s = sols.first;
        setState(() {
          _op[tq] = List<int>.from(s.operands);
          _sign[tq] = List<String>.from(s.ops);
          _res[tq] = s.result;
          _locked.add(tq);
        });
        _snack(lang == 'ja'
            ? 'しきを 1つ うめたよ（⭐-1）。ほかの もんは じぶんで かんがえて みよう！'
            : lang == 'en'
                ? 'One equation was filled in (⭐-1). Try the others yourself!'
                : 'Đã điền sẵn 1 phép tính (⭐-1). Các câu còn lại hãy tự nghĩ nhé!');
      }),
    );
  }

  void _showTip(String lang) {
    String t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);
    final text = t(
        '【 】の かずを ぜんぶ つかうよ。ひとつは「こたえ」（＝の あと）に なるよ。\n'
            'れい： 【2・3・4・5】 なら 3＋4−2＝5。 2、3、4 を つかって 5に なったね。\n'
            'まず、どの かずが「こたえ」に なりそうか かんがえよう。たして ちかい かずに なる ところを さがすよ。\n'
            'ひだりから じゅんばんに けいさんして たしかめよう。\n'
            '＋と−の ところを タップすると きりかわるよ。',
        'Use every number in 【 】. One of them becomes the answer (after ＝).\n'
            'Example: 【2・3・4・5】 → 3+4−2=5. Using 2, 3, 4 you get 5.\n'
            'First think which number could be the answer. Look for numbers that add up close to it.\n'
            'Calculate from the left, step by step, to check.\n'
            'Tap ＋/− to switch it.',
        'Hãy dùng hết các số trong 【 】. Một số sẽ là kết quả (sau dấu ＝).\n'
            'Ví dụ: 【2・3・4・5】 → 3+4−2=5. Dùng 2, 3, 4 ra 5.\n'
            'Trước hết hãy nghĩ số nào có thể là kết quả. Tìm các số cộng lại gần bằng nó.\n'
            'Tính lần lượt từ trái sang phải để kiểm tra.\n'
            'Chạm vào ＋/− để đổi dấu.');
    showDialog(context: context, builder: (_) => KidHintDialog(lang: lang, text: text));
  }

  // ---------- ひょうじ ----------
  Widget _box(int q, int value, VoidCallback onTap) {
    final locked = _locked.contains(q);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: locked ? const Color(0xFFE3F2FD) : Colors.white,
          border: Border.all(color: Colors.black87, width: 2),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value == 0 ? '' : '$value',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
        ),
      ),
    );
  }

  Widget _signBtn(int q, int i) {
    return GestureDetector(
      onTap: _locked.contains(q) ? null : () => setState(() => _sign[q][i] = _sign[q][i] == '＋' ? '−' : '＋'),
      child: Container(
        width: 34,
        height: 40,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFEF6C00), width: 2),
        ),
        child: Text(_sign[q][i], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _item(int q) {
    final s = _l.sets[q];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300, width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('(${q + 1})  【${s.join('・')}】', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < _op[q].length; i++) ...[
              if (i > 0) _signBtn(q, i - 1),
              _box(q, _op[q][i], () => _pickOperand(q, i)),
            ],
            const Text(' ＝ ', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            _box(q, _res[q], () => _pickResult(q)),
            if (_locked.contains(q)) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.lightbulb, color: Colors.amber, size: 18)),
          ]),
        ),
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
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      lang == 'ja'
                          ? 'れい： 【2・3・4・5】 → 3 ＋ 4 − 2 ＝ 5　や　3 ＋ 4 − 5 ＝ 2　など'
                          : (lang == 'en'
                              ? 'Example: 【2・3・4・5】 → 3 + 4 − 2 = 5, or 3 + 4 − 5 = 2, etc.'
                              : 'Ví dụ: 【2・3・4・5】 → 3 + 4 − 2 = 5, hoặc 3 + 4 − 5 = 2, v.v.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var q = 0; q < _l.sets.length; q++) _item(q),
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
