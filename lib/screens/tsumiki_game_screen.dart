import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../widgets/tsumiki_iso.dart';
import '../models/step9_lesson.dart';
import '../services/hint_tips.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import 'reward_screen.dart';

// つみ木を つんだ かたち:
// ず (3D) を 見て、正めん・ま上・右 から 見た ときの「かさなって いる かず」を ますに かき、
// ぜんぶの つみ木の かずも こたえる。ちがう ときは「ちがう ところが ある」だけ しらせる。
class TsumikiGameScreen extends StatefulWidget {
  final TsumikiLesson lesson;
  const TsumikiGameScreen({super.key, required this.lesson});

  @override
  State<TsumikiGameScreen> createState() => _TsumikiGameScreenState();
}

class _TsumikiGameScreenState extends State<TsumikiGameScreen> {
  late List<List<int>> _fv; // 正めん (0 = まだ)
  late List<List<int>> _tv; // ま上
  late List<List<int>> _rv; // 右
  int? _total;
  bool _locked = false; // ヒントで こたえを みた
  int _tries = 0;

  TsumikiLesson get _l => widget.lesson;

  List<List<int>> _blank(List<List<int>> shape) => [for (final r in shape) List<int>.filled(r.length, 0)];

  @override
  void initState() {
    super.initState();
    _fv = _blank(_l.front);
    _tv = _blank(_l.top);
    _rv = _blank(_l.right);
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  bool _complete() {
    bool full(List<List<int>> shape, List<List<int>> v) {
      for (var r = 0; r < shape.length; r++) {
        for (var c = 0; c < shape[r].length; c++) {
          if (shape[r][c] > 0 && v[r][c] == 0) return false;
        }
      }
      return true;
    }

    return full(_l.front, _fv) && full(_l.top, _tv) && full(_l.right, _rv) && _total != null;
  }

  bool _same(List<List<int>> shape, List<List<int>> v) {
    for (var r = 0; r < shape.length; r++) {
      for (var c = 0; c < shape[r].length; c++) {
        if (shape[r][c] > 0 && v[r][c] != shape[r][c]) return false;
      }
    }
    return true;
  }

  Future<void> _pick(List<List<int>> v, int r, int c) async {
    if (_locked) return;
    final maxN = [_l.nx, _l.ny, _l.maxZ].reduce((a, b) => a > b ? a : b);
    final n = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(context.read<LocaleService>().lang == 'ja' ? 'なんこ？' : 'How many?', style: const TextStyle(fontSize: 18)),
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
            for (var k = 1; k <= maxN; k++)
              SizedBox(
                width: 56,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, k),
                  child: Text('$k', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                ),
              ),
            SizedBox(
              width: 56,
              height: 52,
              child: OutlinedButton(onPressed: () => Navigator.pop(ctx, 0), child: const Text('消す')),
            ),
          ]),
        ],
      ),
    );
    if (n == null) return;
    setState(() => v[r][c] = n);
  }

  Future<void> _enterTotal() async {
    if (_locked) return;
    final ctrl = TextEditingController(text: _total == null ? '' : '$_total');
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
    setState(() => _total = v == -1 ? null : v);
  }

  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    if (!_complete()) {
      _snack(lang == 'ja'
          ? 'まだ かいていない ところが あるよ'
          : lang == 'en'
              ? 'Some boxes are still empty'
              : 'Còn ô chưa điền');
      return;
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    final ok = _same(_l.front, _fv) && _same(_l.top, _tv) && _same(_l.right, _rv) && _total == _l.total;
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
        ? 'ちがう ところが あるよ。ずを もういちど よく 見て みよう'
        : lang == 'en'
            ? 'Something is wrong. Look at the picture again'
            : 'Có chỗ chưa đúng. Hãy nhìn lại hình thật kỹ nhé');
  }

  void _onReset() {
    setState(() {
      _fv = _blank(_l.front);
      _tv = _blank(_l.top);
      _rv = _blank(_l.right);
      _total = null;
      _locked = false;
    });
  }

  // ---------- ヒント ----------
  void _onHint() {
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(
        full: true,
        animatable: true,
        onSelect: (opt) async {
          final rs = context.read<RewardService>();
          if (!opt.reveal && !opt.anim) {
            HintLadder.tipSeen = true;
            _showTip(lang);
            return;
          }
          if (opt.anim) {
            final okAnim = await HintLadder.commit(rs, opt);
            if (!okAnim || !mounted) return;
            showDialog(context: context, builder: (_) => TsumikiAnimDialog(lang: lang, h: _l.h));
            return;
          }
          final before = HintLadder.penaltyCharged;
          final okc = await HintLadder.commit(rs, opt);
          if (!okc || !mounted) return;
          final lost = HintLadder.lastLost;
          final justCharged = HintLadder.penaltyCharged && !before;
          setState(() {
            _fv = [for (final r in _l.front) List<int>.from(r)];
            _tv = [for (final r in _l.top) List<int>.from(r)];
            _rv = [for (final r in _l.right) List<int>.from(r)];
            _total = _l.total;
            _locked = true;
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

  void _showTip(String lang) {
    String t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);
    final text = t(
        'ずの つみ木を、3つの ほうこうから 見た ときの かたちが 下の ますだよ。\n'
            'ますの かずは「その ほうこうから 見て、かさなって いる つみ木の こすう」だよ。\n'
            '「ま上」の かずは、その ばしょに つんで ある たかさ（なんこ つんで あるか）。\n'
            '「正めん」の かずは、おくゆきに ならんで いる つみ木の こすうだよ。\n'
            'ぜんぶの つみ木の かずは、「ま上」の かずを ぜんぶ たすと わかるよ！',
        'The grids show the blocks seen from three directions.\n'
            'A number is how many blocks overlap along that line of sight.\n'
            'In the 「top」 view, a number is how many blocks are stacked there.\n'
            'In the 「front」 view, a number is how many blocks line up going back.\n'
            'Add all numbers of the top view to get the total number of blocks!',
        'Các ô là hình khối gỗ khi nhìn từ 3 hướng.\n'
            'Số trong ô là số khối gỗ chồng lên nhau theo hướng nhìn đó.\n'
            'Ở hình 「ま上」 (nhìn từ trên), số là chiều cao: ở đó chồng bao nhiêu khối.\n'
            'Ở hình 「正めん」 (nhìn từ trước), số là số khối xếp nối nhau theo chiều sâu.\n'
            'Cộng tất cả số của hình 「ま上」 sẽ ra tổng số khối gỗ!');
    showDialog(context: context, builder: (_) => KidHintDialog(lang: lang, text: text));
  }

  // ---------- ひょうじ ----------
  Widget _cell(List<List<int>> shape, List<List<int>> v, int r, int c) {
    if (shape[r][c] == 0) return const SizedBox(width: 48, height: 48);
    return GestureDetector(
      onTap: () => _pick(v, r, c),
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _locked ? const Color(0xFFE3F2FD) : Colors.white,
          border: Border.all(color: Colors.black87, width: 2),
        ),
        child: Text(v[r][c] == 0 ? '' : '${v[r][c]}',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
      ),
    );
  }

  Widget _panel(String title, List<List<int>> shape, List<List<int>> v) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      for (var r = 0; r < shape.length; r++)
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (var c = 0; c < shape[r].length; c++) _cell(shape, v, r, c),
        ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    final l = _l;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8D6E63),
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
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade300, width: 2),
                    ),
                    child: TsumikiIso(h: l.h, height: 230),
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
                      alignment: WrapAlignment.spaceEvenly,
                      crossAxisAlignment: WrapCrossAlignment.start,
                      spacing: 24,
                      runSpacing: 16,
                      children: [
                        _panel(lang == 'ja' ? '正めん' : (lang == 'en' ? 'Front' : '正めん (trước)'), l.front, _fv),
                        _panel(lang == 'ja' ? 'ま上' : (lang == 'en' ? 'Top' : 'ま上 (trên)'), l.top, _tv),
                        _panel(lang == 'ja' ? '右' : (lang == 'en' ? 'Right' : '右 (phải)'), l.right, _rv),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _locked ? Colors.green : Colors.grey.shade300, width: 2),
                    ),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(lang == 'ja' ? 'つんで ある つみ木' : (lang == 'en' ? 'Blocks in all  ' : 'Tổng số khối gỗ  '),
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _enterTotal,
                        child: Container(
                          width: 84,
                          height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _locked ? const Color(0xFFE3F2FD) : Colors.grey.shade100,
                            border: Border.all(color: Colors.black87, width: 2),
                          ),
                          child: Text(_total == null ? '' : '$_total',
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(lang == 'ja' ? 'こ' : (lang == 'en' ? '' : ' khối'),
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                    ]),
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
