import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../widgets/eq_sym.dart';
import '../widgets/scratch_pad.dart';
import '../models/step9_lesson.dart';
import '../services/hint_tips.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import 'reward_screen.dart';

// おなじ かずを さがそう: しきが 2〜3こ の もんだい (1つ) で、ぜんぶの かたちの かずを こたえる。
class EqGroupScreen extends StatefulWidget {
  final EqGroupLesson lesson;
  const EqGroupScreen({super.key, required this.lesson});

  @override
  State<EqGroupScreen> createState() => _EqGroupScreenState();
}

class _EqGroupScreenState extends State<EqGroupScreen> {
  late List<List<int?>> _ans;
  final Set<int> _locked = {}; // ヒントで うめた もんだい
  int _tries = 0;

  EqGroupLesson get _l => widget.lesson;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _ans = [for (final g in _l.groups) List<int?>.filled(g.vars.length, null)];
  }

  String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  Future<void> _enter(int g, int k) async {
    if (_locked.contains(g)) return;
    final cur = _ans[g][k];
    final ctrl = TextEditingController(text: cur == null ? '' : '$cur');
    final v = await showDialog<int?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          EqSym.rich(_l.groups[g].vars[k], 30),
          const Text(' は？', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ]),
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
    setState(() => _ans[g][k] = v == -1 ? null : v);
  }

  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    if (_ans.any((a) => a.any((x) => x == null))) {
      _snack(_t(lang, 'まだ かいていない ところが あるよ', 'Some boxes are still empty', 'Còn ô chưa điền'));
      return;
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    var ok = true;
    for (var g = 0; g < _l.groups.length; g++) {
      for (var k = 0; k < _l.groups[g].vars.length; k++) {
        if (_ans[g][k] != _l.groups[g].answers[k]) ok = false;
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
    _snack(_t(lang, 'ちがう ところが あるよ。しきに あてはめて たしかめよう', 'Something is wrong. Put your numbers into the equations to check',
        'Có chỗ chưa đúng. Hãy thay số vào các phép tính để kiểm tra nhé'));
  }

  // ---------- ヒント ----------
  Future<int?> _pickGroup(String lang, String title) {
    return showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title, style: const TextStyle(fontSize: 18)),
        children: [
          for (var i = 0; i < _l.groups.length; i++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, i),
              child: Row(children: [
                Text('(${i + 1})  ', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Expanded(
                  child: Wrap(spacing: 10, children: [
                    for (final e in _l.groups[i].eqs) EqSym.rich(e.text, 18),
                  ]),
                ),
              ]),
            ),
        ],
      ),
    );
  }

  void _onHint() {
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(
        full: true,
        animatable: true,
        onSelect: (opt) async {
          final title = opt.reveal
              ? (opt.anim
                  ? _t(lang, 'どの もんだいを うごかして みる？', 'Which problem do you want to watch?', 'Con muốn xem hình động câu nào?')
                  : _t(lang, 'どの もんだいの こたえを みる？', 'Which answer do you want to see?', 'Con muốn xem đáp án câu nào?'))
              : _t(lang, 'どの もんだいの ヒントを みる？', 'Which problem do you want a hint for?', 'Con muốn xem gợi ý câu nào?');
          final g = await _pickGroup(lang, title);
          if (g == null || !mounted) return;
          final grp = _l.groups[g];
          if (!opt.reveal) {
            HintLadder.tipSeen = true;
            showDialog(
              context: context,
              builder: (_) => KidHintDialog(
                lang: lang,
                text: grp.think[lang] ?? grp.think['ja'] ?? '',
                extra: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(10)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final e in grp.eqs) EqSym.rich(e.text, 24),
                  ]),
                ),
                pinned: ScratchPad(lang: lang),
              ),
            );
            return;
          }
          final rs = context.read<RewardService>();
          if (opt.anim) {
            final okAnim = await HintLadder.commit(rs, opt);
            if (!okAnim || !mounted) return;
            showDialog(context: context, builder: (_) => EqTrialDialog(lang: lang, group: grp));
            return;
          }
          final before = HintLadder.penaltyCharged;
          final okc = await HintLadder.commit(rs, opt);
          if (!okc || !mounted) return;
          final lost = HintLadder.lastLost;
          final justCharged = HintLadder.penaltyCharged && !before;
          setState(() {
            for (var k = 0; k < grp.vars.length; k++) {
              _ans[g][k] = grp.answers[k];
            }
            _locked.add(g);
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

  Widget _box(int g, int k) {
    final locked = _locked.contains(g);
    final v = _ans[g][k];
    return GestureDetector(
      onTap: () => _enter(g, k),
      child: Container(
        width: 70,
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: locked ? const Color(0xFFE3F2FD) : Colors.grey.shade100,
          border: Border.all(color: Colors.black87, width: 2),
        ),
        child: Text(v == null ? '' : '$v',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
      ),
    );
  }

  Widget _card(int g) {
    final grp = _l.groups[g];
    final locked = _locked.contains(g);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: locked ? Colors.green : Colors.grey.shade300, width: 2),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        SizedBox(width: 40, child: Text('(${g + 1})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.black26),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final e in grp.eqs)
                Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: EqSym.rich(e.text, 28)),
            ]),
          ),
        ),
        const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('➡', style: TextStyle(fontSize: 24))),
        Expanded(
          flex: 4,
          child: Column(children: [
            for (var k = 0; k < grp.vars.length; k++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  EqSym.rich(grp.vars[k], 30),
                  const SizedBox(width: 6),
                  _box(g, k),
                ]),
              ),
          ]),
        ),
        if (locked) const Icon(Icons.lightbulb, color: Colors.amber),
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
                itemCount: _l.groups.length,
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
