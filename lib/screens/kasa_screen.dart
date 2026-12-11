import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../widgets/scratch_pad.dart';
import '../models/kasa_lesson.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import '../services/hint_tips.dart';
import 'reward_screen.dart';

// 小1後期10 算数「かさを くらべよう」: ますの かずで 水の かさを くらべる。
// ちがう ときは「ちがう ところが ある」だけ しらせる。
class KasaScreen extends StatefulWidget {
  final KasaLesson lesson;
  const KasaScreen({super.key, required this.lesson});

  @override
  State<KasaScreen> createState() => _KasaScreenState();
}

class _KasaScreenState extends State<KasaScreen> {
  static const List<String> _names = ['あ', 'い', 'う', 'え', 'お'];
  static const List<String> _circ = ['①', '②', '③', '④', '⑤'];

  int? _a1; // (1) なんこぶん
  int? _a2; // (2) どの みずそう (0から)
  int? _a3; // ② どの コップ (0から)
  bool _shown = false; // ヒントで ますの かずを みた
  int _tries = 0;

  KasaLesson get _l => widget.lesson;

  String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  // ---------- にゅうりょく ----------
  Future<int?> _pickNumber(String lang) {
    return showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(_t(lang, 'いくつぶん？', 'How many units?', 'Mấy phần?'), style: const TextStyle(fontSize: 18)),
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
            for (var k = 1; k <= 12; k++)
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
  }

  Future<int?> _pickChoice(String title, List<String> labels) {
    return showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title, style: const TextStyle(fontSize: 18)),
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < labels.length; i++)
              SizedBox(
                width: 60,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, i),
                  child: Text(labels[i], style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
              ),
            SizedBox(
              width: 60,
              height: 52,
              child: OutlinedButton(onPressed: () => Navigator.pop(ctx, -1), child: const Text('消す')),
            ),
          ]),
        ],
      ),
    );
  }

  // ---------- こたえあわせ ----------
  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    if (_a1 == null || _a2 == null || _a3 == null) {
      _snack(_t(lang, 'まだ かいていない ところが あるよ', 'Some answers are still empty', 'Còn chỗ chưa trả lời'));
      return;
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    final ok = _a1 == _l.ratioAnswer && _a2 == _l.sumAnswer && _a3 == _l.cupAnswer;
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
  String _n(int i) => _names[i < _names.length ? i : _names.length - 1];

  String _hintText(int q, String lang) {
    final a = _n(_l.ratioPair[0]);
    final b = _n(_l.ratioPair[1]);
    final c = _n(_l.sumPair[0]);
    final d = _n(_l.sumPair[1]);
    if (q == 0) {
      return _t(
          lang,
          '「ます」の かずを かぞえて くらべよう。\n「$a」の ますは ぜんぶで なんこ？「$b」の ますは なんこ？\n「$b」の ます ぜんぶを「1つぶん」と して、「$a」には それが なんこぶん はいるか かんがえよう。\n（れい: 「2こ」と「8こ」なら、2こが 4つで 8こ だから 4つぶん）',
          'Count the squares and compare.\nHow many squares does "$a" have? How many does "$b" have?\nTake all the squares of "$b" as one unit and see how many units fit in "$a".\n(Example: 2 squares and 8 squares: 2 fits 4 times in 8, so 4 units.)',
          'Hãy đếm số ô vuông rồi so sánh.\n"$a" có bao nhiêu ô? "$b" có bao nhiêu ô?\nCoi tất cả ô của "$b" là "1 phần", xem "$a" chứa được mấy phần.\n(Ví dụ: 2 ô và 8 ô: 2 ô chứa 4 lần trong 8 ô nên là 4 phần.)');
    }
    if (q == 1) {
      return _t(
          lang,
          '「$c」の ますと「$d」の ますを あわせると なんこに なるかな？\nその かずと おなじ ますの かずの 水そうを、あ〜おから さがそう。\nますは、よこに ならぶ かずと たてに ならぶ 段の かずを みて かぞえよう。',
          'How many squares do "$c" and "$d" make together?\nFind the tank with the same number of squares among あ to お.\nCount squares by looking at how many are across and how many rows there are.',
          '"$c" và "$d" cộng lại được bao nhiêu ô?\nTìm bể có số ô bằng như vậy trong あ〜お.\nĐếm ô bằng cách xem mỗi hàng có mấy ô và có mấy hàng.');
    }
    return _t(
        lang,
        'コップが 小さい ほど、水そうを いっぱいに するのに たくさんの「はい」が いるよ。\n「はい」の かずが おおい じゅんに ならべて みよう。\nいちばん 小さい コップは どれ？ そのつぎに 小さい コップは どれ？',
        'The smaller the cup, the more cups it takes to fill the tank.\nLine the cups up from the largest number of cups.\nWhich cup is the smallest? Which is the next smallest?',
        'Cốc càng nhỏ thì càng cần nhiều cốc để đổ đầy bể.\nHãy xếp theo số cốc từ nhiều đến ít.\nCốc nào nhỏ nhất? Cốc nào nhỏ thứ hai?');
  }

  Future<void> _showTip(String lang) async {
    final q = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(_t(lang, 'どの もんだいの ヒントを みる？', 'Which problem do you want a hint for?', 'Con muốn xem gợi ý câu nào?'),
            style: const TextStyle(fontSize: 18)),
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < 3; i++)
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, i),
                  child: Text(const ['①(1)', '①(2)', '②'][i], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
          ]),
        ],
      ),
    );
    if (q == null || !mounted) return;
    HintLadder.tipSeen = true;
    showDialog(
      context: context,
      builder: (_) => KidHintDialog(lang: lang, text: _hintText(q, lang), pinned: ScratchPad(lang: lang)),
    );
  }

  void _onHint() {
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(
        animatable: false,
        onSelect: (opt) async {
          if (!opt.reveal) {
            await _showTip(lang);
            return;
          }
          final rs = context.read<RewardService>();
          final ok = await HintLadder.commit(rs, opt);
          if (!ok || !mounted) return;
          setState(() => _shown = true);
          _snack(_t(lang, 'ますの かずを ひょうじしたよ。いちばん 小さい コップにも しるしを つけたよ。', 'Showed the number of squares and marked the smallest cup.',
              'Đã hiện số ô vuông và đánh dấu cốc nhỏ nhất.'));
        },
      ),
    );
  }

  // ---------- ひょうじ ----------
  Widget _tank(int i) {
    final c = _l.tanks[i][0];
    final r = _l.tanks[i][1];
    const u = 22.0;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.black87)),
        child: Text(_names[i], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      ),
      const SizedBox(height: 4),
      CustomPaint(size: Size(c * u + 14, 5 * u + 6), painter: _TankPainter(c, r, u)),
      SizedBox(
        height: 20,
        child: _shown ? Text('${c * r}こ', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))) : null,
      ),
    ]);
  }

  Widget _cup(int i, String lang) {
    final smallest = _shown && _l.cups[i] == _l.cups.reduce((a, b) => a > b ? a : b);
    return SizedBox(
      width: 112,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(alignment: Alignment.center, children: [
          const CustomPaint(size: Size(104, 104), painter: _CubePainter(open: true)),
          Padding(
            padding: const EdgeInsets.only(right: 18, top: 10),
            child: Text('${_circ[i]}の\nコップで\n${_l.cups[i]}はい',
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, height: 1.15)),
          ),
        ]),
        if (smallest)
          Text(_t(lang, 'いちばん 小さい', 'smallest', 'nhỏ nhất'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFD84315))),
      ]),
    );
  }

  Widget _answerBox(String text, VoidCallback onTap, {double w = 84}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: w,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.black87, width: 2), borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
      ),
    );
  }

  Widget _card(Widget child) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.black26)),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    final a = _n(_l.ratioPair[0]);
    final b = _n(_l.ratioPair[1]);
    final c = _n(_l.sumPair[0]);
    final d = _n(_l.sumPair[1]);
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        title: Text(_l.title[lang] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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
          child: Text(_l.question[lang] ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 12), children: [
                _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_t(lang, '① 下の ずを 見て もんだいに こたえましょう。', '1. Look at the picture and answer.', '① Nhìn hình rồi trả lời.'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                        for (var i = 0; i < _l.tanks.length; i++)
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 9), child: _tank(i)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.green)),
                    child: Text(
                        _t(lang, '水の りょうの ことを「かさ」と いうよ。', 'The amount of water is called its "volume" (かさ).', 'Lượng nước gọi là "かさ" (thể tích).'),
                        style: const TextStyle(fontSize: 13)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                      _t(lang, '(1) （$a）は（$b）の いくつぶんの 水が 入っていますか。', '(1) How many times as much water does ($a) hold as ($b)?',
                          '(1) ($a) chứa lượng nước gấp mấy lần ($b)?'),
                      style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 6),
                  Row(children: [
                    _answerBox(_a1 == null ? '' : '$_a1', () async {
                      final v = await _pickNumber(lang);
                      if (v == null) return;
                      setState(() => _a1 = v == -1 ? null : v);
                    }),
                    const SizedBox(width: 8),
                    Text(_t(lang, 'つぶん', ' units', ' phần'), style: const TextStyle(fontSize: 16)),
                  ]),
                  const SizedBox(height: 12),
                  Text(
                      _t(lang, '(2) （$c）と（$d）の 水を あわせた かさと、おなじ かさの ものは どれですか。',
                          '(2) Which one holds the same amount as ($c) and ($d) put together?',
                          '(2) Bể nào chứa lượng nước bằng ($c) và ($d) cộng lại?'),
                      style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 6),
                  _answerBox(_a2 == null ? '' : _names[_a2!], () async {
                    final v = await _pickChoice(_t(lang, 'どれ？', 'Which one?', 'Cái nào?'), _names);
                    if (v == null) return;
                    setState(() => _a2 = v == -1 ? null : v);
                  }),
                ])),
                _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                      _t(lang, '② ①〜⑤の 5しゅるいの 大きさの コップで 水を 入れて、右の 水そうを いっぱいに しました。大きさが ${_l.cupRank}ばん目に 小さい コップは どれですか。',
                          '2. Water was poured with 5 different sizes of cups, ① to ⑤, to fill the tank on the right. Which cup is number ${_l.cupRank} in order of smallness?',
                          '② Dùng 5 cốc to nhỏ khác nhau ①〜⑤ để đổ đầy bể bên phải. Cốc nào nhỏ thứ ${_l.cupRank}?'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Center(child: const CustomPaint(size: Size(110, 110), painter: _CubePainter(open: false))),
                  const SizedBox(height: 8),
                  Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
                    for (var i = 0; i < _l.cups.length; i++) _cup(i, lang),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    _answerBox(_a3 == null ? '' : _circ[_a3!], () async {
                      final v = await _pickChoice(_t(lang, 'どの コップ？', 'Which cup?', 'Cốc nào?'), _circ);
                      if (v == null) return;
                      setState(() => _a3 = v == -1 ? null : v);
                    }),
                    const SizedBox(width: 8),
                    Text(_t(lang, 'の コップ', ' cup', ' cốc'), style: const TextStyle(fontSize: 16)),
                  ]),
                ])),
              ]),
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
                      _a1 = null;
                      _a2 = null;
                      _a3 = null;
                      _shown = false;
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

// 水そう: ひだりの かべに めもり、中に 水(ます)
class _TankPainter extends CustomPainter {
  final int cols;
  final int rows;
  final double u;
  const _TankPainter(this.cols, this.rows, this.u);

  @override
  void paint(Canvas canvas, Size s) {
    const pad = 7.0;
    final w = cols * u;
    final h = 5 * u;
    final left = pad;
    final top = 0.0;
    final bottom = top + h;
    final wall = Paint()
      ..color = const Color(0xFF424242)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    // みず
    final water = Rect.fromLTWH(left, bottom - rows * u, w, rows * u);
    canvas.drawRect(water, Paint()..color = const Color(0xFF64B5F6));
    final grid = Paint()
      ..color = const Color(0xFF1565C0)
      ..strokeWidth = 1.2;
    for (var c = 1; c < cols; c++) {
      canvas.drawLine(Offset(left + c * u, bottom - rows * u), Offset(left + c * u, bottom), grid);
    }
    for (var r = 1; r < rows; r++) {
      canvas.drawLine(Offset(left, bottom - r * u), Offset(left + w, bottom - r * u), grid);
    }
    // うつわ
    canvas.drawLine(Offset(left, top), Offset(left, bottom), wall);
    canvas.drawLine(Offset(left + w, top), Offset(left + w, bottom), wall);
    canvas.drawLine(Offset(left, bottom), Offset(left + w, bottom), wall);
    // めもり (1だんごと)
    for (var r = 1; r <= 4; r++) {
      final y = bottom - r * u;
      canvas.drawLine(Offset(left, y), Offset(left + 8, y), wall);
    }
  }

  @override
  bool shouldRepaint(covariant _TankPainter old) => old.cols != cols || old.rows != rows || old.u != u;
}

// はこ (コップ / 水そう): open = うえが あいた コップ
class _CubePainter extends CustomPainter {
  final bool open;
  const _CubePainter({required this.open});

  @override
  void paint(Canvas canvas, Size s) {
    final d = s.width * 0.2;
    final w = s.width - d - 2;
    final h = s.height - d - 2;
    final front = Rect.fromLTWH(1, d + 1, w, h);
    final line = Paint()
      ..color = const Color(0xFF263238)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round;
    final top = Path()
      ..moveTo(front.left, front.top)
      ..lineTo(front.left + d, front.top - d)
      ..lineTo(front.right + d, front.top - d)
      ..lineTo(front.right, front.top)
      ..close();
    final side = Path()
      ..moveTo(front.right, front.top)
      ..lineTo(front.right + d, front.top - d)
      ..lineTo(front.right + d, front.bottom - d)
      ..lineTo(front.right, front.bottom)
      ..close();
    canvas.drawPath(top, Paint()..color = open ? const Color(0xFFE3F2FD) : const Color(0xFF90CAF9));
    canvas.drawPath(side, Paint()..color = const Color(0xFF64B5F6));
    canvas.drawRect(front, Paint()..color = open ? Colors.white : const Color(0xFFBBDEFB));
    canvas.drawPath(top, line);
    canvas.drawPath(side, line);
    canvas.drawRect(front, line);
  }

  @override
  bool shouldRepaint(covariant _CubePainter old) => old.open != open;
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
        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10), border: Border.all(color: color)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 20),
          Text(label, style: TextStyle(fontSize: 10, color: color)),
        ]),
      ),
    );
  }
}
