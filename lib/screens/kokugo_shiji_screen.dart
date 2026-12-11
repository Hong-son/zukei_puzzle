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
import '../widgets/word_comic.dart';
import '../services/word_help.dart';
import '../services/kokugo_hints9.dart';
import '../widgets/word_scene.dart';
import 'reward_screen.dart';

// (+ 'erabu': あう ことばを えらぼう -- cung la chon 1 trong 3, nhung chon bang ア・イ・ウ va co nut 📖 giai thich tu)
// こそあど ことば: ──せんの ことば(これ・それ・そこ…)が さす ものを 3つから えらんで ○を つける。
// Cau hoi: cac doan thuong (doan gach chan la tu chi thi); lua chon o extra['opts']; dap an o reads.first cua doan blank.
class KokugoShijiScreen extends StatefulWidget {
  final KokugoLesson lesson;
  const KokugoShijiScreen({super.key, required this.lesson});

  @override
  State<KokugoShijiScreen> createState() => _KokugoShijiScreenState();
}

class _KokugoShijiScreenState extends State<KokugoShijiScreen> {
  late List<int> _sel; // luu chi so lua chon da danh ○ (-1 = chua chon)
  late List<Set<int>> _gone; // cac lua chon da bi loai boi goi y
  int _tries = 0;

  List<KokugoItem> get _items => widget.lesson.items;
  bool get _erabu => widget.lesson.kind == 'erabu';

  List<String> _opts(int i) => [for (final o in (_items[i].extra['opts'] as List? ?? const [])) o as String];
  String _answer(int i) => _items[i].firstBlank.reads.first;

  @override
  void initState() {
    super.initState();
    _sel = List<int>.filled(_items.length, -1);
    _gone = List.generate(_items.length, (_) => <int>{});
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
    if (_sel.any((v) => v < 0)) {
      _snack(lang == 'ja'
          ? 'まだ ○を つけていない ところが あるよ'
          : lang == 'en'
              ? 'Some questions have no ○ yet'
              : 'Còn câu chưa đánh ○');
      return;
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    final bad = <String>[];
    for (var i = 0; i < _items.length; i++) {
      if (_opts(i)[_sel[i]] != _answer(i)) bad.add(_items[i].label);
    }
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
    _snack(KokugoEngine.withWrong(KokugoEngine.wrongMessage(_erabu ? 'erabu' : 'shiji', lang), bad, lang));
  }

  String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  // 小1後期9の「ことばの いみ」「どちらにも つながる 文」: その もんだい せんようの ヒント
  bool get _custom => S9Hint.has(widget.lesson.id);

  String _sentence(int i) => _items[i].parts.where((p) => !p.blank).map((p) => p.text).join().trim();

  Future<int?> _pickQuestion(String lang, String title) {
    return showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title, style: const TextStyle(fontSize: 18)),
        children: [
          for (var i = 0; i < _items.length; i++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, i),
              child: Text(
                '${_items[i].label}  ${S9Hint.of(widget.lesson.id, i)?.pickLabel ?? _sentence(i)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sentenceBox(int i) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(10)),
        child: Text('${_items[i].label}  ${_sentence(i)}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, height: 1.5)),
      );

  Future<void> _customHint(HintOption opt, String lang, RewardService rs) async {
    final id = widget.lesson.id;
    if (!opt.reveal) {
      final i = await _pickQuestion(lang, _t(lang, 'どの もんだいの ヒントを みる？', 'Which question do you want a hint for?', 'Con muốn xem gợi ý câu nào?'));
      if (i == null || !mounted) return;
      final h = S9Hint.of(id, i);
      HintLadder.tipSeen = true;
      showDialog(
        context: context,
        builder: (_) => KidHintDialog(lang: lang, text: h?.think[lang] ?? h?.think['ja'] ?? '', extra: _sentenceBox(i)),
      );
      return;
    }
    if (opt.anim) {
      final i = await _pickQuestion(lang, _t(lang, 'どの もんだいを うごかして みる？', 'Which question do you want to watch?', 'Con muốn xem hình động câu nào?'));
      if (i == null || !mounted) return;
      final h = S9Hint.of(id, i);
      if (h == null) return;
      final okAnim = await HintLadder.commit(rs, opt);
      if (!okAnim || !mounted) return;
      if (h.scene != null) {
        showDialog(context: context, builder: (_) => WordSceneDialog(lang: lang, word: h.word, sceneKey: h.scene!));
      } else {
        showDialog(context: context, builder: (_) => TsunagiTestDialog(lang: lang, tails: h.tails, tests: h.tests));
      }
      return;
    }
    // いちぶ みる: まだ できて いない もんだいの まちがいの こたえを 1つ けす
    var target = -1;
    for (var i = 0; i < _items.length; i++) {
      if (_sel[i] < 0 || _opts(i)[_sel[i]] != _answer(i)) {
        target = i;
        break;
      }
    }
    if (target < 0) {
      _snack(_t(lang, 'ぜんぶ あっているよ！', 'All correct!', 'Đúng hết rồi!'));
      return;
    }
    final ok = await HintLadder.commit(rs, opt);
    if (!ok || !mounted) return;
    final o = _opts(target);
    final wrongs = [for (var k = 0; k < o.length; k++) if (o[k] != _answer(target) && !_gone[target].contains(k)) k];
    int? crossed;
    setState(() {
      if (wrongs.length > 1 || (wrongs.isNotEmpty && _sel[target] == wrongs.first)) {
        crossed = wrongs.first;
        _gone[target].add(wrongs.first);
        if (_sel[target] == wrongs.first) _sel[target] = -1;
      }
    });
    if (!mounted) return;
    final h = S9Hint.of(id, target);
    final lines = <String>[h?.think[lang] ?? h?.think['ja'] ?? ''];
    if (crossed != null && h != null) {
      for (final tt in h.tests) {
        if (tt.opt == o[crossed!]) {
          lines.add('「${tt.opt}」 → ${tt.why[lang] ?? tt.why['ja'] ?? ''}');
        }
      }
    }
    lines.add(_t(lang, '（まちがいの こたえを 1つ けしたよ）', '(One wrong choice has been crossed out.)', '(Một đáp án sai đã bị gạch bỏ.)'));
    showDialog(
      context: context,
      builder: (_) => KidHintDialog(lang: lang, text: lines.join('\n'), extra: _sentenceBox(target)),
    );
  }

  // Goi y: loai bo 1 lua chon sai cua cau dau tien chua dung + chi cach tim
  void _onHint() {
    final rs = context.read<RewardService>();
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(animatable: _custom, onSelect: (opt) async {
        if (_custom) {
          await _customHint(opt, lang, rs);
          return;
        }
        if (!opt.reveal) {
          if (!KokugoHintGen.show(context, lang, widget.lesson, skip: {for (var i = 0; i < widget.lesson.items.length; i++) if (_sel[i] >= 0 && _opts(i)[_sel[i]] == _answer(i)) i})) {
            HintTips.show(context, lang, 'shiji');
          }
          return;
        }
        var target = -1;
        for (var i = 0; i < _items.length; i++) {
          if (_sel[i] < 0 || _opts(i)[_sel[i]] != _answer(i)) {
            target = i;
            break;
          }
        }
        if (target < 0) {
          _snack(lang == 'ja' ? 'ぜんぶ あっているよ！' : (lang == 'en' ? 'All correct!' : 'Đúng hết rồi!'));
          return;
        }
        final ok = await HintLadder.commit(rs, opt);
        if (!ok || !mounted) return;
        final o = _opts(target);
        final wrongs = [for (var k = 0; k < o.length; k++) if (o[k] != _answer(target) && !_gone[target].contains(k)) k];
        setState(() {
          if (wrongs.length > 1 || (wrongs.isNotEmpty && _sel[target] == wrongs.first)) {
            _gone[target].add(wrongs.first);
            if (_sel[target] == wrongs.first) _sel[target] = -1;
          }
        });
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (ctx) => KidHintDialog(lang: lang, text: _erabu
                  ? (lang == 'ja'
                      ? '（　）に ことばを いれて、文を ぜんぶ よんでみよう。いみが とおる ことばが せいかい！\n「いみ」ボタンで ことばの いみも しらべられるよ。\n（まちがいの こたえを 1つ けしたよ）'
                      : lang == 'en'
                          ? 'Put each word into the blank and read the whole sentence. The one that makes sense is correct!\nThe 「いみ」 button explains each word.\n(One wrong choice has been crossed out.)'
                          : 'Hãy đặt từng từ vào chỗ trống và đọc cả câu. Từ nào làm câu có nghĩa là đúng!\nNút 「いみ」 giải thích nghĩa từng từ.\n(Một đáp án sai đã bị gạch bỏ.)')
                  : lang == 'ja'
                  ? '「これ・それ・あれ・どれ」や「ここ・そこ」は、すこし まえに でてきた ことばを さしているよ。\n「それ」の ところに、えらんだ ことばを いれて よんでみよう。いみが とおれば せいかい！\n（まちがいの こたえを 1つ けしたよ）'
                  : lang == 'en'
                      ? 'Words like これ/それ/あれ and ここ/そこ point to something mentioned just before.\nPut your choice in place of the underlined word and read it. If it makes sense, it is right!\n(One wrong choice has been crossed out.)'
                      : 'Các từ như これ・それ・あれ, ここ・そこ chỉ vào thứ vừa được nhắc ở trước đó.\nHãy thay từ gạch chân bằng đáp án em chọn rồi đọc lại. Nếu câu có nghĩa là đúng!\n(Một đáp án sai đã bị gạch bỏ.)'),
        );
      }),
    );
  }

  void _onReset() {
    setState(() {
      _sel = List<int>.filled(_items.length, -1);
      for (final g in _gone) {
        g.clear();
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
        backgroundColor: const Color(0xFFEF6C00),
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
                  return _item(i - 1);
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
            if (_erabu && _items.first.extra['noHelp'] != true)
              _ToolBtn(
                  icon: Icons.menu_book,
                  label: 'いみ',
                  color: Colors.teal,
                  onTap: () => showWordHelpDialog(
                      context,
                      [for (var i = 0; i < _items.length; i++) for (final w in _opts(i)) HelpEntry(w)],
                      context.read<LocaleService>().lang)),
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

  Widget _item(int i) {
    final it = _items[i];
    final opts = _opts(i);
    final circ = _erabu ? const ['ア', 'イ', 'ウ', 'エ', 'オ', 'カ'] : const ['①', '②', '③', '④', '⑤', '⑥'];
    final spans = <InlineSpan>[];
    for (final p in it.parts) {
      if (p.blank) continue;
      spans.add(TextSpan(
        text: p.text,
        style: p.underline
            ? const TextStyle(
                decoration: TextDecoration.underline,
                decorationThickness: 3,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD84315))
            : null,
      ));
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300, width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 44, child: Text(it.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          Expanded(
            child: Text.rich(TextSpan(style: const TextStyle(fontSize: 21, height: 1.6, color: Colors.black87), children: spans)),
          ),
        ]),
        const SizedBox(height: 8),
        for (var k = 0; k < opts.length; k++) _option(i, k, circ[k < circ.length ? k : circ.length - 1], opts[k]),
      ]),
    );
  }

  Widget _option(int i, int k, String no, String text) {
    final gone = _gone[i].contains(k);
    final on = _sel[i] == k;
    return GestureDetector(
      onTap: gone ? null : () => setState(() => _sel[i] = on ? -1 : k),
      child: Opacity(
        opacity: gone ? 0.35 : 1,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: on ? const Color(0xFFFFF3E0) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: on ? const Color(0xFFEF6C00) : Colors.grey.shade300, width: 2),
          ),
          child: Row(children: [
            Text(no, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            const Text('（', style: TextStyle(fontSize: 22)),
            Container(
              width: 40,
              height: 36,
              alignment: Alignment.center,
              child: Text(on ? '○' : '',
                  style: const TextStyle(fontSize: 30, color: Color(0xFFD84315), fontWeight: FontWeight.bold)),
            ),
            const Text('）', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      decoration: gone ? TextDecoration.lineThrough : TextDecoration.none)),
            ),
          ]),
        ),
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
