import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import '../services/tts_service.dart';

class HintOption {
  final int cost;
  final String labelJa;
  const HintOption({required this.cost, required this.labelJa});
}

const hintOptions = [
  HintOption(cost: 1, labelJa: 'ブロックを 1つ みせる'),
];

// ヒントの タイトル (くまの アイコンつき)
class HintTitle extends StatelessWidget {
  final String lang;
  const HintTitle({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const Text('🐻', style: TextStyle(fontSize: 34)),
      const SizedBox(width: 8),
      Text(lang == 'ja' ? 'ヒント' : (lang == 'en' ? 'Hint' : 'Gợi ý'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    ]);
  }
}

class HintDialog extends StatelessWidget {
  final Function(HintOption) onSelect;
  const HintDialog({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    String t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);
    return Dialog(
      backgroundColor: const Color(0xFFFFFDE7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🐻', style: TextStyle(fontSize: 52)),
          Text(t('こまったね？ ヒントを あげるよ！', 'Stuck? Here comes a hint!', 'Bí rồi à? Gấu cho gợi ý nhé!'),
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.star, color: Colors.amber, size: 22),
            const SizedBox(width: 4),
            Text(t('もっている: $stars', 'You have: $stars', 'Đang có: $stars'),
                style: const TextStyle(fontSize: 15, color: Colors.black54)),
          ]),
          const SizedBox(height: 8),
          Text(
              t('⭐が すこし へるけど だいじょうぶ！\nヒントで かんがえる ちからが つくよ 💡',
                  'It costs a little ⭐, but that\'s OK!\nHints make your thinking stronger 💡',
                  'Tốn một ít ⭐ nhưng không sao!\nGợi ý giúp con suy nghĩ giỏi hơn 💡'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF2E7D32))),
          const SizedBox(height: 12),
          ...hintOptions.map((opt) {
            final ok = stars >= opt.cost;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: ok
                      ? () {
                          Navigator.pop(context);
                          onSelect(opt);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('💡 ヒントを もらう', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    Row(children: [
                      const Icon(Icons.star, size: 18, color: Colors.amber),
                      Text('-${opt.cost}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ]),
                  ]),
                ),
              ),
            );
          }),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t('もうすこし じぶんで かんがえる', 'Think a bit more myself', 'Để con nghĩ thêm chút nữa'),
                style: const TextStyle(color: Colors.black54, fontSize: 14)),
          ),
        ]),
      ),
    );
  }
}

// ヒントを「ふきだし ＋ ばんごう つき ステップ」で みせる。
// text は \n で くぎる。「」の なかは おおきく めだつ いろで ひょうじ。
// さいごの （…）の ぎょうは「こたえを いれたよ」の おしらせ として ひょうじ。
class KidHintDialog extends StatefulWidget {
  final String lang;
  final String text;
  final Widget? extra;
  const KidHintDialog({super.key, required this.lang, required this.text, this.extra});

  @override
  State<KidHintDialog> createState() => _KidHintDialogState();
}

class _KidHintDialogState extends State<KidHintDialog> {
  String get lang => widget.lang;
  String get text => widget.text;
  Widget? get extra => widget.extra;

  @override
  void initState() {
    super.initState();
    Tts.I.addListener(_onTts);
    Tts.I.init().then((_) {
      if (mounted && Tts.I.autoRead) _speak();
    });
  }

  @override
  void dispose() {
    Tts.I.removeListener(_onTts);
    Tts.I.stop();
    super.dispose();
  }

  void _onTts() {
    if (mounted) setState(() {});
  }

  // こえに だす ぶんしょう: さいごの（…）の おしらせは よまない
  String get _spoken {
    final lines = text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final steps = (lines.length > 1 && _isNote(lines.last)) ? lines.sublist(0, lines.length - 1) : lines;
    return steps.join('。\n');
  }

  Future<void> _speak() async {
    await Tts.I.speak(_spoken, lang);
  }

  static bool _isNote(String l) =>
      (l.startsWith('(') || l.startsWith('（')) && (l.endsWith(')') || l.endsWith('）'));

  List<InlineSpan> _spans(String line) {
    final out = <InlineSpan>[];
    final re = RegExp(r'「[^」]*」');
    var pos = 0;
    for (final m in re.allMatches(line)) {
      if (m.start > pos) out.add(TextSpan(text: line.substring(pos, m.start)));
      out.add(TextSpan(
        text: m.group(0),
        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD84315)),
      ));
      pos = m.end;
    }
    if (pos < line.length) out.add(TextSpan(text: line.substring(pos)));
    return out;
  }

  Widget _voiceRow() {
    String t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);
    final speaking = Tts.I.speaking;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: speaking ? const Color(0xFFEF5350) : const Color(0xFF1E88E5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          onPressed: () => speaking ? Tts.I.stop() : _speak(),
          icon: Icon(speaking ? Icons.stop : Icons.volume_up, size: 20),
          label: Text(
            speaking ? t('とめる', 'Stop', 'Dừng') : t('きく', 'Listen', 'Nghe'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 10),
        Text(t('じどうで よむ', 'Auto read', 'Tự đọc'), style: const TextStyle(fontSize: 13, color: Colors.black54)),
        Switch(
          value: Tts.I.autoRead,
          onChanged: (v) {
            Tts.I.setAuto(v);
            if (v) _speak();
          },
        ),
      ]),
      if (Tts.I.noVoice)
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(10)),
          child: Text(
            t(
                'このスマホには「にほんご」の こえが ないよ。\nせってい →「おんせい（text-to-speech）」で こえを ダウンロード してね。',
                'This phone has no voice for English.\nPlease download one in Settings → Text-to-speech.',
                'Điện thoại chưa có giọng đọc tiếng Việt.\nHãy tải trong Cài đặt → Chuyển văn bản thành giọng nói.'),
            style: const TextStyle(fontSize: 13, color: Color(0xFFE65100)),
          ),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final hasNote = lines.length > 1 && _isNote(lines.last);
    final notes = hasNote ? [lines.last] : <String>[];
    final steps = hasNote ? lines.sublist(0, lines.length - 1) : lines;
    return Dialog(
      backgroundColor: const Color(0xFFFFFDE7),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            HintTitle(lang: lang),
            const SizedBox(height: 6),
            _voiceRow(),
            const SizedBox(height: 6),
            Flexible(
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = 0; i < steps.length; i++)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFFE082), width: 2),
                      ),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        steps.length == 1
                            ? const Text('💡', style: TextStyle(fontSize: 24))
                            : CircleAvatar(
                                radius: 14,
                                backgroundColor: const Color(0xFFFFB300),
                                child: Text('${i + 1}',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text.rich(
                            TextSpan(children: _spans(steps[i])),
                            style: const TextStyle(fontSize: 18, height: 1.55, color: Color(0xFF3E2723)),
                          ),
                        ),
                      ]),
                    ),
                  if (extra != null) Center(child: extra!),
                  for (final n in notes)
                    Container(
                      margin: const EdgeInsets.only(top: 2, bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text('✅ $n', style: const TextStyle(fontSize: 15, color: Color(0xFF2E7D32))),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF43A047),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  lang == 'ja' ? '👍 わかった！' : (lang == 'en' ? '👍 Got it!' : '👍 Hiểu rồi!'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
