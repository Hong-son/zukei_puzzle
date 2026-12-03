import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/challenge.dart';
import '../services/locale_service.dart';
import '../services/progress_service.dart';
import '../services/lesson_opener.dart';

// ホームに でる 「🌙 ねかせて いる もんだい」。
// たかさは いつも せいげんつき (ちゅうの リストは なかで スクロール)。タップで その もんだいへ すぐ はいる。
// → なんこ あっても 「算数 / 国語」の タイルを かくさない。
class ParkedCard extends StatefulWidget {
  const ParkedCard({super.key});

  @override
  State<ParkedCard> createState() => _ParkedCardState();
}

class _ParkedCardState extends State<ParkedCard> {
  static bool _pruned = false; // アプリを ひらいて 1かいだけ
  static bool _open = true; // たたんでも、ホームに もどった とき そのまま
  final ScrollController _sc = ScrollController();

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  static String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  void _open_(BuildContext context, String key, String lang) {
    final ch = Challenge.I;
    final b = ch.builderOf(key) ?? LessonOpener.builderFor(key, context.read<ProgressService>());
    if (b != null) {
      Navigator.push(context, MaterialPageRoute(builder: b));
    } else {
      // もんだいが もう ない (あたらしい もんだいに かわって しまった) → 🌙 から はずす
      ch.unpark(key);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_t(lang, 'この もんだいは もう なくなって いたよ。あたらしい もんだいを つくって みよう！',
            'This problem no longer exists. Try making a new one!', 'Bài này không còn nữa. Hãy tạo bài mới nhé!')),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ch = context.watch<Challenge>();
    final lang = context.watch<LocaleService>().lang;
    final progress = context.watch<ProgressService>();
    // よみこみが おわったら 1かいだけ、もう ない もんだいを 🌙 から はずす
    if (!_pruned && progress.loaded && ch.loaded) {
      _pruned = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ch.pruneMissing((id) => LessonOpener.builderFor(id, progress) != null);
      });
    }
    if (ch.count == 0) return const SizedBox.shrink();
    final screenH = MediaQuery.of(context).size.height;
    // ちいさな まどでも タイルを おさないよう、がめんの たかさに あわせて 上げん を きめる
    final listMaxH = max(44.0, min(110.0, screenH * 0.13));
    final list = ch.entries;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          padding: const EdgeInsets.fromLTRB(12, 6, 4, 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEDE7F6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF7E57C2), width: 2),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(
                  _t(lang, '🌙 まだ とけて いない もんだい (${ch.count})  ⭐+${Challenge.comebackBonus}',
                      '🌙 Unfinished problems (${ch.count})  ⭐+${Challenge.comebackBonus}',
                      '🌙 Bài chưa giải xong (${ch.count})  ⭐+${Challenge.comebackBonus}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF4527A0)),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: _open ? 'たたむ' : 'ひらく',
                icon: Icon(_open ? Icons.expand_less : Icons.expand_more, color: const Color(0xFF4527A0)),
                onPressed: () => setState(() => _open = !_open),
              ),
            ]),
            if (_open) ...[
              Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 6),
                child: Text(
                  _t(lang, 'なまえを タップすると その もんだいへ。さいごまで とけたら ボーナス！ とけるまで ここに のこるよ',
                      'Tap a name to open it. Solve it to the end for a bonus! It stays here until solved',
                      'Chạm vào tên để vào bài. Giải xong sẽ được thưởng! Bài ở đây cho đến khi giải xong'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF4527A0)),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: listMaxH),
                child: Scrollbar(
                  controller: _sc,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _sc,
                    padding: const EdgeInsets.only(right: 12),
                    child: Wrap(spacing: 8, runSpacing: 4, children: [
                      for (final e in list)
                        ActionChip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: Colors.white,
                          label: Text(e.value[lang] ?? e.value['ja'] ?? e.key, style: const TextStyle(fontSize: 13)),
                          onPressed: () => _open_(context, e.key, lang),
                        ),
                    ]),
                  ),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

// ホームに でる 「💪 ねばりスタンプ」。2かい まちがえても とけたら 1こ。
class NebariChip extends StatelessWidget {
  const NebariChip({super.key});

  @override
  Widget build(BuildContext context) {
    final n = context.watch<Challenge>().nebari;
    final lang = context.watch<LocaleService>().lang;
    final next = Challenge.nebariEvery - n % Challenge.nebariEvery;
    final text = lang == 'ja'
        ? '💪 ねばりスタンプ $n こ  あと $next こで ⭐+${Challenge.nebariBonus}'
        : (lang == 'en'
            ? '💪 Never-give-up stamps: $n  $next more for ⭐+${Challenge.nebariBonus}'
            : '💪 Tem kiên trì: $n  còn $next tem nữa được ⭐+${Challenge.nebariBonus}');
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 668),
        margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEF6C00), width: 1.5),
        ),
        child: Text(text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFE65100))),
      ),
    );
  }
}
