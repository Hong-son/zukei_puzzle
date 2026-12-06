import 'dart:async';
import 'package:flutter/material.dart';

// ことばの いみを「うごく え」で おしえる (えもじで つくった 3コマの ミニ アニメ)。
// 1コマに つき 1つの せつめい (cap) が でる。

class SceneActor {
  final String id;
  final String e; // えもじ
  final double x; // 0..1 (よこ)
  final double y; // 0..1 (たて)
  final double s; // おおきさ
  final String? say; // ふきだし
  final double op; // 0..1 (とうめいど)
  const SceneActor(this.id, this.e, this.x, this.y, {this.s = 46, this.say, this.op = 1.0});
}

class SceneFrame {
  final Map<String, String> cap;
  final List<SceneActor> actors;
  const SceneFrame(this.cap, this.actors);
}

Map<String, String> _c(String ja, String en, String vi) => {'ja': ja, 'en': en, 'vi': vi};

class WordScenes {
  static final Map<String, List<SceneFrame>> data = {
    // かばう: おにいちゃんが ははに しかられた おとうとを まもる
    'kabau': [
      SceneFrame(_c('ははに しかられて、おとうとが ないて いるよ。', 'Mom scolded the little brother and he is crying.', 'Mẹ mắng em trai nên em đang khóc.'), const [
        SceneActor('mom', '👩', .14, .6, say: 'こらっ！'),
        SceneActor('bro', '🧒', .42, .62),
        SceneActor('kid', '😭', .86, .68, s: 40, say: 'うえーん'),
        SceneActor('fx', '🛡️', .55, .5, s: 40, op: 0),
      ]),
      SceneFrame(_c('あにが おとうとの まえに 立って、まもって あげるよ。', 'The big brother stands in front of him to protect him.', 'Anh trai đứng trước em để che chở.'), const [
        SceneActor('mom', '👩', .14, .6),
        SceneActor('bro', '🧒', .66, .62, say: 'ぼくが まもる！'),
        SceneActor('kid', '😭', .86, .68, s: 40),
        SceneActor('fx', '🛡️', .55, .5, s: 40),
      ]),
      SceneFrame(_c('よわい ものを まもって たすける。これが「かばう」！', 'Protecting someone weak and helping them — that is 「かばう」!', 'Che chở, giúp đỡ người yếu thế — đó là 「かばう」!'), const [
        SceneActor('mom', '😮', .14, .6, say: 'あらあら'),
        SceneActor('bro', '🧒', .66, .62),
        SceneActor('kid', '😊', .86, .68, s: 40, say: 'ありがとう'),
        SceneActor('fx', '🛡️', .55, .5, s: 40),
      ]),
    ],
    // いたわる: お年よりに やさしく する
    'itawaru': [
      SceneFrame(_c('おばあさんが おもい にもつで こまって いるよ。', 'An old lady is struggling with a heavy bag.', 'Bà cụ đang vất vả với túi đồ nặng.'), const [
        SceneActor('oba', '👵', .74, .6, say: 'よいしょ…'),
        SceneActor('bag', '🧳', .9, .74, s: 36),
        SceneActor('kid', '🧒', .1, .62),
        SceneActor('fx', '💗', .55, .25, s: 40, op: 0),
      ]),
      SceneFrame(_c('「だいじょうぶ？」と やさしく こえを かけるよ。', 'He says kindly, 「Are you okay?」', 'Cậu bé hỏi nhẹ nhàng: 「Bà có sao không ạ?」'), const [
        SceneActor('oba', '👵', .74, .6),
        SceneActor('bag', '🧳', .9, .74, s: 36),
        SceneActor('kid', '🧒', .5, .62, say: 'だいじょうぶ？'),
        SceneActor('fx', '💗', .55, .25, s: 40, op: 0),
      ]),
      SceneFrame(_c('やさしく して、大せつに する。これが「いたわる」！', 'Being gentle and caring for someone — that is 「いたわる」!', 'Đối xử dịu dàng, quan tâm trân trọng — đó là 「いたわる」!'), const [
        SceneActor('oba', '👵', .74, .6, say: 'ありがとう'),
        SceneActor('bag', '🧳', .62, .76, s: 36),
        SceneActor('kid', '🧒', .5, .62),
        SceneActor('fx', '💗', .6, .25, s: 44),
      ]),
    ],
    // せがむ: ケーキを なんども おねだり
    'segamu': [
      SceneFrame(_c('ケーキが たべたい！ ははに たのんで みるよ。', 'He wants cake! He asks mom.', 'Em muốn ăn bánh! Em xin mẹ.'), const [
        SceneActor('mom', '👩', .8, .6, say: 'あとでね'),
        SceneActor('kid', '🧒', .12, .64, say: 'ケーキ たべたい！'),
        SceneActor('cake', '🍰', .5, .22, s: 38),
        SceneActor('fx', '🙏', .3, .38, op: 0),
      ]),
      SceneFrame(_c('「おねがい、おねがい」と なんども たのむ。', 'He begs again and again: 「Please, please!」', 'Em xin đi xin lại: 「Mẹ ơi, mẹ ơi!」'), const [
        SceneActor('mom', '👩', .8, .6),
        SceneActor('kid', '🧒', .42, .64, say: 'おねがい おねがい！'),
        SceneActor('cake', '🍰', .5, .22, s: 38),
        SceneActor('fx', '🙏', .3, .4),
      ]),
      SceneFrame(_c('ゆるして もらえるまで しつこく たのむ。これが「せがむ」！', 'Asking again and again until you get it — that is 「せがむ」!', 'Nài nỉ dai dẳng cho đến khi được đồng ý — đó là 「せがむ」!'), const [
        SceneActor('mom', '😅', .8, .6, say: 'もう…'),
        SceneActor('kid', '🧒', .62, .64, say: 'ねえ ねえ〜！'),
        SceneActor('cake', '🍰', .5, .22, s: 38),
        SceneActor('fx', '🙏', .45, .4, s: 58),
      ]),
    ],
    // そむく: 王さまの いう ことと はんたいに いく
    'somuku': [
      SceneFrame(_c('王さまが「こっちへ 来い」と いったよ。', 'The king says, 「Come here!」', 'Nhà vua ra lệnh: 「Lại đây!」'), const [
        SceneActor('king', '🤴', .15, .6, say: 'こっちへ 来い！'),
        SceneActor('man', '🧑', .55, .62),
        SceneActor('a1', '⬅️', .36, .3),
        SceneActor('a2', '➡️', .76, .3, op: 0),
      ]),
      SceneFrame(_c('けらいは いわれた ことと ぎゃくに いって しまう。', 'The servant goes the opposite way.', 'Người hầu lại đi ngược hướng được bảo.'), const [
        SceneActor('king', '🤴', .15, .6),
        SceneActor('man', '🧑', .88, .62, say: 'いやだ！'),
        SceneActor('a1', '⬅️', .36, .3),
        SceneActor('a2', '➡️', .76, .3),
      ]),
      SceneFrame(_c('いうことを きかず、さからう。これが「そむく」！', 'Not obeying, going against it — that is 「そむく」!', 'Không nghe lời, làm ngược lại — đó là 「そむく」!'), const [
        SceneActor('king', '😠', .15, .6, say: 'いうことを きけ！'),
        SceneActor('man', '😤', .88, .62),
        SceneActor('a1', '⬅️', .36, .3),
        SceneActor('a2', '➡️', .76, .3),
      ]),
    ],
    // こばむ: ともだちの たのみを ことわる
    'kobamu': [
      SceneFrame(_c('ともだちが「かして」と たのんで きたよ。', 'A friend asks, 「Can I borrow it?」', 'Bạn nhờ: 「Cho mình mượn với!」'), const [
        SceneActor('friend', '🧒', .14, .62, say: 'これ かして！'),
        SceneActor('me', '🧑', .7, .62),
        SceneActor('toy', '🎮', .6, .8, s: 36),
        SceneActor('fx', '🙅', .7, .25, op: 0),
      ]),
      SceneFrame(_c('「いやです」と ことわる。', 'He refuses: 「No!」', 'Cậu từ chối: 「Không được!」'), const [
        SceneActor('friend', '🧒', .14, .62),
        SceneActor('me', '🧑', .7, .62, say: 'ごめん、だめ！'),
        SceneActor('toy', '🎮', .6, .8, s: 36),
        SceneActor('fx', '🙅', .7, .25),
      ]),
      SceneFrame(_c('たのみを うけ入れない。これが「こばむ」！', 'Not accepting the request — that is 「こばむ」!', 'Không chấp nhận lời nhờ — đó là 「こばむ」!'), const [
        SceneActor('friend', '😢', .14, .62),
        SceneActor('me', '🧑', .7, .62, say: 'かさないよ'),
        SceneActor('toy', '🎮', .6, .8, s: 36),
        SceneActor('fx', '🙅', .7, .25),
      ]),
    ],
    // はぶく: いらない ところを とりのぞく
    'habuku': [
      SceneFrame(_c('ながい 文しょうが あるよ。いらない ところが あるね。', 'A long text. Some parts are not needed.', 'Một đoạn văn dài. Có chỗ không cần thiết.'), const [
        SceneActor('paper', '📜', .5, .6, s: 72, say: 'ながい 文…'),
        SceneActor('sc', '✂️', .14, .3),
        SceneActor('fx', '❌', .66, .42, op: 0),
      ]),
      SceneFrame(_c('いらない ところに はさみを 入れるよ。', 'Cut out the part you do not need.', 'Dùng kéo cắt phần không cần thiết.'), const [
        SceneActor('paper', '📜', .5, .6, s: 72),
        SceneActor('sc', '✂️', .55, .42, s: 50),
        SceneActor('fx', '❌', .66, .42),
      ]),
      SceneFrame(_c('いらない ところを とりのぞいて へらす。これが「はぶく」！', 'Taking out what is not needed — that is 「はぶく」!', 'Bỏ bớt phần không cần thiết — đó là 「はぶく」!'), const [
        SceneActor('paper', '📄', .5, .62, s: 52, say: 'すっきり！'),
        SceneActor('sc', '✂️', .84, .3),
        SceneActor('fx', '✨', .5, .25, s: 44),
      ]),
    ],
  };
}

class WordSceneDialog extends StatefulWidget {
  final String lang;
  final String word; // 「かばう」
  final String sceneKey;
  const WordSceneDialog({super.key, required this.lang, required this.word, required this.sceneKey});

  @override
  State<WordSceneDialog> createState() => _WordSceneDialogState();
}

class _WordSceneDialogState extends State<WordSceneDialog> with SingleTickerProviderStateMixin {
  static const _frameMs = 3600;
  late final List<SceneFrame> _frames;
  late final AnimationController _ctl;

  String t(String ja, String en, String vi) => widget.lang == 'ja' ? ja : (widget.lang == 'en' ? en : vi);

  @override
  void initState() {
    super.initState();
    _frames = WordScenes.data[widget.sceneKey] ?? const [];
    _ctl = AnimationController(vsync: this, duration: Duration(milliseconds: _frameMs * (_frames.isEmpty ? 1 : _frames.length)));
    _ctl.forward();
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _replay() {
    _ctl.reset();
    _ctl.forward();
  }

  // いま どの コマか と、コマの なかの すすみぐあい
  int _idx(double v) => (v * _frames.length).floor().clamp(0, _frames.length - 1).toInt();

  Widget _bubble(String s) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black54, width: 1.5),
        ),
        child: Text(s, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
      );

  Widget _stage(double v) {
    final n = _frames.length;
    final idx = _idx(v);
    final local = (v * n - idx).clamp(0.0, 1.0).toDouble();
    final p = Curves.easeInOut.transform((local / 0.45).clamp(0.0, 1.0).toDouble());
    final cur = _frames[idx];
    final prev = idx == 0 ? cur : _frames[idx - 1];
    return LayoutBuilder(builder: (context, cons) {
      final w = cons.maxWidth;
      const h = 200.0;
      final kids = <Widget>[
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 52,
          child: Container(decoration: const BoxDecoration(color: Color(0xFFC5E1A5))),
        ),
      ];
      for (var k = 0; k < cur.actors.length; k++) {
        final a = cur.actors[k];
        final b = k < prev.actors.length && prev.actors[k].id == a.id ? prev.actors[k] : a;
        final x = b.x + (a.x - b.x) * p;
        final y = b.y + (a.y - b.y) * p;
        final s = b.s + (a.s - b.s) * p;
        final op = (b.op + (a.op - b.op) * p).clamp(0.0, 1.0).toDouble();
        if (op <= 0.01) continue;
        kids.add(Positioned(
          left: x * w - 60,
          top: y * h - s / 2 - 30,
          width: 120,
          child: Opacity(
            opacity: op,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(height: 28, child: a.say == null ? null : Center(child: _bubble(a.say!))),
              Text(a.e, style: TextStyle(fontSize: s, height: 1.1)),
            ]),
          ),
        ));
      }
      return Container(
        height: h,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFE3F2FD), Color(0xFFFFFDE7)]),
          border: Border.all(color: const Color(0xFF90CAF9), width: 2),
        ),
        child: Stack(children: kids),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFFFFDE7),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: AnimatedBuilder(
            animation: _ctl,
            builder: (context, _) {
              final v = _ctl.value >= 1 ? 0.9999 : _ctl.value;
              final done = _ctl.isCompleted;
              final idx = _frames.isEmpty ? 0 : _idx(v);
              return Column(mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('🎬', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 8),
                  Text('「${widget.word}」', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFD84315))),
                ]),
                const SizedBox(height: 8),
                if (_frames.isNotEmpty) _stage(v),
                const SizedBox(height: 8),
                if (_frames.isNotEmpty)
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 64),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFFE082), width: 2),
                    ),
                    child: Row(children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: const Color(0xFFFFB300),
                        child: Text('${idx + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_frames[idx].cap[widget.lang] ?? _frames[idx].cap['ja'] ?? '',
                            style: const TextStyle(fontSize: 17, height: 1.5, color: Color(0xFF3E2723))),
                      ),
                    ]),
                  ),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _replay,
                      child: Text(done ? t('🔁 もういちど', '🔁 Again', '🔁 Xem lại') : t('⏮ さいしょから', '⏮ Restart', '⏮ Từ đầu')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF43A047), foregroundColor: Colors.white),
                      onPressed: () => Navigator.pop(context),
                      child: Text(t('👍 わかった！', '👍 Got it!', '👍 Hiểu rồi!'), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ]),
              ]);
            },
          ),
        ),
      ),
    );
  }
}

// どちらにも つながる 文: えらびしを 1つずつ「でも」「だから」に つなげて ⭕❌を みせる。
class TsunagiTest {
  final String opt; // えらびし (＝ さんこう: opts と おなじ もじ)
  final bool a; // 1つめの 文 (でも…) に つながるか
  final bool b; // 2つめの 文 (だから…) に つながるか
  final Map<String, String> why;
  const TsunagiTest(this.opt, this.a, this.b, this.why);
}

class TsunagiTestDialog extends StatefulWidget {
  final String lang;
  final List<String> tails; // [でも…, だから…]
  final List<TsunagiTest> tests;
  const TsunagiTestDialog({super.key, required this.lang, required this.tails, required this.tests});

  @override
  State<TsunagiTestDialog> createState() => _TsunagiTestDialogState();
}

class _TsunagiTestDialogState extends State<TsunagiTestDialog> {
  final ScrollController _sc = ScrollController();
  Timer? _timer;
  int _step = 0; // 3だんかい ×  えらびし: 0=えらびしを だす 1=でも の けっか 2=だから の けっか

  String t(String ja, String en, String vi) => widget.lang == 'ja' ? ja : (widget.lang == 'en' ? en : vi);

  int get _total => widget.tests.length * 3;

  @override
  void initState() {
    super.initState();
    _step = 1;
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 1400), (tm) {
      if (!mounted || _step >= _total) {
        tm.cancel();
        return;
      }
      setState(() => _step++);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_sc.hasClients) {
          _sc.animateTo(_sc.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sc.dispose();
    super.dispose();
  }

  Widget _line(String tail, bool? ok, String opt, bool visible) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: visible ? 1 : 0,
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: ok == null ? Colors.grey.shade100 : (ok ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(children: [
          Expanded(
            child: Text.rich(
              TextSpan(style: const TextStyle(fontSize: 15, height: 1.4, color: Colors.black87), children: [
                TextSpan(text: opt, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD84315))),
                TextSpan(text: '  ＋  $tail'),
              ]),
            ),
          ),
          Text(ok == null ? '' : (ok ? '⭕' : '❌'), style: const TextStyle(fontSize: 22)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finished = _step >= _total;
    return Dialog(
      backgroundColor: const Color(0xFFFFFDE7),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('🎬', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 8),
              Text(t('えらびしを つなげて ためそう', 'Connect each choice and test it', 'Nối từng đáp án để thử'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('（　　）  ＋  ${widget.tails[0]}', style: const TextStyle(fontSize: 16, height: 1.5)),
                Text('（　　）  ＋  ${widget.tails[1]}', style: const TextStyle(fontSize: 16, height: 1.5)),
              ]),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                controller: _sc,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var k = 0; k < widget.tests.length; k++) ...[
                    if (_step >= k * 3 + 1) _testCard(k),
                  ],
                ]),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: finished
                      ? () {
                          setState(() => _step = 1);
                          _start();
                        }
                      : () {
                          _timer?.cancel();
                          setState(() => _step = _total);
                        },
                  child: Text(finished ? t('🔁 もういちど', '🔁 Again', '🔁 Xem lại') : t('⏩ さいごまで', '⏩ Skip', '⏩ Xem hết')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF43A047), foregroundColor: Colors.white),
                  onPressed: () => Navigator.pop(context),
                  child: Text(t('👍 わかった！', '👍 Got it!', '👍 Hiểu rồi!'), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _testCard(int k) {
    final tt = widget.tests[k];
    final base = k * 3;
    final showA = _step >= base + 1;
    final showB = _step >= base + 2;
    final showWhy = _step >= base + 3;
    final both = tt.a && tt.b;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: showWhy ? (both ? Colors.green : Colors.grey.shade400) : const Color(0xFFFFB300), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _line(widget.tails[0], showA ? tt.a : null, tt.opt, showA),
        _line(widget.tails[1], showB ? tt.b : null, tt.opt, showB),
        if (showWhy)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 2),
            child: Text((both ? '⭕ ' : '') + (tt.why[widget.lang] ?? tt.why['ja'] ?? ''),
                style: TextStyle(fontSize: 14, height: 1.45, fontWeight: both ? FontWeight.bold : FontWeight.normal, color: both ? const Color(0xFF2E7D32) : Colors.black54)),
          ),
      ]),
    );
  }
}
