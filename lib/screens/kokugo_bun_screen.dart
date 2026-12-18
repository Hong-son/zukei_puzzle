import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../models/kokugo_lesson.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import '../services/kokugo_engine.dart';
import '../widgets/hint_dialog.dart';
import '../services/hint_tips.dart';
import '../services/kokugo_hints_gen.dart';
import 'reward_screen.dart';

// ことばを つかって ぶんを つくろう: 【 】の 2つの ことばを つかって、
// 「ことばの カード」を じゅんばんに おして ぶんを つくる (かく・うつ ひつようは ない)。
// カードは ただしい ぶんの かたまり + ぶんに ならない カード 2まい。
// ちがう ときは「ちがう ところが ある」だけ しらせる (どの ぶんかは 番号で しめす)。
class KokugoBunScreen extends StatefulWidget {
  final KokugoLesson lesson;
  const KokugoBunScreen({super.key, required this.lesson});

  @override
  State<KokugoBunScreen> createState() => _KokugoBunScreenState();
}

class _KokugoBunScreenState extends State<KokugoBunScreen> {
  late List<List<String>> _chips; // もんだいごとの カード (ならびかえずみ)
  late List<List<int>> _placed; // おした カードの ばんごう (おした じゅん)
  late List<bool> _locked; // ただしい ぶんは ロック (○)
  int _tries = 0;

  List<KokugoItem> get _items => widget.lesson.items;

  String _text(int i) => _placed[i].map((k) => _chips[i][k]).join();
  bool _isCorrect(int i) => KokugoEngine.bunCorrect(_items[i], _text(i));

  @override
  void initState() {
    super.initState();
    _chips = [for (final it in _items) KokugoEngine.bunChips(it)];
    _placed = List.generate(_items.length, (_) => <int>[]);
    _locked = List<bool>.filled(_items.length, false);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 5),
    ));
  }

  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    for (var i = 0; i < _items.length; i++) {
      if (!_locked[i] && _placed[i].isEmpty) {
        _snack(lang == 'ja'
            ? 'まだ ぶんを つくっていない ところが あるよ'
            : lang == 'en'
                ? 'Some sentences are not made yet'
                : 'Còn câu chưa ghép');
        return;
      }
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    final bad = <String>[];
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        if (_locked[i]) continue;
        if (_isCorrect(i)) {
          _locked[i] = true;
        } else {
          bad.add(_items[i].label);
        }
      }
    });
    if (bad.isEmpty) {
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
    _snack(KokugoEngine.withWrong(KokugoEngine.wrongMessage('bunsaku', lang), bad, lang));
  }

  // ヒント: じゆうな ヒント (ことばの いみ・ならべかた) / こたえを 1まい ずつ みる
  void _onHint() {
    final rs = context.read<RewardService>();
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(onSelect: (opt) async {
        if (!opt.reveal) {
          if (!KokugoHintGen.show(context, lang, widget.lesson, skip: {for (var i = 0; i < _items.length; i++) if (_locked[i]) i})) {
            HintTips.show(context, lang, 'bun');
          }
          return;
        }
        var target = -1;
        for (var i = 0; i < _items.length; i++) {
          if (!_locked[i]) {
            target = i;
            break;
          }
        }
        if (target < 0) return;
        final ok = await HintLadder.commit(rs, opt);
        if (!ok || !mounted) return;
        final order = KokugoEngine.bunOrder(_items[target]);
        final chips = _chips[target];
        // いま おいてある カードの うち、ただしい じゅんに ならんでいる ぶぶんだけ のこし、つぎの 1まいを たす
        final keep = <int>[];
        for (var k = 0; k < _placed[target].length && k < order.length; k++) {
          final idx = _placed[target][k];
          if (chips[idx] != order[k]) break;
          keep.add(idx);
        }
        if (keep.length < order.length) {
          final want = order[keep.length];
          final next = List<int>.generate(chips.length, (j) => j).firstWhere(
              (j) => chips[j] == want && !keep.contains(j),
              orElse: () => -1);
          if (next >= 0) keep.add(next);
        }
        setState(() => _placed[target] = keep);
      }),
    );
  }

  void _onReset() {
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        if (!_locked[i]) _placed[i] = <int>[];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    final l = widget.lesson;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E88E5),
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
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                itemCount: _items.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(l.question[lang] ?? '',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    );
                  }
                  return _item(i - 1, lang);
                },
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
              label: const Text('こたえあわせ', style: TextStyle(fontSize: 14)),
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

  Widget _item(int i, String lang) {
    final it = _items[i];
    final words = [for (final p in it.parts) if (!p.blank) p.text];
    final locked = _locked[i];
    final used = _placed[i].toSet();
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: locked ? const Color(0xFFE8F5E9) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: locked ? Colors.green : Colors.grey.shade300, width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(it.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(
            child: Text('【${words.join('・')}】',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
          ),
          if (!locked)
            IconButton(
              tooltip: 'もどす',
              icon: const Icon(Icons.undo),
              onPressed: _placed[i].isEmpty ? null : () => setState(() => _placed[i].removeLast()),
            ),
          if (!locked)
            IconButton(
              tooltip: 'けす',
              icon: const Icon(Icons.delete_outline),
              onPressed: _placed[i].isEmpty ? null : () => setState(() => _placed[i] = <int>[]),
            ),
        ]),
        const SizedBox(height: 6),
        // ---- つくった ぶん ----
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 70),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: locked ? const Color(0xFFF1F8E9) : const Color(0xFFFFFDE7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black87, width: 2),
          ),
          child: _placed[i].isEmpty
              ? Text(
                  lang == 'ja'
                      ? 'したの カードを おして、ここに ぶんを つくろう'
                      : lang == 'en'
                          ? 'Tap the cards below to build your sentence here'
                          : 'Chạm các thẻ bên dưới để ghép câu ở đây',
                  style: const TextStyle(fontSize: 14, color: Colors.black45))
              : Wrap(spacing: 4, runSpacing: 6, children: [
                  for (final k in _placed[i])
                    GestureDetector(
                      onTap: locked ? null : () => setState(() => _placed[i].remove(k)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: locked ? const Color(0xFFC8E6C9) : const Color(0xFFBBDEFB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: locked ? Colors.green : Colors.blue, width: 1.5),
                        ),
                        child: Text(_chips[i][k], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                      ),
                    ),
                ]),
        ),
        if (!locked) ...[
          const SizedBox(height: 10),
          Text(
              lang == 'ja'
                  ? 'ことばの カード（ぶんに ならない カードも まざって いるよ）'
                  : lang == 'en'
                      ? 'Word cards (some cards do not belong in the sentence)'
                      : 'Các thẻ từ (có thẻ không thuộc câu này)',
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var k = 0; k < _chips[i].length; k++)
              Opacity(
                opacity: used.contains(k) ? 0.25 : 1,
                child: GestureDetector(
                  onTap: used.contains(k) ? null : () => setState(() => _placed[i].add(k)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.indigo.shade300, width: 2),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 2))],
                    ),
                    child: Text(_chips[i][k], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
          ]),
        ],
        if (locked)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text('○', style: TextStyle(fontSize: 22, color: Colors.green, fontWeight: FontWeight.bold)),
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
