import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../services/hint_tips.dart';
import '../widgets/scratch_pad.dart';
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

  // ---------- ヒント ----------
  // ① ノート (むりょう): どう かんがえるかを おしえる。こたえは みせない。
  // ② こたえを みる: ごほうびが なくなる。
  String _plain(String s) => s.replaceAll(RegExp(r'《[^》]*》'), '');

  void _onHint() {
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(
        full: true,
        onSelect: (opt) async {
          final i = await _pickItem(lang, opt.reveal);
          if (i == null || !mounted) return;
          if (!opt.reveal) {
            HintLadder.tipSeen = true;
            _showNote(i, lang);
            return;
          }
          final rs = context.read<RewardService>();
          final before = HintLadder.penaltyCharged;
          final okc = await HintLadder.commit(rs, opt);
          if (!okc || !mounted) return;
          final lost = HintLadder.lastLost;
          final justCharged = HintLadder.penaltyCharged && !before;
          setState(() {
            _ans[i] = _items[i].answer;
            _locked.add(i);
          });
          _snack(HintLadder.penaltyCharged && !justCharged
              ? (lang == 'ja' ? 'こたえを みたので、この レッスンの ごほうびは ないよ。' : (lang == 'en' ? 'No reward for this lesson.' : 'Bài này không có thưởng.'))
              : justCharged
              ? (lang == 'ja'
                  ? 'ためす まえに こたえを みたので ⭐が $lost へったよ。この レッスンの ごほうびも ないよ。つぎは まず じぶんで やってみよう！'
                  : (lang == 'en'
                      ? 'You saw the answer before trying, so you lost $lost ⭐ and get no reward. Try on your own first next time!'
                      : 'Con xem đáp án trước khi thử nên bị trừ $lost ⭐ và không có thưởng. Lần sau hãy tự thử trước nhé!'))
              : (lang == 'ja'
                  ? 'こたえを みたので、この レッスンの ごほうびは ないよ。でも がんばったね。つぎは じぶんで ちょうせん しよう！'
                  : (lang == 'en'
                      ? 'You saw the answer, so there is no reward for this lesson, but you worked hard. Next time, try on your own!'
                      : 'Con đã xem đáp án nên bài này không có thưởng, nhưng con đã cố gắng. Lần sau hãy tự thử nhé!')));
        },
      ),
    );
  }

  Future<int?> _pickItem(String lang, bool reveal) {
    String t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);
    return showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(
          reveal
              ? t('どの もんだいの こたえを みる？', 'Which answer do you want to see?', 'Con muốn xem đáp án câu nào?')
              : t('どの もんだいの ノートを ひらく？', 'Which question do you want a notepad for?', 'Con muốn mở bảng nháp cho câu nào?'),
          style: const TextStyle(fontSize: 18),
        ),
        children: [
          for (var i = 0; i < _items.length; i++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, i),
              child: Text('(${i + 1})  ${_plain(_items[i].text)}',
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16)),
            ),
        ],
      ),
    );
  }

  // ノート (ひっさんの わく + ゆびで かける ばしょ)
  void _showNote(int i, String lang) {
    final raw = _plain(_items[i].text);
    final custom = _items[i].hint;
    if (custom != null) {
      showDialog(
        context: context,
        builder: (_) => KidHintDialog(
          lang: lang,
          text: custom[lang] ?? custom['ja'] ?? '',
          extra: Column(children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(10)),
              child: Text('(${i + 1})  $raw', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, height: 1.5)),
            ),
            if (_items[i].visual != null) _HsVisual(kind: _items[i].visual!),
          ]),
          pinned: ScratchPad(lang: lang),
        ),
      );
      return;
    }
    final text = raw.replaceAll(' ', '');
    String t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);
    String body;
    Widget? grid;
    final simple = RegExp(r'^(\d+)([+＋−\-])(\d+)=□$').firstMatch(text);
    final unk2 = RegExp(r'^(\d+)([+＋−\-])□=(\d+)$').firstMatch(text);
    final unk1 = RegExp(r'^□([+＋−\-])(\d+)=(\d+)$').firstMatch(text);
    final chain = RegExp(r'^\d+([+＋−\-]\d+){2,}=□$').hasMatch(text);
    bool isPlus(String s) => s == '+' || s == '＋';
    if (simple != null) {
      final a = int.parse(simple.group(1)!), b = int.parse(simple.group(3)!);
      final plus = isPlus(simple.group(2)!);
      grid = HissanGrid(a: a, op: plus ? '＋' : '−', b: b);
      body = plus
          ? t(
              '「$a ＋ $b」を ひっさんで けいさん しよう。\nいちのくらいから じゅんばんに たしてね。\n10を こえたら、となりの くらいに「1」を くりあげよう。\nノートで けいさんして、できた こたえを □に いれよう！',
              'Calculate 「$a + $b」 in column form.\nAdd from the ones place.\nIf you pass 10, carry 「1」 to the next place.\nWork it out on the notepad, then write the answer in the □!',
              'Hãy tính 「$a + $b」 theo cột dọc.\nCộng từ hàng đơn vị trước.\nNếu vượt quá 10 thì nhớ 「1」 sang hàng bên cạnh.\nTính nháp rồi điền kết quả vào □!')
          : t(
              '「$a − $b」を ひっさんで けいさん しよう。\nいちのくらいから じゅんばんに ひいてね。\nひけない ときは、となりの くらいから 10を かりよう（くりさがり）。\nノートで けいさんして、できた こたえを □に いれよう！',
              'Calculate 「$a − $b」 in column form.\nSubtract from the ones place.\nIf you cannot subtract, borrow 10 from the next place.\nWork it out on the notepad, then write the answer in the □!',
              'Hãy tính 「$a − $b」 theo cột dọc.\nTrừ từ hàng đơn vị trước.\nNếu không trừ được thì mượn 10 từ hàng bên cạnh.\nTính nháp rồi điền kết quả vào □!');
    } else if (unk2 != null) {
      final a = unk2.group(1)!, c = unk2.group(3)!;
      final plus = isPlus(unk2.group(2)!);
      final formula = plus ? '$c − $a' : '$a − $c';
      body = t(
          '「□」を もとめる もんだいだよ。\n${plus ? '「$a に □を たすと $c」' : '「$a から □を ひくと $c」'}だから、□は「$formula」で わかるよ。\nノートで「$formula」を けいさんして みよう！',
          'You need to find the 「□」.\n${plus ? '"$a plus □ is $c"' : '"$a minus □ is $c"'}, so □ comes from 「$formula」.\nCalculate 「$formula」 on the notepad!',
          'Đây là bài tìm 「□」.\n${plus ? '"$a cộng □ bằng $c"' : '"$a trừ □ bằng $c"'}, nên □ tính bằng 「$formula」.\nHãy tính nháp 「$formula」!');
    } else if (unk1 != null) {
      final b = unk1.group(2)!, c = unk1.group(3)!;
      final plus = isPlus(unk1.group(1)!);
      final formula = plus ? '$c − $b' : '$c + $b';
      body = t(
          '「□」を もとめる もんだいだよ。\n${plus ? '「□に $b を たすと $c」' : '「□から $b を ひくと $c」'}だから、□は「$formula」で わかるよ。\nノートで「$formula」を けいさんして みよう！',
          'You need to find the 「□」.\n${plus ? '"□ plus $b is $c"' : '"□ minus $b is $c"'}, so □ comes from 「$formula」.\nCalculate 「$formula」 on the notepad!',
          'Đây là bài tìm 「□」.\n${plus ? '"□ cộng $b bằng $c"' : '"□ trừ $b bằng $c"'}, nên □ tính bằng 「$formula」.\nHãy tính nháp 「$formula」!');
    } else if (chain) {
      body = t(
          'ひだりから じゅんばんに、2つずつ けいさん しよう。\nとちゅうの こたえを ノートに メモして おこう。\nさいごの こたえを □に いれよう！',
          'Calculate from the left, two numbers at a time.\nWrite each middle result on the notepad.\nPut the final answer in the □!',
          'Tính từ trái sang phải, mỗi lần hai số.\nGhi kết quả trung gian vào bảng nháp.\nĐiền kết quả cuối cùng vào □!');
    } else {
      body = t(
          'ぶんしょうを ゆっくり よもう。\nかずが ふえるのか、へるのか かんがえよう。\nノートに ずや しきを かいて みよう。\nしきが できたら、□に あてはまる かずを さがそう！',
          'Read the problem slowly.\nDoes the number go up or down?\nDraw a picture or write an equation on the notepad.\nThen find the number for the □!',
          'Hãy đọc đề thật chậm.\nSố lượng tăng lên hay giảm đi?\nVẽ hình hoặc viết phép tính vào bảng nháp.\nSau đó tìm số điền vào □!');
    }
    final Widget? gridW = grid;
    showDialog(
      context: context,
      builder: (_) => KidHintDialog(
        lang: lang,
        text: body,
        extra: Column(children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(10)),
            child: Text('(${i + 1})  $raw', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, height: 1.5)),
          ),
          if (gridW != null) gridW,
        ]),
        pinned: ScratchPad(lang: lang),
      ),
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


// ♥★の もんだい (えにかずを 入れよう) の ヒントの ず
class _HsVisual extends StatelessWidget {
  final String kind; // hs1〜hs4
  const _HsVisual({required this.kind});

  static const _pink = Color(0xFFE91E63);
  static const _gold = Color(0xFFFBC02D);

  Widget _chip(String sym, {Color? bg}) {
    final c = sym == '♥' ? _pink : _gold;
    return Container(
      width: 38,
      height: 38,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg ?? Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: c, width: 2)),
      child: Text(sym, style: TextStyle(fontSize: 22, color: c, fontWeight: FontWeight.w900)),
    );
  }

  // ♥★ の ペア (わく つき)
  Widget _pair(String label) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange, width: 2),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [_chip('♥'), _chip('★')]),
        Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFE65100))),
      ]),
    );
  }

  Widget _eqLine(List<Widget> kids, String tail) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 4,
      children: [
        ...kids,
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(tail, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _note(String s) =>
      Padding(padding: const EdgeInsets.only(top: 6, bottom: 2), child: Text(s, style: const TextStyle(fontSize: 14, color: Colors.black54)));

  @override
  Widget build(BuildContext context) {
    final lang = context.read<LocaleService>().lang;
    String t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);
    final kids = <Widget>[];
    switch (kind) {
      case 'hs1':
        kids.addAll([
          _note(t('もとの しき', 'Original', 'Phép tính gốc')),
          _eqLine([_chip('♥'), _chip('♥'), _chip('★'), _chip('★')], '＝16'),
          const Text('⬇', style: TextStyle(fontSize: 22)),
          _note(t('ならびかえた しき', 'Reordered', 'Sau khi đổi thứ tự')),
          _eqLine([_chip('♥'), _chip('★'), _chip('♥'), _chip('★')], '＝ ？'),
        ]);
        break;
      case 'hs2':
        kids.addAll([
          _note(t('ペアで 見ると…', 'As pairs…', 'Nhìn theo cặp…')),
          _eqLine([_pair('？'), const Text('＋', style: TextStyle(fontSize: 22)), _pair('？')], '＝16'),
          _note(t('おなじ かず ＋ おなじ かず ＝ 16', 'same number + same number = 16', 'số giống nhau + số giống nhau = 16')),
          _eqLine([_chip('♥'), const Text('＋', style: TextStyle(fontSize: 22)), _chip('★')], '＝ ？'),
        ]);
        break;
      case 'hs3':
        kids.addAll([
          _eqLine([
            _pair('？'),
            const Text('＋', style: TextStyle(fontSize: 22)),
            _pair('？'),
            const Text('＋', style: TextStyle(fontSize: 22)),
            _pair('？'),
          ], '＝ □'),
          _note(t('3つの ペアは ぜんぶ おなじ かず', 'All three pairs are the same number', 'Cả ba cặp đều là cùng một số')),
        ]);
        break;
      default:
        kids.addAll([
          _eqLine([_pair('？')], ''),
          _eqLine([
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: _pink, width: 2)),
              child: const Text('♥＝5', style: TextStyle(fontSize: 20, color: _pink, fontWeight: FontWeight.w900)),
            ),
            const Text(' ＋ ', style: TextStyle(fontSize: 22)),
            _chip('★'),
          ], '＝ ？'),
          _note(t('5 ＋ ★ ＝ ♥＋★ の かず', '5 + ★ = value of ♥+★', '5 + ★ = giá trị của ♥+★')),
        ]);
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: const Color(0xFFFFFDE7), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFFE082), width: 2)),
      child: Column(children: kids),
    );
  }
}
