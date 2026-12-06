import 'dart:async';
import 'package:flutter/material.dart';
import '../models/step9_lesson.dart';

// かたち (●△■◆☆♥★) に いろを つけて みせる ヘルパー
class EqSym {
  static const Map<String, Color> colors = {
    '●': Color(0xFF1E88E5),
    '△': Color(0xFF43A047),
    '■': Color(0xFF8E24AA),
    '◆': Color(0xFFEF6C00),
    '☆': Color(0xFF00897B),
    '♥': Color(0xFFE91E63),
    '★': Color(0xFFFBC02D),
  };

  static bool isSym(String ch) => colors.containsKey(ch);

  // 'ａ＋ｂ＝8' の かたちの もじだけ いろを つけた TextSpan の リスト
  static List<InlineSpan> spans(String s, double size, {Color base = Colors.black87}) {
    final out = <InlineSpan>[];
    for (var i = 0; i < s.length; i++) {
      final ch = s[i];
      final c = colors[ch];
      if (c != null) {
        out.add(TextSpan(text: ch, style: TextStyle(color: c, fontSize: size * 1.15, fontWeight: FontWeight.w900)));
      } else {
        out.add(TextSpan(text: ch, style: TextStyle(color: base)));
      }
    }
    return out;
  }

  static Widget rich(String s, double size, {Color base = Colors.black87, TextAlign align = TextAlign.left}) {
    return Text.rich(
      TextSpan(style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, height: 1.3, color: base), children: spans(s, size, base: base)),
      textAlign: align,
    );
  }
}

// 🎬 うごく ヒント: 「いちばん ちいさい たし算」から、かずの くみあわせを 1つずつ ためして いく。
class EqTrialDialog extends StatefulWidget {
  final String lang;
  final EqGroup group;
  const EqTrialDialog({super.key, required this.lang, required this.group});

  @override
  State<EqTrialDialog> createState() => _EqTrialDialogState();
}

class _EqTrialDialogState extends State<EqTrialDialog> {
  late final List<EqRow> _rows;
  final ScrollController _sc = ScrollController();
  Timer? _timer;
  int _shown = 0;

  String t(String ja, String en, String vi) => widget.lang == 'ja' ? ja : (widget.lang == 'en' ? en : vi);

  @override
  void initState() {
    super.initState();
    _rows = widget.group.trial();
    _play(first: true);
  }

  void _play({bool first = false}) {
    _timer?.cancel();
    if (first) {
      _shown = 0;
    } else {
      setState(() => _shown = 0);
    }
    _timer = Timer.periodic(const Duration(milliseconds: 1500), (tm) {
      if (!mounted) {
        tm.cancel();
        return;
      }
      if (_shown >= _rows.length) {
        tm.cancel();
        return;
      }
      setState(() => _shown++);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_sc.hasClients) {
          _sc.animateTo(_sc.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        }
      });
    });
    // さいしょの 1ぎょうは すぐ みせる
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && _shown == 0 && _rows.isNotEmpty) setState(() => _shown = 1);
    });
  }

  void _skip() {
    _timer?.cancel();
    setState(() => _shown = _rows.length);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sc.dispose();
    super.dispose();
  }

  Widget _rowW(EqRow r, bool last) {
    final good = r.ok;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: good ? const Color(0xFFE8F5E9) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: good ? Colors.green : (last ? const Color(0xFFFFB300) : Colors.grey.shade300), width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: EqSym.rich(r.head, 20)),
          Text(good ? '⭕' : '❌', style: const TextStyle(fontSize: 22)),
        ]),
        for (final l in r.lines)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: EqSym.rich(l, 16, base: Colors.black87),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.group;
    final key = g.keyEq;
    final finished = _shown >= _rows.length;
    final idx = _rows.indexWhere((r) => r.ok);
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
              const Text('🎬', style: TextStyle(fontSize: 30)),
              const SizedBox(width: 8),
              Text(t('ひとつずつ ためして みよう', 'Try them one by one', 'Thử từng cặp số'),
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final e in g.eqs) EqSym.rich(e.text, 22),
                if (key != null) ...[
                  const SizedBox(height: 6),
                  Text(
                      key.vars.length == 1
                          ? t('まず「${key.text}」から。おなじ かずを ためすよ。', 'Start with 「${key.text}」. Try the same number twice.',
                              'Bắt đầu từ 「${key.text}」. Thử cùng một số.')
                          : t('まず たして いちばん ちいさい「${key.text}」から。\nかずの くみあわせを ぜんぶ ならべて、ほかの しきに あうか ためすよ。',
                              'Start with the smallest sum 「${key.text}」.\nList every pair and test it in the other equations.',
                              'Bắt đầu từ tổng nhỏ nhất 「${key.text}」.\nLiệt kê mọi cặp số rồi thử vào các phép tính còn lại.'),
                      style: const TextStyle(fontSize: 14, color: Colors.black54, height: 1.4)),
                ],
              ]),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                controller: _sc,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = 0; i < _shown && i < _rows.length; i++) _rowW(_rows[i], i == _shown - 1),
                  if (finished && idx >= 0)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: const Color(0xFFC8E6C9), borderRadius: BorderRadius.circular(12)),
                      child: Text(
                          t('⭕に なった くみが こたえ。ぜんぶの しきが あって いるよ！', 'The ⭕ pair is the answer: every equation works!',
                              'Cặp có ⭕ là đáp án: tất cả phép tính đều đúng!'),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: finished ? _play : _skip,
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
}
