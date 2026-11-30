import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../models/calc_lesson.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import 'reward_screen.dart';

// けいさん: □に あてはまる かずを いれる。ちがうときは「ちがう ところが ある」だけ しらせる。
class CalcGameScreen extends StatefulWidget {
  final CalcLesson lesson;
  const CalcGameScreen({super.key, required this.lesson});

  @override
  State<CalcGameScreen> createState() => _CalcGameScreenState();
}

class _CalcGameScreenState extends State<CalcGameScreen> {
  late List<int?> _ans;
  final Set<int> _locked = {}; // ヒントで うめた もん
  int _tries = 0;

  List<CalcItem> get _items => widget.lesson.items;

  @override
  void initState() {
    super.initState();
    _ans = List<int?>.filled(_items.length, null);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  Future<void> _enter(int i) async {
    if (_locked.contains(i)) return;
    final ctrl = TextEditingController(text: _ans[i] == null ? '' : '${_ans[i]}');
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
    setState(() => _ans[i] = v == -1 ? null : v);
  }

  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    if (_ans.any((a) => a == null)) {
      _snack(lang == 'ja'
          ? 'まだ かいていない ところが あるよ'
          : lang == 'en'
              ? 'Some boxes are still empty'
              : 'Còn ô chưa điền');
      return;
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    var ok = true;
    for (var i = 0; i < _items.length; i++) {
      if (_ans[i] != _items[i].answer) ok = false;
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
    _snack(lang == 'ja'
        ? 'ちがう ところが あるよ。もういちど けいさんして みよう'
        : lang == 'en'
            ? 'Something is wrong. Try calculating again'
            : 'Có chỗ chưa đúng. Hãy tính lại nhé');
  }

  // Goi y: dien dung san cau sai dau tien va khoa lai
  void _onHint() {
    final rs = context.read<RewardService>();
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(onSelect: (opt) async {
        var target = -1;
        for (var i = 0; i < _items.length; i++) {
          if (_ans[i] != _items[i].answer) {
            target = i;
            break;
          }
        }
        if (target < 0) {
          _snack(lang == 'ja' ? 'ぜんぶ あっているよ！' : (lang == 'en' ? 'All correct!' : 'Đúng hết rồi!'));
          return;
        }
        final ok = await rs.spendStars(opt.cost);
        if (!ok || !mounted) return;
        setState(() {
          _ans[target] = _items[target].answer;
          _locked.add(target);
        });
      }),
    );
  }

  void _onReset() {
    setState(() {
      _ans = List<int?>.filled(_items.length, null);
      _locked.clear();
    });
  }

  Widget _box(int i) {
    final locked = _locked.contains(i);
    return GestureDetector(
      onTap: () => _enter(i),
      child: Container(
        width: 84,
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: locked ? const Color(0xFFE3F2FD) : Colors.grey.shade100,
          border: Border.all(color: Colors.black87, width: 2),
        ),
        child: Text(_ans[i] == null ? '' : '${_ans[i]}',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
      ),
    );
  }

  static final RegExp _ruby = RegExp(r'([一-鿿々]+)《([^》]+)》');

  // chu co furigana: 漢字《よみ》
  List<InlineSpan> _spans(String s, TextStyle st) {
    final out = <InlineSpan>[];
    var last = 0;
    for (final m in _ruby.allMatches(s)) {
      if (m.start > last) out.add(TextSpan(text: s.substring(last, m.start)));
      out.add(WidgetSpan(
        alignment: PlaceholderAlignment.bottom,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(m.group(2)!, style: TextStyle(fontSize: (st.fontSize ?? 20) * 0.45, height: 1.0, color: Colors.black54)),
          Text(m.group(1)!, style: st),
        ]),
      ));
      last = m.end;
    }
    if (last < s.length) out.add(TextSpan(text: s.substring(last)));
    return out;
  }

  Widget _row(int i) {
    final parts = _items[i].text.split('□');
    final long = _items[i].text.length > 16;
    final st = TextStyle(
        fontSize: long ? 20 : 30, fontWeight: FontWeight.w600, letterSpacing: long ? 0 : 2, color: Colors.black87, height: long ? 1.9 : 1.2);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _locked.contains(i) ? Colors.green : Colors.grey.shade300, width: 2),
      ),
      child: Row(children: [
        SizedBox(width: 46, child: Text('(${i + 1})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        Expanded(
          child: Text.rich(
            TextSpan(style: st, children: [
              ..._spans(parts.first, st),
              WidgetSpan(alignment: PlaceholderAlignment.middle, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: _box(i))),
              if (parts.length > 1) ..._spans(parts.last, st),
            ]),
          ),
        ),
        if (_locked.contains(i)) const Icon(Icons.lightbulb, color: Colors.amber),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    final l = widget.lesson;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Text(l.question[lang] ?? '',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                itemCount: _items.length,
                itemBuilder: (context, i) => _row(i),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          color: Colors.white,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _ToolBtn(icon: Icons.refresh, label: 'リセット', color: Colors.red, onTap: _onReset),
            _ToolBtn(icon: Icons.lightbulb, label: 'ヒント', color: Colors.amber, onTap: _onHint),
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
