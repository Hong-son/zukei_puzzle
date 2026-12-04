import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/kokugo_lesson.dart';
import '../services/dokkai_data.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/cheer.dart';
import '../services/progress_service.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../services/hint_tips.dart';
import '../widgets/ruby_text.dart';
import 'reward_screen.dart';

// どっかい (ぶんしょうを よむ もんだい)。スマホでも パソコンでも あそびやすい つくり:
//  - ぶんしょうは よこがき。もじの おおきさを A− / A+ で かえられる。
//  - せまい がめん: ぶんしょうを とじたり ひらいたり。各もんだいの 「📖」から ぶんしょうを とじずに 見られる。
//  - ひろい がめん (900px いじょう): ひだりに ぶんしょう、みぎに もんだい (ならべて 見られる)。
//  - ぬきだし: 書かずに、ぶんしょうの もじを タップして えらぶ (はじめの もじ → おわりの もじ)。
//  - ちがうとき: どの もんだいが ちがうか オレンジの わくで しらせる。
class _Tok {
  final String ch;
  final String ruby;
  final int mark; // 0 = せんなし, 1.. = ばんごうつきの せん
  final int idx; // ぬきだしで えらべる もじの ばんごう (-1 = えらべない)
  final bool label; // ①②… の ちいさな ばんごう
  final bool box; // セリフの □に はいる ばんごう
  const _Tok(this.ch, {this.ruby = '', this.mark = 0, this.idx = -1, this.label = false, this.box = false});
}

class KokugoDokkaiScreen extends StatefulWidget {
  final KokugoLesson lesson;
  const KokugoDokkaiScreen({super.key, required this.lesson});

  @override
  State<KokugoDokkaiScreen> createState() => _KokugoDokkaiScreenState();
}

class _KokugoDokkaiScreenState extends State<KokugoDokkaiScreen> {
  static const _circ = ['①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧', '⑨'];
  static const _kana = ['ア', 'イ', 'ウ', 'エ', 'オ'];
  static const _ink = Color(0xFFD84315);
  static final RegExp _rubyRe = RegExp(r'([一-鿿々]+)《([^》]+)》');

  late final DokkaiStory _story;
  late List<int> _sel;
  late List<List<int>> _ext;
  late List<List<int>> _tiles; // もじカードで ぬきだす とき (えらんだ カードの ばんごう)
  late List<Set<int>> _gone; // ✕を つけた せんたくし / つかえなく した カード
  late List<int> _hl; // ヒントの だんかい (0〜3)
  late bool _paper; // プリントを 見ながら とく もんだい
  final Set<int> _locked = {};
  Set<int> _wrong = {};
  int _tries = 0;
  double _fs = 20;
  bool _storyOpen = true;

  // ---- あてずっぽう ぼうし: まちがえたら ぶんしょうを よみなおして から えらびなおす ----
  late List<int> _wrongCount; // もんだいごとの まちがえた かいすう
  final Set<int> _reread = {}; // よみなおしちゅうの もんだい
  final Map<int, int> _waitMs = {}; // のこり じかん (ms)
  final Map<int, int> _waitTotal = {};
  Timer? _tick;

  // ---- ヒントを つづけて おさせない: つぎの ヒントまで まつ じかん ----
  late List<DateTime> _hintMark; // その もんだいで さいごに ヒントを ひらいた / もんだいを みはじめた じかん
  Timer? _hintTick;
  static int _hintWaitSec(int lv) => lv <= 0 ? 20 : (lv == 1 ? 30 : 45); // 1つめ 20びょう、2つめ 30びょう、3つめ 45びょう

  int _hintLeftMs(int i) {
    final need = _hintWaitSec(_hl[i]) * 1000;
    return max(0, need - DateTime.now().difference(_hintMark[i]).inMilliseconds);
  }

  void _startHintTick() {
    _hintTick ??= Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) {
        _hintTick?.cancel();
        _hintTick = null;
        return;
      }
      var any = false;
      for (var i = 0; i < _items.length; i++) {
        if (!_locked.contains(i) && _hl[i] < _maxHint(i) && _hintLeftMs(i) > 0) any = true;
      }
      if (any) {
        setState(() {});
      } else {
        setState(() {});
        _hintTick?.cancel();
        _hintTick = null;
      }
    });
  }

  static int _waitFor(int n) => min(10, 4 + 2 * (n - 1)) * 1000; // 4, 6, 8, 10びょう

  void _startTick() {
    _tick ??= Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) {
        _tick?.cancel();
        _tick = null;
        return;
      }
      var any = false;
      setState(() {
        for (final k in _waitMs.keys.toList()) {
          final v = _waitMs[k]! - 250;
          if (v > 0) {
            _waitMs[k] = v;
            any = true;
          } else {
            _waitMs[k] = 0;
          }
        }
      });
      if (!any) {
        _tick?.cancel();
        _tick = null;
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _hintTick?.cancel();
    super.dispose();
  }

  // 「せん ばんごう」が ある だんらく
  int _paraOfMark(int mark) {
    for (var p = 0; p < _story.paragraphs.length; p++) {
      for (final seg in _story.paragraphs[p]) {
        if (seg is List && seg[0] == mark) return p;
      }
    }
    return -1;
  }

  List<KokugoItem> get _items => widget.lesson.items;

  @override
  void initState() {
    super.initState();
    _story = DokkaiData.storyOf(widget.lesson);
    _paper = DokkaiData.isPaper(widget.lesson);
    _initState();
    _startHintTick();
  }

  void _initState() {
    _sel = List.filled(_items.length, -1);
    _ext = List.generate(_items.length, (_) => <int>[]);
    _tiles = List.generate(_items.length, (_) => <int>[]);
    _gone = List.generate(_items.length, (_) => <int>{});
    _hl = List.filled(_items.length, 0);
    _hintMark = List.generate(_items.length, (_) => DateTime.now());
    _wrongCount = List.filled(_items.length, 0);
    _reread.clear();
    _waitMs.clear();
    _waitTotal.clear();
  }

  bool _hasTiles(int i) => _items[i].extra['tiles'] != null;
  List<String> _tileList(int i) => (_items[i].extra['tiles'] as List).cast<String>();

  String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  // ---------- ぶんしょうを もじに わける ----------
  List<List<_Tok>> _parse(List<dynamic> segs) {
    final words = <List<_Tok>>[];
    var cur = <_Tok>[];
    var idx = 0;
    void flush() {
      if (cur.isNotEmpty) {
        words.add(cur);
        cur = <_Tok>[];
      }
    }

    for (final seg in segs) {
      var mark = 0;
      String text;
      if (seg is List) {
        mark = seg[0] as int;
        text = seg[1] as String;
      } else {
        text = seg as String;
      }
      if (mark > 0) {
        if (text.isEmpty) {
          cur.add(_Tok('', mark: mark, box: true));
          continue;
        }
        cur.add(_Tok(_circ[mark - 1], mark: mark, label: true));
      }
      var i = 0;
      while (i < text.length) {
        final m = _rubyRe.matchAsPrefix(text, i);
        if (m != null) {
          cur.add(_Tok(m.group(1)!, ruby: m.group(2)!, mark: mark, idx: idx++));
          i = m.end;
          continue;
        }
        final c = text[i];
        if (c == ' ' || c == '　') {
          flush();
          i++;
          continue;
        }
        cur.add(_Tok(c, mark: mark, idx: idx++));
        i++;
      }
    }
    flush();
    return words;
  }

  List<_Tok> _flat(int para) => [
        for (final w in _parse(_story.paragraphs[para]))
          for (final t in w)
            if (t.idx >= 0) t
      ];

  String _extText(int i) {
    if (_hasTiles(i)) {
      final tl = _tileList(i);
      return _tiles[i].map((k) => tl[k]).join();
    }
    final r = _ext[i];
    if (r.isEmpty) return '';
    final lo = r.reduce(min), hi = r.reduce(max);
    final f = _flat(_items[i].extra['para'] as int);
    return f.where((t) => t.idx >= lo && t.idx <= hi).map((t) => t.ch).join();
  }

  List<int> _tileRange(int i) {
    final ans = _items[i].extra['answer'] as String;
    final tl = _tileList(i);
    final used = <int>[];
    for (var c = 0; c < ans.length; c++) {
      final k = [for (var j = 0; j < tl.length; j++) if (tl[j] == ans[c] && !used.contains(j)) j].first;
      used.add(k);
    }
    return used;
  }

  List<int> _findRange(int para, String ans) {
    final f = _flat(para);
    for (var a = 0; a < f.length; a++) {
      var acc = '';
      for (var b = a; b < f.length; b++) {
        acc += f[b].ch;
        if (acc == ans) return [f[a].idx, f[b].idx];
        if (!ans.startsWith(acc)) break;
      }
    }
    return <int>[];
  }

  // ---------- こたえあわせ ----------
  bool _isAnswered(int i) => _items[i].extra['type'] == 'extract'
      ? (_hasTiles(i) ? _tiles[i].isNotEmpty : _ext[i].isNotEmpty)
      : _sel[i] >= 0;

  bool _isCorrect(int i) {
    final e = _items[i].extra;
    if (e['type'] == 'extract') return _extText(i) == (e['answer'] as String);
    return _sel[i] == (e['ans'] as int);
  }

  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    if (_reread.isNotEmpty) {
      _snack(_t(lang, '📖 まず ぶんしょうを よみなおして から、えらびなおそう！',
          '📖 Read the story again first, then choose again!', '📖 Hãy đọc lại đoạn văn trước, rồi chọn lại nhé!'));
      return;
    }
    for (var i = 0; i < _items.length; i++) {
      if (!_isAnswered(i)) {
        _snack(_t(lang, 'まだ こたえて いない もんだいが あるよ', 'Some questions are not answered yet', 'Còn câu chưa trả lời'));
        return;
      }
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    final bad = <int>{for (var i = 0; i < _items.length; i++) if (!_isCorrect(i)) i};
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
    setState(() {
      _wrong = bad;
      // えらぶ もんだいは、あてずっぽうで つづけて えらべない ように「よみなおし」を はさむ
      for (final i in bad) {
        if (_items[i].extra['type'] != 'choice') continue;
        _wrongCount[i]++;
        _sel[i] = -1;
        _reread.add(i);
        _waitTotal[i] = _waitFor(_wrongCount[i]);
        _waitMs[i] = _waitTotal[i]!;
        if (_wrongCount[i] >= 2 && _hl[i] < _wrongCount[i] - 1 && _hl[i] < 2) _hl[i] = _wrongCount[i] - 1;
        _hintMark[i] = DateTime.now(); // まちがえてから かんがえなおす じかんを とる
      }
    });
    _startHintTick();
    if (_reread.isNotEmpty) _startTick();
    final names = (bad.toList()..sort()).map((i) => _items[i].label).join('');
    _snack(_t(lang, 'ちがう もんだいが あるよ：$names  📖 ぶんしょうを ゆっくり よみなおして みよう！',
        'Check these questions: $names. Read the story again slowly!',
        'Câu chưa đúng: $names. Hãy đọc lại đoạn văn thật chậm nhé!'));
  }

  void _onHint() {
    final rs = context.read<RewardService>();
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(full: true, onSelect: (opt) async {
        if (!opt.reveal) {
          HintTips.show(context, context.read<LocaleService>().lang, 'dokkai');
          return;
        }
        var qi = -1;
        for (var i = 0; i < _items.length; i++) {
          if (!_isAnswered(i) || !_isCorrect(i)) {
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
        final e = _items[qi].extra;
        setState(() {
          if (e['type'] == 'extract') {
            if (_hasTiles(qi)) {
              _tiles[qi] = _tileRange(qi);
            } else {
              _ext[qi] = _findRange(e['para'] as int, e['answer'] as String);
            }
          } else {
            _sel[qi] = e['ans'] as int;
          }
          _locked.add(qi);
          _wrong.remove(qi);
          _reread.remove(qi);
        });
        final hs = (e['h'] as List);
        final hm = hs.last as Map;
        final hint = (hm[lang] as String?) ?? (hm['ja'] as String);
        showDialog(
          context: context,
          builder: (ctx) => KidHintDialog(lang: lang, text: '$hint\n${_t(lang, '（${_items[qi].label}の こたえを いれたよ）', '(The answer to ${_items[qi].label} is filled in.)', '(Đã điền đáp án câu ${_items[qi].label}.)')}'),
        );
      }),
    );
  }

  void _onReset() {
    setState(() {
      _initState();
      _locked.clear();
      _wrong = {};
    });
    _startHintTick();
  }

  void _tapTok(int i, int k) {
    if (_locked.contains(i)) return;
    setState(() {
      final r = _ext[i];
      if (r.isEmpty || r.length == 2) {
        _ext[i] = [k];
      } else {
        _ext[i] = [r[0], k];
      }
      _wrong.remove(i);
    });
  }

  // ---------- ぶんしょうの ひょうじ ----------
  Widget _tokW(_Tok t, double fs, {Color? bg, bool underline = false, VoidCallback? onTap}) {
    if (t.label) {
      return Text(t.ch,
          style: TextStyle(fontSize: fs * 0.8, color: _ink, fontWeight: FontWeight.bold, height: 1.3));
    }
    if (t.box) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          border: Border.all(color: _ink, width: 2),
          borderRadius: BorderRadius.circular(4),
          color: Colors.white,
        ),
        child: Text(_circ[t.mark - 1], style: TextStyle(fontSize: fs, color: _ink, fontWeight: FontWeight.bold, height: 1.2)),
      );
    }
    Widget w = Container(
      decoration: BoxDecoration(
        color: bg,
        border: t.mark > 0 ? const Border(bottom: BorderSide(color: _ink, width: 2.5)) : null,
      ),
      child: Text(t.ch, style: TextStyle(fontSize: fs, height: 1.3, color: Colors.black87)),
    );
    if (t.ruby.isNotEmpty) {
      w = Column(mainAxisSize: MainAxisSize.min, children: [
        Text(t.ruby, style: TextStyle(fontSize: fs * 0.45, height: 1.0, color: Colors.black54)),
        w,
      ]);
    }
    if (onTap != null) {
      w = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 2), child: w),
      );
    }
    return w;
  }

  Widget _para(List<dynamic> segs, double fs, {int focus = 0, int? selLo, int? selHi, void Function(int)? onTap}) {
    final words = _parse(segs);
    return Wrap(
      spacing: fs * 0.35,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        for (final w in words)
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final t in w)
                _tokW(
                  t,
                  fs,
                  bg: (selLo != null && selHi != null && t.idx >= selLo && t.idx <= selHi)
                      ? const Color(0xFFFFE082)
                      : (focus > 0 && t.mark == focus ? const Color(0xFFFFF3E0) : null),
                  onTap: (onTap != null && t.idx >= 0) ? () => onTap(t.idx) : null,
                ),
            ],
          ),
      ],
    );
  }

  Widget _storyBody({int focus = 0}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final p in _story.paragraphs)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _para(p, _fs, focus: focus),
        ),
    ]);
  }

  Widget _storyCard(String lang, bool wide) {
    final open = wide || _storyOpen;
    final tr = lang == 'en' ? _story.en : (lang == 'vi' ? _story.vi : const <String>[]);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD81B60), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text('📖 ${_story.title}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ),
          IconButton(
            tooltip: 'A−',
            icon: const Icon(Icons.text_decrease),
            onPressed: _fs > 16 ? () => setState(() => _fs -= 2) : null,
          ),
          IconButton(
            tooltip: 'A+',
            icon: const Icon(Icons.text_increase),
            onPressed: _fs < 30 ? () => setState(() => _fs += 2) : null,
          ),
          if (!wide)
            IconButton(
              icon: Icon(open ? Icons.expand_less : Icons.expand_more),
              onPressed: () => setState(() => _storyOpen = !_storyOpen),
            ),
        ]),
        if (open) ...[
          const Divider(height: 8),
          const SizedBox(height: 6),
          _storyBody(),
          if (tr.isNotEmpty)
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(lang == 'en' ? 'Translation' : 'Dịch nghĩa', style: const TextStyle(fontSize: 14)),
                children: [
                  for (final p in tr)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(p, style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.5)),
                    ),
                ],
              ),
            ),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_t(lang, 'ひらくと ぶんしょうが 見られるよ', 'Tap to open the story', 'Bấm để mở đoạn văn'),
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ),
      ]),
    );
  }

  void _openStory(int focus) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (c, sc) => ListView(
          controller: sc,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(children: [
              Expanded(child: Text('📖 ${_story.title}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
            ]),
            _storyBody(focus: focus),
          ],
        ),
      ),
    );
  }

  Widget _paperBanner(String lang) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEF6C00), width: 2),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('📄', style: TextStyle(fontSize: 34)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            _t(
                lang,
                'プリントの ぶんしょうを よんでから こたえよう！\nせんの ばんごう（①〜⑥）は プリントで さがしてね。わからない ときは 🐻に ヒントを きいてみよう。',
                'Read the passage on your printed sheet first. Find the numbers ①–⑥ on the sheet. If you are stuck, ask the bear for a hint!',
                'Hãy đọc đoạn văn trên tờ đề giấy trước. Tìm các số ①–⑥ trên tờ đề. Nếu bí, hãy xin chú gấu 🐻 gợi ý nhé!'),
            style: const TextStyle(fontSize: 14, height: 1.6, fontWeight: FontWeight.w600),
          ),
        ),
      ]),
    );
  }

  Widget _bubble(String who, Map h, String em, String lang, Color bg) {
    final ja = h['ja'] as String;
    final tr = lang == 'ja' ? null : h[lang] as String?;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(who, style: const TextStyle(fontSize: 36)),
        const SizedBox(width: 6),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: Colors.black12),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (em.isNotEmpty) Text(em, style: const TextStyle(fontSize: 30)),
              RubyText(ja, style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87)),
              if (tr != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(tr, style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.4)),
                ),
            ]),
          ),
        ),
      ]),
    );
  }

  int _maxHint(int i) => (_items[i].extra['type'] == 'extract' && !_hasTiles(i)) ? 2 : 3;

  Future<void> _moreHint(int i) async {
    if (_locked.contains(i)) return;
    final lang = context.read<LocaleService>().lang;
    final left = _hintLeftMs(i);
    if (left > 0) {
      _snack(_t(lang, '🐻 ちょっと まってね。ヒントを よんで、ぶんしょうに もどって じぶんで かんがえよう！（あと ${(left / 1000).ceil()}びょう）',
          '🐻 Wait a moment. Read the hint, go back to the story and think it over! (${(left / 1000).ceil()}s left)',
          '🐻 Chờ một chút nhé. Hãy đọc gợi ý, quay lại đoạn văn và tự suy nghĩ! (còn ${(left / 1000).ceil()} giây)'));
      return;
    }
    if (_hl[i] < 2) {
      setState(() {
        _hl[i]++;
        _hintMark[i] = DateTime.now();
      });
      _startHintTick();
      return;
    }
    final rs = context.read<RewardService>();
    final ok = await HintLadder.commit(rs, hintOptions.first);
    if (!ok) {
      _snack(_t(lang, 'ほしが たりないよ', 'Not enough stars', 'Không đủ sao'));
      return;
    }
    if (!mounted) return;
    final e = _items[i].extra;
    setState(() {
      _hl[i] = 3;
      _hintMark[i] = DateTime.now();
      if (e['type'] == 'extract') {
        final tl = _tileList(i);
        final ans = e['answer'] as String;
        for (var k = 0; k < tl.length; k++) {
          if (!ans.contains(tl[k])) _gone[i].add(k);
        }
        _tiles[i] = _tiles[i].where((k) => !_gone[i].contains(k)).toList();
      } else {
        final a = e['ans'] as int;
        final n = (e['opts'] as List).length;
        final cand = [for (var k = 0; k < n; k++) if (k != a && !_gone[i].contains(k)) k];
        if (cand.isNotEmpty) {
          final k = cand[(DateTime.now().microsecondsSinceEpoch) % cand.length];
          _gone[i].add(k);
          if (_sel[i] == k) _sel[i] = -1;
        }
      }
    });
  }

  Widget _hintArea(int i, String lang) {
    final e = _items[i].extra;
    final hs = (e['h'] as List).cast<Map>();
    final em = (e['em'] as String?) ?? '';
    final lv = _hl[i];
    final extract = e['type'] == 'extract';
    String? label;
    if (!_locked.contains(i) && lv < _maxHint(i)) {
      if (lv == 0) {
        label = _t(lang, '🐻 ヒントを もらう（むりょう）', '🐻 Ask for a hint (free)', '🐻 Xin gợi ý (miễn phí)');
      } else if (lv == 1) {
        label = _t(lang, '🦉 もっと くわしく おしえて（むりょう）', '🦉 More detail (free)', '🦉 Giải thích thêm (miễn phí)');
      } else {
        label = extract
            ? _t(lang, '🍓 ちがう カードを けす（⭐1）', '🍓 Remove wrong cards (⭐1)', '🍓 Bỏ các thẻ sai (⭐1)')
            : _t(lang, '🍓 ちがう こたえに ✕を つける（⭐1）', '🍓 Cross out a wrong answer (⭐1)', '🍓 Gạch một đáp án sai (⭐1)');
      }
    }
    final leftMs = label == null ? 0 : _hintLeftMs(i);
    final waiting = leftMs > 0;
    final totalMs = _hintWaitSec(lv) * 1000;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (lv >= 1) _bubble('🐻', hs[0], em, lang, const Color(0xFFE8F5E9)),
      if (lv >= 2) _bubble('🦉', hs[1], '', lang, const Color(0xFFE3F2FD)),
      // 「こたえる」を 1かい おして から ヒントの ボタンが でる
      if (label != null && HintLadder.tries >= 1)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFB74D)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                lv == 0
                    ? _t(lang, '💡 ヒントは ひとつずつ。まず ぶんしょうを よみなおして、じぶんで かんがえて みよう。',
                        '💡 Hints come one at a time. First read the story again and think by yourself.',
                        '💡 Gợi ý được mở từng bước. Hãy đọc lại đoạn văn và tự suy nghĩ trước nhé.')
                    : _t(lang, '💡 ヒントを よんだら、ぶんしょうに もどって たしかめよう。かんがえて から つぎの ヒントへ。',
                        '💡 After reading the hint, go back to the story and check. Think first, then ask for the next hint.',
                        '💡 Đọc gợi ý xong, hãy quay lại đoạn văn để kiểm tra. Suy nghĩ rồi mới xin gợi ý tiếp theo.'),
                style: const TextStyle(fontSize: 12, color: Color(0xFFE65100), height: 1.4),
              ),
              if (waiting) ...[
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: 1 - (leftMs / totalMs).clamp(0.0, 1.0).toDouble(),
                    backgroundColor: Colors.white,
                    color: const Color(0xFFFFB74D),
                  ),
                ),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: OutlinedButton(
                    onPressed: waiting ? null : () => _moreHint(i),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      side: BorderSide(color: waiting ? Colors.grey : const Color(0xFFD81B60)),
                    ),
                    child: Text(
                      waiting
                          ? _t(lang, '⏳ かんがえよう… あと ${(leftMs / 1000).ceil()}びょう',
                              '⏳ Think it over… ${(leftMs / 1000).ceil()}s left', '⏳ Hãy suy nghĩ… còn ${(leftMs / 1000).ceil()} giây')
                          : label,
                      style: TextStyle(
                          fontSize: 13,
                          color: waiting ? Colors.grey : const Color(0xFFD81B60),
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
    ]);
  }

  // ---------- もんだい ----------
  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    final l = widget.lesson;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFD81B60),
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
          child: LayoutBuilder(builder: (context, c) {
            final wide = c.maxWidth >= 900;
            final qs = <Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(l.question[lang] ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
              for (var i = 0; i < _items.length; i++) _question(i, lang, wide),
            ];
            if (_paper) {
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(padding: const EdgeInsets.all(12), children: [_paperBanner(lang), ...qs]),
                ),
              );
            }
            if (wide) {
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 5, child: ListView(padding: const EdgeInsets.all(12), children: [_storyCard(lang, true)])),
                Expanded(flex: 5, child: ListView(padding: const EdgeInsets.fromLTRB(0, 12, 12, 12), children: qs)),
              ]);
            }
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(padding: const EdgeInsets.all(12), children: [_storyCard(lang, false), ...qs]),
              ),
            );
          }),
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
                backgroundColor: const Color(0xFFD81B60),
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

  Widget _question(int i, String lang, bool wide) {
    final e = _items[i].extra;
    final q = e['q'] as Map;
    final extract = e['type'] == 'extract';
    final wrong = _wrong.contains(i);
    final locked = _locked.contains(i);
    final ctx = e['ctx'] as String?;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: wrong ? Colors.orange : (locked ? Colors.green : Colors.grey.shade300),
          width: wrong ? 3 : 2,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_items[i].label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        RubyText(q['ja'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.6, color: Colors.black87)),
        if (lang != 'ja')
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(q[lang] as String? ?? '', style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.4)),
          ),
        if (ctx != null)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(8)),
            child: RubyText('「$ctx」', style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87)),
          ),
        const SizedBox(height: 8),
        if (extract)
          _extractBody(i, e)
        else if (_reread.contains(i))
          _rereadPanel(i, e, lang)
        else
          _choiceBody(i, e),
        _hintArea(i, lang),
        if (!wide && !_paper)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _openStory(e['mark'] as int),
              icon: const Icon(Icons.menu_book, size: 18),
              label: Text(_t(lang, 'ぶんしょうを 見る', 'Open story', 'Xem đoạn văn')),
            ),
          ),
      ]),
    );
  }

  // まちがえた あとの「よみなおし」カード。ぶんしょうの ヒントの ちかくを ここに だす。
  Widget _rereadPanel(int i, Map<String, dynamic> e, String lang) {
    final mark = e['mark'] as int;
    final p = _paraOfMark(mark);
    final remain = _waitMs[i] ?? 0;
    final total = _waitTotal[i] ?? 4000;
    final ready = remain <= 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFB300), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('🐻', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _t(
                  lang,
                  'もういちど、ぶんしょうを ゆっくり よんでみよう。\nこたえの ヒントは、ぶんしょうの なかに かくれているよ！',
                  'Let\'s read the story slowly once more.\nThe clue to the answer is hidden in the story!',
                  'Hãy đọc lại đoạn văn thật chậm nhé.\nManh mối của đáp án nằm ngay trong đoạn văn đó!'),
              style: const TextStyle(fontSize: 15, height: 1.6, fontWeight: FontWeight.bold, color: Color(0xFF5D4037)),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        if (_paper)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Text(
              _t(
                  lang,
                  '📄 プリントの「${_circ[mark - 1]}」の ところと、そのまえの ぶんを よみなおそう。',
                  '📄 Re-read the part marked 「${_circ[mark - 1]}」 on the sheet and the sentences before it.',
                  '📄 Đọc lại chỗ có số 「${_circ[mark - 1]}」 trên tờ đề và các câu ngay phía trước.'),
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
          )
        else if (p >= 0)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (p > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _para(_story.paragraphs[p - 1], _fs),
                ),
              _para(_story.paragraphs[p], _fs, focus: mark),
            ]),
          ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ready ? 1.0 : max(0.0, min(1.0, 1 - remain / total)),
            minHeight: 8,
            backgroundColor: Colors.grey.shade300,
            color: ready ? const Color(0xFF43A047) : const Color(0xFFFFB300),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: ready ? () => setState(() => _reread.remove(i)) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF43A047),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: Text(
              ready
                  ? _t(lang, '👍 よんだよ！ えらびなおす', '👍 I read it! Choose again', '👍 Đọc xong rồi! Chọn lại')
                  : _t(lang, '📖 ゆっくり よんでいます…', '📖 Reading slowly…', '📖 Đang đọc chậm…'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _choiceBody(int i, Map<String, dynamic> e) {
    final opts = (e['opts'] as List).cast<String>();
    return Column(children: [
      for (var k = 0; k < opts.length; k++)
        if (_gone[i].contains(k))
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              const Text('✕', style: TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.bold)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(opts[k].replaceAll(RegExp(r'《[^》]*》'), ''),
                    style: const TextStyle(fontSize: 16, color: Colors.black38, decoration: TextDecoration.lineThrough)),
              ),
            ]),
          )
        else
        GestureDetector(
          onTap: _locked.contains(i)
              ? null
              : () => setState(() {
                    _sel[i] = k;
                    _wrong.remove(i);
                  }),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _sel[i] == k ? const Color(0xFFFFF3E0) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _sel[i] == k ? const Color(0xFFEF6C00) : Colors.grey.shade400,
                width: _sel[i] == k ? 3 : 1.5,
              ),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_kana[k], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(width: 10),
              Expanded(child: RubyText(opts[k], style: const TextStyle(fontSize: 17, height: 1.5))),
              if (_sel[i] == k) const Text('○', style: TextStyle(fontSize: 22, color: _ink, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
    ]);
  }

  Widget _tileWrap(int i) {
    final tl = _tileList(i);
    final ans = _items[i].extra['answer'] as String;
    return Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
      for (var k = 0; k < tl.length; k++)
        if (!_gone[i].contains(k))
          GestureDetector(
            onTap: (_locked.contains(i) || _tiles[i].contains(k) || _tiles[i].length >= ans.length)
                ? null
                : () => setState(() {
                      _tiles[i] = [..._tiles[i], k];
                      _wrong.remove(i);
                    }),
            child: Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _tiles[i].contains(k) ? Colors.grey.shade300 : const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFEF6C00), width: 2),
              ),
              child: Text(tl[k],
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _tiles[i].contains(k) ? Colors.black26 : Colors.black87)),
            ),
          ),
    ]);
  }

  Widget _extractBody(int i, Map<String, dynamic> e) {
    final ans = e['answer'] as String;
    final text = _extText(i);
    final n = max(ans.length, text.length);
    final r = _ext[i];
    final lo = r.isEmpty ? null : r.reduce(min);
    final hi = r.isEmpty ? null : r.reduce(max);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 6, runSpacing: 6, children: [
        RubyText(e['head'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (var k = 0; k < n; k++)
            Container(
              width: 30,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                border: Border.all(color: k >= ans.length ? Colors.red : Colors.black87, width: 1.5),
              ),
              child: Text(k < text.length ? text[k] : '',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
            ),
        ]),
        RubyText(e['tail'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: _hasTiles(i)
            ? _tileWrap(i)
            : _para(_story.paragraphs[e['para'] as int], max(_fs, 20),
                selLo: lo, selHi: hi, onTap: (k) => _tapTok(i, k)),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: _locked.contains(i)
              ? null
              : () => setState(() {
                    if (_hasTiles(i)) {
                      if (_tiles[i].isNotEmpty) _tiles[i].removeLast();
                    } else {
                      _ext[i] = <int>[];
                    }
                    _wrong.remove(i);
                  }),
          icon: const Icon(Icons.backspace_outlined, size: 18),
          label: Text(_hasTiles(i) ? '1もじ もどす' : 'けす'),
        ),
      ),
    ]);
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
