import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/flip_painter.dart';
import '../widgets/hint_dialog.dart';
import '../services/hint_tips.dart';
import '../models/flip_lesson.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import 'reward_screen.dart';

// かがみ・ころがし: ア〜ウから 1つ えらぶ。ちがうときは「ちがう ところが ある」だけ しらせる。
class FlipGameScreen extends StatefulWidget {
  final FlipLesson lesson;
  const FlipGameScreen({super.key, required this.lesson});

  @override
  State<FlipGameScreen> createState() => _FlipGameScreenState();
}

class _FlipGameScreenState extends State<FlipGameScreen> {
  late List<int> _sel; // -1 = みせんたく
  final Set<int> _locked = {};
  int _tries = 0;

  List<FlipQuestion> get _qs => widget.lesson.questions;
  static const _kana = ['ア', 'イ', 'ウ'];

  @override
  void initState() {
    super.initState();
    _sel = List<int>.filled(_qs.length, -1);
  }

  String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    if (_sel.any((s) => s < 0)) {
      _snack(_t(lang, 'まだ えらんでいない もんだいが あるよ', 'Some questions are not answered yet', 'Còn câu chưa chọn'));
      return;
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    var ok = true;
    for (var i = 0; i < _qs.length; i++) {
      if (_sel[i] != _qs[i].answer) ok = false;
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

  void _onHint() {
    final rs = context.read<RewardService>();
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(full: true, onSelect: (opt) async {
        if (!opt.reveal) {
          HintTips.show(context, context.read<LocaleService>().lang, 'flip');
          return;
        }
        var qi = -1;
        for (var i = 0; i < _qs.length; i++) {
          if (_sel[i] != _qs[i].answer) {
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
        setState(() {
          _sel[qi] = _qs[qi].answer;
          _locked.add(qi);
        });
        final mirror = _qs[qi].type == 'mirror';
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (ctx) => KidHintDialog(lang: lang, text: mirror
                  ? _t(
                      lang,
                      'かがみに うつすと「ひだり」と「みぎ」が ぎゃくに なるよ。\nひだりの ずは みぎへ、みぎの ずは ひだりへ うつるよ。\nよこむきの やじるしも むきが はんたいに なるよ。\n「うえ」と「した」は かわらないよ！\n（${qi + 1}もんめの こたえを えらんだよ）',
                      'In a mirror, 「left」 and 「right」 swap.\nThe left picture moves to the right, and the right one to the left.\nHorizontal arrows also point the other way.\n「Top」 and 「bottom」 stay the same!\n(The answer to question ${qi + 1} is selected.)',
                      'Trong gương, 「trái」 và 「phải」 đổi chỗ cho nhau.\nHình bên trái sang phải, hình bên phải sang trái.\nMũi tên ngang cũng đổi hướng.\n「Trên」 và 「dưới」 giữ nguyên!\n(Đã chọn đáp án câu ${qi + 1}.)')
                  : _t(
                      lang,
                      '1かい ころがすと、かたちは「みぎ」へ 90ど まわるよ。（とけいと おなじ まわりかた）\nひだりうえ → みぎうえ → みぎした の じゅんに すすむよ。\n▲や ◀も 90どずつ まわるよ。\n（${qi + 1}もんめの こたえを えらんだよ）',
                      'Each roll turns the shape 「90° to the right」 (clockwise).\nTop-left → top-right → bottom-right.\nTriangles turn 90° too.\n(The answer to question ${qi + 1} is selected.)',
                      'Mỗi lần lăn, hình xoay 「90° sang phải」 (theo chiều kim đồng hồ).\nTrên-trái → trên-phải → dưới-phải.\nCác tam giác cũng xoay 90°.\n(Đã chọn đáp án câu ${qi + 1}.)')),
        );
      }),
    );
  }

  void _onReset() {
    setState(() {
      _sel = List<int>.filled(_qs.length, -1);
      _locked.clear();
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
        backgroundColor: const Color(0xFF7E57C2),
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

  Widget _figure(FlipQuestion q, List<String> tokens, double size) =>
      q.type == 'mirror' ? ArrowCircle(tokens: tokens, size: size) : TileGrid(tokens: tokens, size: size);

  Widget _question(int i, String lang) {
    final q = _qs[i];
    final mirror = q.type == 'mirror';
    const circ = ['(1)', '(2)', '(3)', '(4)'];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _locked.contains(i) ? Colors.green : Colors.grey.shade300, width: 2),
      ),
      child: LayoutBuilder(builder: (context, c) {
        final u = ((c.maxWidth - 40) / 3).clamp(70.0, 150.0).toDouble();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(circ[i < circ.length ? i : circ.length - 1],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          if (mirror) ...[
            Text(
                _t(
                    lang,
                    'かがみに うつすと 右と 左が はんたいに 見えます。〈うつす かたち〉が かがみに うつったときの かたちは どれですか。ア〜ウから 1つ えらびましょう。',
                    'In a mirror, left and right look reversed. Which one shows the shape on the right as seen in a mirror? Choose ア, イ or ウ.',
                    'Khi soi gương, trái và phải bị đảo ngược. Hình nào là hình phản chiếu của 〈hình cần soi〉? Chọn ア, イ hoặc ウ.'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Center(
              child: Column(children: [
                Text(_t(lang, '〈うつす かたち〉', '(shape to reflect)', '〈hình cần soi〉'), style: const TextStyle(fontSize: 13)),
                ArrowCircle(tokens: q.base, size: 130),
              ]),
            ),
          ] else ...[
            Text(
                _t(
                    lang,
                    '下のように かたちを ${q.rolls}かい ころがします。${q.rolls}かい ころがしたときの かたちは どれですか。ア〜ウから 1つ えらびましょう。',
                    'The shape is rolled to the right ${q.rolls} time(s) as shown. Which one is the shape after rolling? Choose ア, イ or ウ.',
                    'Hình được lăn sang phải ${q.rolls} lần như bên dưới. Hình sau khi lăn là hình nào? Chọn ア, イ hoặc ウ.'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _rollDiagram(q, lang),
          ],
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            for (var k = 0; k < q.options.length; k++) _option(i, k, q, u),
          ]),
        ]);
      }),
    );
  }

  Widget _rollDiagram(FlipQuestion q, String lang) {
    const s = 76.0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const SizedBox(width: s),
          for (var k = 1; k <= q.rolls; k++)
            SizedBox(
                width: s,
                child: Text('$kかい ⤵',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
        ]),
        Row(children: [
          TileGrid(tokens: q.base, size: s),
          for (var k = 1; k <= q.rolls; k++) DashedSquare(size: s),
        ]),
        Container(width: s * (q.rolls + 1), height: 3, color: Colors.black87),
      ]),
    );
  }

  Widget _option(int i, int k, FlipQuestion q, double u) {
    final selected = _sel[i] == k;
    return GestureDetector(
      onTap: _locked.contains(i) ? null : () => setState(() => _sel[i] = k),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF3E0) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? const Color(0xFFEF6C00) : Colors.grey.shade400, width: selected ? 3 : 1.5),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_kana[k], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          _figure(q, q.options[k], u - 16),
        ]),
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
