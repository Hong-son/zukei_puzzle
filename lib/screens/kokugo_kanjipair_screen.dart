import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../models/kokugo_lesson.dart';
import '../services/hint_tips.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import 'reward_screen.dart';

// かん字の じゅくご づくり:
// ならんだ かん字から 2つを えらんで じゅくごを つくる。 need こ みつけたら クリア。
// extra: grid (かん字 リスト)、cols、words ({じゅくご: よみ})、need
class KokugoKanjiPairScreen extends StatefulWidget {
  final KokugoLesson lesson;
  const KokugoKanjiPairScreen({super.key, required this.lesson});

  @override
  State<KokugoKanjiPairScreen> createState() => _KokugoKanjiPairScreenState();
}

class _KokugoKanjiPairScreenState extends State<KokugoKanjiPairScreen> {
  final List<int> _sel = [];
  final List<String> _found = [];
  final Set<String> _hinted = {};
  final ScrollController _sc = ScrollController(); // Windows の スクロール バー・マウス ようの きょうつう コントローラー
  int _tries = 0;

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  Map<String, dynamic> get _x => widget.lesson.items.first.extra;
  List<String> get _grid => [for (final e in (_x['grid'] as List)) e as String];
  int get _cols => (_x['cols'] as num?)?.toInt() ?? 4;
  int get _need => (_x['need'] as num?)?.toInt() ?? 10;
  Map<String, String> get _words => {for (final e in (_x['words'] as Map).entries) e.key as String: e.value as String};

  void _snack(String msg, {Color color = Colors.orange}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      duration: const Duration(seconds: 3),
    ));
  }

  String _t(String ja, String en, String vi) {
    final lang = context.read<LocaleService>().lang;
    return lang == 'ja' ? ja : (lang == 'en' ? en : vi);
  }

  void _tap(int i) {
    setState(() {
      if (_sel.contains(i)) {
        _sel.remove(i);
      } else if (_sel.length < 2) {
        _sel.add(i);
      } else {
        _sel
          ..clear()
          ..add(i);
      }
    });
  }

  void _add() {
    if (_sel.length < 2) {
      _snack(_t('かん字を 2つ えらんでね', 'Choose two kanji', 'Hãy chọn 2 chữ Hán'));
      return;
    }
    final w = _grid[_sel[0]] + _grid[_sel[1]];
    if (_found.contains(w)) {
      _snack(_t('それは もう みつけたよ', 'You already found that one', 'Từ này con đã tìm rồi'));
    } else if (_words.containsKey(w)) {
      setState(() => _found.add(w));
      _snack('⭕ $w（${_words[w]}）', color: Colors.green);
    } else {
      _snack(_t('じゅくごに なって いないみたい。ならびを かえても 見てね', 'That does not seem to be a word. Try the other order too', 'Có vẻ đây không phải từ ghép. Thử đổi thứ tự xem sao nhé'));
    }
    setState(() => _sel.clear());
  }

  Future<void> _onCheck() async {
    _tries++;
    Cheer.onWrong(context, _tries);
    if (_found.length >= _need) {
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
    final left = _need - _found.length;
    _snack(_t('あと $left こ みつけよう！', '$left more to find!', 'Còn $left từ nữa, cố lên!'));
  }

  void _onReset() => setState(() {
        _sel.clear();
        _found.clear();
        _hinted.clear();
      });

  void _onHint() {
    final rs = context.read<RewardService>();
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(onSelect: (opt) async {
        if (!opt.reveal) {
          HintLadder.tipSeen = true;
          showDialog(context: context, builder: (_) => KidHintDialog(lang: lang, text: _tipText(lang)));
          return;
        }
        final rest = [for (final w in _words.keys) if (!_found.contains(w)) w];
        if (rest.isEmpty) return;
        final ok = await HintLadder.commit(rs, opt);
        if (!ok || !mounted) return;
        final w = rest.first;
        setState(() {
          _found.add(w);
          _hinted.add(w);
          _sel.clear();
        });
        _snack(
            lang == 'ja'
                ? '「$w（${_words[w]}）」を 1つ おしえたよ（⭐-1）。ほかの じゅくごを さがそう！'
                : lang == 'en'
                    ? 'One word revealed: 「$w」 (⭐-1). Find more!'
                    : 'Đã chỉ 1 từ: 「$w」 (⭐-1). Hãy tìm thêm từ khác nhé!',
            color: Colors.green);
      }),
    );
  }

  String _tipText(String lang) => lang == 'ja'
      ? 'ならんだ かん字の なかから、2つを くみあわせて ことばを つくるよ。\n「先生」「学校」のように、2つの かん字で できた ことばを じゅくごと いうよ。\nまず ぜんぶの かん字を よんで みよう。\nくみあわせる ならびを かえると、ちがう ことばに なる ことも あるよ（「手足」「足手」）。\nことばを おもいついたら、かん字を 2つ おして「ついか」を おそう！'
      : lang == 'en'
          ? 'Combine two kanji from the grid to make a word.\nA word made of two kanji, like 先生 or 学校, is a jukugo.\nRead each kanji first.\nThe order matters: swapping the two kanji can make a different word.\nWhen you think of a word, tap two kanji and press 「ついか」!'
          : 'Hãy ghép 2 chữ Hán trong bảng thành một từ.\nTừ gồm 2 chữ Hán như 先生, 学校 gọi là じゅくご (từ ghép).\nTrước hết hãy đọc từng chữ Hán.\nĐổi thứ tự hai chữ có thể ra từ khác.\nNghĩ ra từ thì chạm 2 chữ rồi bấm 「ついか」!';

  Widget _tile(int i, double size) {
    final on = _sel.contains(i);
    final order = _sel.indexOf(i) + 1;
    return GestureDetector(
      onTap: () => _tap(i),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: on ? const Color(0xFFFFF3E0) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: on ? const Color(0xFFEF6C00) : Colors.grey.shade400, width: on ? 3 : 2),
        ),
        alignment: Alignment.center,
        child: Stack(alignment: Alignment.center, children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Text(_grid[i], style: TextStyle(fontSize: size * 0.52, fontWeight: FontWeight.w600, height: 1.1)),
            ),
          ),
          if (on)
            Positioned(
              top: 3,
              left: 6,
              child: Text('$order', style: const TextStyle(fontSize: 14, color: Color(0xFFEF6C00), fontWeight: FontWeight.bold)),
            ),
        ]),
      ),
    );
  }

  Widget _slot(int k) => Container(
        width: 62,
        height: 62,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black87, width: 2),
        ),
        child: Text(_sel.length > k ? _grid[_sel[k]] : '', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    final l = widget.lesson;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF5C6BC0),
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
              constraints: const BoxConstraints(maxWidth: 560),
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  scrollbars: false,
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                    PointerDeviceKind.stylus,
                  },
                ),
                child: Scrollbar(
                  controller: _sc,
                  thumbVisibility: true,
                  interactive: true,
                  thickness: 10,
                  child: ListView(
                controller: _sc,
                padding: const EdgeInsets.fromLTRB(12, 8, 18, 12),
                children: [
                  Text(l.question[lang] ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  // かん字の わく: よこはばに あわせて おおきさを きめる (ぜんぶ 見える ように)
                  LayoutBuilder(builder: (context, cons) {
                    const gap = 6.0;
                    final avail = cons.maxWidth.isFinite ? cons.maxWidth : 330.0;
                    final size = ((avail - gap * (_cols - 1)) / _cols).clamp(44.0, 74.0).toDouble();
                    final rows = (_grid.length / _cols).ceil();
                    return Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        for (var r = 0; r < rows; r++)
                          Padding(
                            padding: EdgeInsets.only(bottom: r == rows - 1 ? 0 : gap),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              for (var c = 0; c < _cols; c++)
                                Padding(
                                  padding: EdgeInsets.only(right: c == _cols - 1 ? 0 : gap),
                                  child: r * _cols + c < _grid.length
                                      ? _tile(r * _cols + c, size)
                                      : SizedBox(width: size, height: size),
                                ),
                            ]),
                          ),
                      ]),
                    );
                  }),
                  const SizedBox(height: 10),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _slot(0),
                    const SizedBox(width: 4),
                    _slot(1),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _add,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF43A047),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14)),
                      child: Text(lang == 'ja' ? 'ついか' : (lang == 'en' ? 'Add' : 'Thêm'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _found.length >= _need ? Colors.green : Colors.grey.shade300, width: 2),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        lang == 'ja'
                            ? 'みつけた じゅくご  ${_found.length} / $_need'
                            : (lang == 'en' ? 'Words found  ${_found.length} / $_need' : 'Từ đã tìm  ${_found.length} / $_need'),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        for (final w in _found)
                          Chip(
                            backgroundColor: _hinted.contains(w) ? const Color(0xFFFFF8E1) : const Color(0xFFE8F5E9),
                            label: Text('$w（${_words[w]}）', style: const TextStyle(fontSize: 16)),
                          ),
                      ]),
                    ]),
                  ),
                ],
              ),
                ),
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
