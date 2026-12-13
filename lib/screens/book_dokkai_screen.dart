import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book_dokkai.dart';
import '../services/cheer.dart';
import '../services/hint_tips.dart';
import '../services/locale_service.dart';
import '../services/progress_service.dart';
import '../services/reward_service.dart';
import '../widgets/elapsed_timer.dart';
import '../widgets/hint_dialog.dart';
import '../widgets/ruby_text.dart';
import 'reward_screen.dart';

// 本の ような どっかい (「こわれた1000の楽器」など)。
// パソコンでも とけるよう、「かく」かわりに えらぶ・ならべる・ひらがなひょうから えらぶ。
// ちがう ときは「ちがう ところが ある」と、まちがえた もんだいの ばんごうだけ しらせる。
// ヒント①は おはなしの たいせつな ところを ひからせる。
class BookDokkaiScreen extends StatefulWidget {
  final BookDokkai lesson;
  const BookDokkaiScreen({super.key, required this.lesson});

  @override
  State<BookDokkaiScreen> createState() => _BookDokkaiScreenState();
}

class _BookDokkaiScreenState extends State<BookDokkaiScreen> {
  static final RegExp _ruby = RegExp(r'([一-鿿々]+)《([^》]+)》');
  static const Color _hlColor = Color(0xFFFFF176);

  final Map<String, String?> _s1 = {}; // feel: きもち
  final Map<String, String?> _s2 = {}; // feel: りゆう
  final Map<String, List<String>> _ext = {}; // extract: ひらがな
  final Map<String, String?> _ch = {}; // choice
  final Map<String, List<String>> _arr = {}; // arrange
  final Map<String, List<Set<String>>> _bld = {}; // build
  final Set<String> _locked = {}; // ヒントで こたえを みた もんだい
  Set<String> _wrong = {};
  String? _hl; // いま ひからせて いる グループ
  double _fs = 18;
  bool _showTr = true;
  int _tries = 0;
  late final List<GlobalKey> _pKeys;

  BookDokkai get _l => widget.lesson;

  // ひからせる グループ (カンマで ふくすう) と ぶんしょうの グループが 1つでも かさなれば ひからせる
  bool _isOn(String? segHl) {
    final h = _hl;
    if (h == null || segHl == null) return false;
    final a = h.split(',');
    return segHl.split(',').any(a.contains);
  }

  @override
  void initState() {
    super.initState();
    _pKeys = List<GlobalKey>.generate(_l.paras.length, (_) => GlobalKey());
  }

  String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.orange,
      duration: const Duration(seconds: 4),
    ));
  }

  // ---------- じょうたい ----------
  List<String> _extOf(BookQ q) => _ext.putIfAbsent(q.id, () => List<String>.filled(q.answer.length, ''));
  List<String> _arrOf(BookQ q) => _arr.putIfAbsent(q.id, () => <String>[]);
  List<Set<String>> _bldOf(BookQ q) => _bld.putIfAbsent(q.id, () => [for (final _ in q.frames) <String>{}]);

  void _set(BookQ q, VoidCallback fn) {
    setState(() {
      fn();
      _wrong.remove(q.id);
    });
  }

  BookOpt? _find(List<BookOpt> list, String? id) {
    if (id == null) return null;
    for (final o in list) {
      if (o.id == id) return o;
    }
    return null;
  }

  bool _answered(BookQ q) {
    switch (q.kind) {
      case 'feel':
        return _s1[q.id] != null && _s2[q.id] != null;
      case 'extract':
        return _extOf(q).every((c) => c.isNotEmpty);
      case 'choice':
        return _ch[q.id] != null;
      case 'arrange':
        return _arrOf(q).isNotEmpty;
      case 'build':
        return _bldOf(q).every((s) => s.isNotEmpty);
    }
    return false;
  }

  bool _correct(BookQ q) {
    switch (q.kind) {
      case 'feel':
        final f = _find(q.opts, _s1[q.id]);
        final r = _find(q.opts2, _s2[q.id]);
        return f != null && r != null && f.ok && r.ok;
      case 'extract':
        return _extOf(q).join() == q.answer;
      case 'choice':
        return q.opts.any((o) => o.ok && o.id == _ch[q.id]);
      case 'arrange':
        final a = _arrOf(q);
        bool same(List<String> x) {
          if (a.length != x.length) return false;
          for (var i = 0; i < a.length; i++) {
            if (a[i] != x[i]) return false;
          }
          return true;
        }
        return same(q.order) || q.alsoOk.any(same);
      case 'build':
        final sets = _bldOf(q);
        for (var i = 0; i < q.frames.length; i++) {
          for (final id in sets[i]) {
            final o = _find(q.frames[i].opts, id);
            if (o == null || !o.ok) return false;
          }
        }
        return true;
    }
    return false;
  }

  void _reveal(BookQ q) {
    switch (q.kind) {
      case 'feel':
        _s1[q.id] = q.opts.firstWhere((o) => o.ok).id;
        _s2[q.id] = q.opts2.firstWhere((o) => o.ok).id;
        break;
      case 'extract':
        final l = _extOf(q);
        for (var i = 0; i < l.length; i++) {
          l[i] = q.answer[i];
        }
        break;
      case 'choice':
        _ch[q.id] = q.opts.firstWhere((o) => o.ok).id;
        break;
      case 'arrange':
        _arr[q.id] = List<String>.from(q.order);
        break;
      case 'build':
        final sets = _bldOf(q);
        for (var i = 0; i < q.frames.length; i++) {
          sets[i]
            ..clear()
            ..add(q.frames[i].opts.firstWhere((o) => o.ok).id);
        }
        break;
    }
    _locked.add(q.id);
    _wrong.remove(q.id);
  }

  void _resetAll() {
    setState(() {
      _s1.clear();
      _s2.clear();
      _ext.clear();
      _ch.clear();
      _arr.clear();
      _bld.clear();
      _locked.clear();
      _wrong = {};
      _hl = null;
    });
  }

  bool _started(BookQ q) => _bldOf(q).any((s) => s.isNotEmpty);

  String _labels(Iterable<BookQ> qs) => qs.map((q) => q.label).join('・');

  // ---------- こたえあわせ ----------
  Future<void> _onCheck() async {
    final lang = context.read<LocaleService>().lang;
    final req = _l.qs.where((q) => !q.optional).toList();
    final missing = req.where((q) => !_answered(q)).toList();
    if (missing.isNotEmpty) {
      // ぜんぶ こたえる まえでも ヒントの ボタンは つかえる ように する (こたえを みる ズルには ならない)
      if (HintLadder.tries < 1) {
        HintLadder.tries = 1;
        HintLadder.version.value++;
      }
      _snack(_t(
          lang,
          'まだ こたえて いない もんだいが あるよ: ${_labels(missing)}',
          'Some questions are not answered yet: ${_labels(missing)}',
          'Còn câu chưa trả lời: ${_labels(missing)}'));
      return;
    }
    _tries++;
    Cheer.onWrong(context, _tries);
    // レベルアップは やらなくても よい。でも はじめたら ぜんぶの わくを うめて ただしく しよう
    final bonusQs = _l.qs.where((q) => q.optional && _started(q)).toList();
    final wrongQs = [
      for (final q in _l.qs)
        if (!q.optional ? !_correct(q) : (_started(q) && !(_answered(q) && _correct(q)))) q,
    ];
    setState(() => _wrong = {for (final q in wrongQs) q.id});
    if (wrongQs.isEmpty) {
      final bonus = bonusQs.length;
      final stars = RewardService.calcStars(_tries);
      final rs = context.read<RewardService>();
      final ps = context.read<ProgressService>();
      await rs.addReward(stars + (HintLadder.revealedAnswer ? 0 : bonus));
      await ps.markCompleted(_l.id);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => RewardScreen(tries: _tries, starsEarned: stars + (HintLadder.revealedAnswer ? 0 : bonus))),
      );
      return;
    }
    final onlyBonus = wrongQs.every((q) => q.optional);
    _snack(onlyBonus
        ? _t(
            lang,
            'レベルアップに ちがう ところが あるよ: ${_labels(wrongQs)}。なおすか、「やめる」を おしてね',
            'Something is wrong in the level-up: ${_labels(wrongQs)}. Fix it or press "Skip"',
            'Phần level up có chỗ chưa đúng: ${_labels(wrongQs)}. Hãy sửa hoặc bấm "Bỏ qua"')
        : _t(
            lang,
            'ちがう ところが あるよ: ${_labels(wrongQs)}。もういちど たしかめよう',
            'Something is wrong: ${_labels(wrongQs)}. Check again',
            'Có chỗ chưa đúng: ${_labels(wrongQs)}. Hãy kiểm tra lại nhé'));
  }

  // ---------- ヒント ----------
  Future<BookQ?> _pickQ(String title, {bool reveal = false}) {
    return showDialog<BookQ>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title, style: const TextStyle(fontSize: 18)),
        children: [
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            for (final q in _l.qs)
              if (!(reveal && q.optional))
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, q),
                  child: Text(q.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
          ]),
        ],
      ),
    );
  }

  Future<void> _freeHint(BookQ q, String lang) async {
    HintLadder.tipSeen = true;
    setState(() => _hl = q.hl);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToHl());
    await showDialog(
      context: context,
      builder: (_) => KidHintDialog(lang: lang, text: q.hint[lang] ?? q.hint['ja'] ?? ''),
    );
    if (mounted) _scrollToHl();
  }

  void _scrollToHl() {
    if (_hl == null) return;
    for (var i = 0; i < _l.paras.length; i++) {
      final hit = _l.paras[i].segs.any((s) => _isOn(s.hl));
      if (!hit) continue;
      final c = _pKeys[i].currentContext;
      if (c != null) {
        Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 400), alignment: 0.15);
      }
      return;
    }
  }

  void _onHint() {
    final lang = context.read<LocaleService>().lang;
    showDialog(
      context: context,
      builder: (_) => HintDialog(
        full: true,
        animatable: false,
        onSelect: (opt) async {
          final title = opt.reveal
              ? _t(lang, 'どの もんだいの こたえを みる？', 'Which answer do you want to see?', 'Con muốn xem đáp án câu nào?')
              : _t(lang, 'どの もんだいの ヒントを みる？', 'Which question do you want a hint for?', 'Con muốn xem gợi ý câu nào?');
          final q = await _pickQ(title, reveal: opt.reveal);
          if (q == null || !mounted) return;
          if (!opt.reveal) {
            await _freeHint(q, lang);
            return;
          }
          final rs = context.read<RewardService>();
          final before = HintLadder.penaltyCharged;
          final okc = await HintLadder.commit(rs, opt);
          if (!okc || !mounted) return;
          final lost = HintLadder.lastLost;
          final justCharged = HintLadder.penaltyCharged && !before;
          setState(() {
            _reveal(q);
            _hl = q.hl;
          });
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToHl());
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

  // ---------- ひらがな ひょう ----------
  Future<String?> _pickKana() {
    const tabs = <List<String>>[
      ['あいうえお', 'かきくけこ', 'さしすせそ', 'たちつてと', 'なにぬねの', 'はひふへほ', 'まみむめも', 'や　ゆ　よ', 'らりるれろ', 'わ　を　ん'],
      ['がぎぐげご', 'ざじずぜぞ', 'だぢづでど', 'ばびぶべぼ', 'ぱぴぷぺぽ'],
      ['っゃゅょー', 'ぁぃぅぇぉ'],
    ];
    final lang = context.read<LocaleService>().lang;
    final names = [
      _t(lang, 'ふつう', 'Basic', 'Cơ bản'),
      _t(lang, 'にごる・はねる', 'Voiced', 'Âm đục'),
      _t(lang, 'ちいさい もじ・ー', 'Small / long', 'Chữ nhỏ'),
    ];
    var tab = 0;
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => Dialog(
          backgroundColor: const Color(0xFFFFFDE7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(_t(lang, 'どの もじ？', 'Which letter?', 'Chữ nào?'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(spacing: 6, children: [
                for (var i = 0; i < tabs.length; i++)
                  ChoiceChip(
                    label: Text(names[i]),
                    selected: tab == i,
                    onSelected: (_) => setD(() => tab = i),
                  ),
              ]),
              const SizedBox(height: 8),
              for (final row in tabs[tab])
                Row(mainAxisSize: MainAxisSize.min, children: [
                  for (final ch in row.split(''))
                    Padding(
                      padding: const EdgeInsets.all(2),
                      child: SizedBox(
                        width: 46,
                        height: 46,
                        child: ch == '　'
                            ? const SizedBox.shrink()
                            : ElevatedButton(
                                style: ElevatedButton.styleFrom(padding: EdgeInsets.zero),
                                onPressed: () => Navigator.pop(ctx, ch),
                                child: Text(ch, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                              ),
                      ),
                    ),
                ]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                OutlinedButton(onPressed: () => Navigator.pop(ctx, ''), child: Text(_t(lang, '消す', 'Clear', 'Xóa'))),
                const SizedBox(width: 12),
                TextButton(onPressed: () => Navigator.pop(ctx), child: Text(_t(lang, 'とじる', 'Close', 'Đóng'))),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  // ---------- おはなし ----------
  List<InlineSpan> _segSpans(BookSeg s, TextStyle base) {
    final on = _isOn(s.hl);
    final out = <InlineSpan>[];
    if (s.mark != null) {
      out.add(TextSpan(text: s.mark, style: base.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFFD32F2F))));
    }
    final style = base.copyWith(
      backgroundColor: on ? _hlColor : null,
      decoration: s.mark != null ? TextDecoration.underline : null,
    );
    final text = s.text;
    var last = 0;
    for (final m in _ruby.allMatches(text)) {
      if (m.start > last) out.add(TextSpan(text: text.substring(last, m.start), style: style));
      out.add(WidgetSpan(
        alignment: PlaceholderAlignment.bottom,
        child: Container(
          color: on ? _hlColor : null,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(m.group(2)!,
                style: TextStyle(fontSize: (base.fontSize ?? 18) * 0.45, height: 1.0, color: Colors.black54)),
            Text(m.group(1)!, style: base.copyWith(height: 1.3)),
          ]),
        ),
      ));
      last = m.end;
    }
    if (last < text.length) out.add(TextSpan(text: text.substring(last), style: style));
    return out;
  }

  Widget _para(int i, String lang) {
    final p = _l.paras[i];
    final base = TextStyle(fontSize: _fs, height: 1.9, color: Colors.black87);
    final tr = lang == 'en' ? p.en : (lang == 'vi' ? p.vi : '');
    return Container(
      key: _pKeys[i],
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text.rich(TextSpan(children: [for (final s in p.segs) ..._segSpans(s, base)])),
        if (_showTr && tr.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(tr, style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.4)),
          ),
      ]),
    );
  }

  Widget _storyCol(String lang) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
          child: Text('📖 ${_l.title[lang] ?? _l.title['ja'] ?? ''}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        ),
        IconButton(
          tooltip: 'A−',
          onPressed: _fs > 14 ? () => setState(() => _fs -= 2) : null,
          icon: const Text('A−', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        IconButton(
          tooltip: 'A+',
          onPressed: _fs < 28 ? () => setState(() => _fs += 2) : null,
          icon: const Text('A+', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        if (lang != 'ja')
          IconButton(
            tooltip: _t(lang, 'ほんやく', 'Translation', 'Bản dịch'),
            onPressed: () => setState(() => _showTr = !_showTr),
            icon: Icon(Icons.translate, color: _showTr ? const Color(0xFF3F51B5) : Colors.grey),
          ),
        if (_hl != null)
          IconButton(
            tooltip: _t(lang, 'ひかりを けす', 'Clear highlight', 'Tắt tô sáng'),
            onPressed: () => setState(() => _hl = null),
            icon: const Icon(Icons.highlight_off, color: Colors.orange),
          ),
      ]),
      const SizedBox(height: 4),
      for (var i = 0; i < _l.paras.length; i++) _para(i, lang),
      const SizedBox(height: 4),
      Text(_l.credit, style: const TextStyle(fontSize: 11, color: Colors.black45, height: 1.4)),
    ]);
  }

  // ---------- もんだい ----------
  Widget _chip(BookOpt o, String lang, {required bool sel, VoidCallback? onTap, String prefix = '', bool locked = false}) {
    final sub = lang == 'en' ? o.en : (lang == 'vi' ? o.vi : '');
    return Material(
      color: sel ? (locked ? const Color(0xFFC8E6C9) : const Color(0xFFBBDEFB)) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: sel ? const Color(0xFF1565C0) : Colors.grey.shade400, width: sel ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            RubyText('$prefix${o.ja}',
                style: TextStyle(fontSize: 16, height: 1.4, fontWeight: sel ? FontWeight.bold : FontWeight.normal, color: Colors.black87)),
            if (sub.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(sub, style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.3)),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _full(Widget w) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: SizedBox(width: double.infinity, child: w),
      );

  Widget _sec(String text) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 6),
        child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF455A64))),
      );

  Widget _preview(String lang, String text) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_t(lang, 'あなたの こたえ', 'Your answer', 'Câu trả lời của con'),
              style: const TextStyle(fontSize: 11, color: Colors.black54)),
          const SizedBox(height: 2),
          RubyText(text, style: const TextStyle(fontSize: 16, height: 1.6, fontWeight: FontWeight.bold)),
        ]),
      );

  Widget _feelBody(BookQ q, String lang) {
    final lock = _locked.contains(q.id);
    final f = _find(q.opts, _s1[q.id]);
    final r = _find(q.opts2, _s2[q.id]);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sec(q.labelA?[lang] ?? q.labelA?['ja'] ?? ''),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final o in q.opts)
          _chip(o, lang,
              sel: _s1[q.id] == o.id, locked: lock, onTap: lock ? null : () => _set(q, () => _s1[q.id] = o.id)),
      ]),
      const SizedBox(height: 8),
      _sec(q.labelB?[lang] ?? q.labelB?['ja'] ?? ''),
      for (final o in q.opts2)
        _full(_chip(o, lang,
            sel: _s2[q.id] == o.id, locked: lock, onTap: lock ? null : () => _set(q, () => _s2[q.id] = o.id))),
      if (f != null && r != null) _preview(lang, '${r.ja}、${f.ja} 気もち。'),
    ]);
  }

  Widget _extractBody(BookQ q, String lang) {
    final lock = _locked.contains(q.id);
    final cur = _extOf(q);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        for (var i = 0; i < cur.length; i++)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: lock
                  ? null
                  : () async {
                      final c = await _pickKana();
                      if (c == null || !mounted) return;
                      _set(q, () => cur[i] = c);
                    },
              child: Container(
                width: 58,
                height: 62,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: lock ? const Color(0xFFC8E6C9) : Colors.white,
                  border: Border.all(color: Colors.black87, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(cur[i], style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
              ),
            ),
          ),
      ]),
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          _t(lang, 'ますを タップして ひらがなを えらぼう', 'Tap a box and choose a hiragana', 'Chạm vào ô rồi chọn chữ hiragana'),
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ),
    ]);
  }

  Widget _choiceBody(BookQ q, String lang) {
    final lock = _locked.contains(q.id);
    return Column(children: [
      for (final o in q.opts)
        _full(_chip(o, lang,
            prefix: 'アイウエ'.contains(o.id) ? '${o.id}　' : '',
            sel: _ch[q.id] == o.id,
            locked: lock,
            onTap: lock ? null : () => _set(q, () => _ch[q.id] = o.id))),
    ]);
  }

  // 「。」で おわる かけらの あとには「、」を いれない
  String _joinPieces(List<String> list) {
    final b = StringBuffer();
    for (var i = 0; i < list.length; i++) {
      if (i > 0 && !list[i - 1].endsWith('。')) b.write('、');
      b.write(list[i]);
    }
    return b.toString();
  }

  int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

  // かけらの ならびで こたえが わからない よう、きまった ならびで ばらばらに みせる
  List<BookOpt> _scrambled(List<BookOpt> list) {
    final n = list.length;
    if (n < 3) return list;
    var s = 3;
    for (final c in const [3, 5, 7, 2, 4]) {
      if (c < n && _gcd(c, n) == 1) {
        s = c;
        break;
      }
    }
    return [for (var i = 0; i < n; i++) list[(i * s + 2) % n]];
  }

  Widget _arrangeBody(BookQ q, String lang) {
    final lock = _locked.contains(q.id);
    final placed = _arrOf(q);
    final bank = [for (final o in _scrambled(q.opts)) if (!placed.contains(o.id)) o];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sec(_t(lang, 'ここに じゅんばんに ならべよう (タップで もどす)', 'Arrange them here in order (tap to remove)', 'Sắp xếp theo thứ tự ở đây (chạm để bỏ ra)')),
      Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F8E9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.green.shade300, width: 2),
        ),
        child: placed.isEmpty
            ? Text(_t(lang, '(まだ ならべて いないよ)', '(nothing yet)', '(chưa sắp gì cả)'),
                style: const TextStyle(color: Colors.black38))
            : Wrap(spacing: 6, runSpacing: 6, children: [
                for (final id in placed)
                  _chip(_find(q.opts, id)!, lang,
                      sel: true, locked: lock, onTap: lock ? null : () => _set(q, () => placed.remove(id))),
              ]),
      ),
      _sec(_t(lang, 'ことばの かけら', 'Word pieces', 'Các mảnh câu')),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final o in bank) _chip(o, lang, sel: false, onTap: lock ? null : () => _set(q, () => placed.add(o.id))),
      ]),
      if (placed.isNotEmpty) _preview(lang, _joinPieces([for (final id in placed) _find(q.opts, id)!.ja])),
    ]);
  }

  Widget _buildBody(BookQ q, String lang) {
    final lock = _locked.contains(q.id);
    final sets = _bldOf(q);
    final done = sets.every((s) => s.isNotEmpty);
    final paragraph = [
      for (var i = 0; i < q.frames.length; i++)
        for (final o in q.frames[i].opts)
          if (sets[i].contains(o.id)) o.ja,
    ].join('');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        _t(lang, 'どの わくからも 1つ いじょう えらぼう (1つの わくで ${q.maxPick}つ まで)',
            'Choose at least one from every frame (up to ${q.maxPick} per frame)',
            'Chọn ít nhất 1 ở mỗi khung (tối đa ${q.maxPick} ở mỗi khung)'),
        style: const TextStyle(fontSize: 12, color: Colors.black54),
      ),
      for (var i = 0; i < q.frames.length; i++) ...[
        _sec(q.frames[i].label[lang] ?? q.frames[i].label['ja'] ?? ''),
        for (final o in q.frames[i].opts)
          _full(_chip(o, lang,
              sel: sets[i].contains(o.id),
              locked: lock,
              onTap: lock
                  ? null
                  : () {
                      if (sets[i].contains(o.id)) {
                        _set(q, () => sets[i].remove(o.id));
                      } else if (sets[i].length >= q.maxPick) {
                        _snack(_t(lang, '1つの わくで えらべる のは ${q.maxPick}つ までだよ', 'Up to ${q.maxPick} per frame',
                            'Mỗi khung chỉ chọn tối đa ${q.maxPick}'));
                      } else {
                        _set(q, () => sets[i].add(o.id));
                      }
                    })),
      ],
      if (done) _preview(lang, paragraph),
    ]);
  }

  Widget _card(BookQ q, String lang) {
    final locked = _locked.contains(q.id);
    final wrong = _wrong.contains(q.id);
    Widget body;
    switch (q.kind) {
      case 'feel':
        body = _feelBody(q, lang);
        break;
      case 'extract':
        body = _extractBody(q, lang);
        break;
      case 'choice':
        body = _choiceBody(q, lang);
        break;
      case 'arrange':
        body = _arrangeBody(q, lang);
        break;
      default:
        body = _buildBody(q, lang);
    }
    final tr = lang == 'ja' ? '' : (q.prompt[lang] ?? '');
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: locked ? Colors.green : (wrong ? Colors.orange : Colors.grey.shade300), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
                color: q.optional ? const Color(0xFF7E57C2) : const Color(0xFFBF5B3A), borderRadius: BorderRadius.circular(8)),
            child: Text(q.label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          ),
          if (q.optional)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                _t(lang, 'できたら ⭐ ボーナス！(やらなくても OK)', 'Bonus ⭐ if you can! (optional)', 'Làm được sẽ có thêm ⭐! (không bắt buộc)'),
                style: const TextStyle(fontSize: 12, color: Color(0xFF7E57C2), fontWeight: FontWeight.bold),
              ),
            ),
          const Spacer(),
          if (q.optional && _started(q))
            TextButton(
              onPressed: () => setState(() {
                for (final x in _bldOf(q)) {
                  x.clear();
                }
                _wrong.remove(q.id);
              }),
              child: Text(_t(lang, 'やめる', 'Skip', 'Bỏ qua')),
            ),
          if (wrong) const Icon(Icons.error_outline, color: Colors.orange),
          if (locked) const Icon(Icons.lightbulb, color: Colors.amber),
        ]),
        const SizedBox(height: 6),
        RubyText(q.prompt['ja'] ?? '', style: const TextStyle(fontSize: 16, height: 1.6, fontWeight: FontWeight.bold, color: Colors.black87)),
        if (tr.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 2),
            child: Text(tr, style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.4)),
          ),
        const SizedBox(height: 8),
        body,
      ]),
    );
  }

  Widget _questionsCol(String lang) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(_l.intro[lang] ?? _l.intro['ja'] ?? '',
            style: const TextStyle(fontSize: 13, color: Colors.black54), textAlign: TextAlign.center),
      ),
      for (final q in _l.qs) _card(q, lang),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF5C6BC0),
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
        Expanded(
          child: LayoutBuilder(builder: (context, c) {
            final wide = c.maxWidth >= 900;
            if (wide) {
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  flex: 5,
                  child: Container(
                    color: Colors.white,
                    child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), child: _storyCol(lang)),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), child: _questionsCol(lang)),
                ),
              ]);
            }
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                      child: _storyCol(lang),
                    ),
                    _questionsCol(lang),
                  ]),
                ),
              ),
            );
          }),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          color: Colors.white,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _ToolBtn(icon: Icons.refresh, label: 'リセット', color: Colors.red, onTap: _resetAll),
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
