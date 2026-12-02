import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/challenge.dart';
import '../services/locale_service.dart';

// ホームに でる 「🌙 ねかせて いる もんだい」。
// ひくい 1ぎょうだけ。くわしい リストは タップで したから でる (たかさ せいげんつき)。
// → なんこ あっても 「算数 / 国語」の タイルを かくさない。
class ParkedCard extends StatelessWidget {
  const ParkedCard({super.key});

  static String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  void _openList(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => const _ParkedSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ch = context.watch<Challenge>();
    final lang = context.watch<LocaleService>().lang;
    if (ch.count == 0) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Material(
            color: const Color(0xFFEDE7F6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFF7E57C2), width: 2),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _openList(context),
              child: SizedBox(
                height: 44,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(children: [
                    Expanded(
                      child: Text(
                        _t(lang, '🌙 まだ とけて いない もんだい (${ch.count})',
                            '🌙 Unfinished problems (${ch.count})', '🌙 Bài chưa giải xong (${ch.count})'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF4527A0)),
                      ),
                    ),
                    Text(_t(lang, 'みる ▶', 'View ▶', 'Xem ▶'),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF4527A0))),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ParkedSheet extends StatelessWidget {
  const _ParkedSheet();

  @override
  Widget build(BuildContext context) {
    final ch = context.watch<Challenge>();
    final lang = context.watch<LocaleService>().lang;
    final t = ParkedCard._t;
    final list = ch.entries.toList();
    final maxH = MediaQuery.of(context).size.height * 0.7;
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 700, maxHeight: maxH),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFFEDE7F6),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(
                  t(lang, '🌙 まだ とけて いない もんだい (${ch.count})',
                      '🌙 Unfinished problems (${ch.count})', '🌙 Bài chưa giải xong (${ch.count})'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4527A0)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(t(lang, 'とじる', 'Close', 'Đóng')),
              ),
            ]),
            Text(
              t(lang, 'さいごまで とけたら ⭐ボーナス +${Challenge.comebackBonus}！ とけるまで ここに のこるよ',
                  'Solve them for ⭐ bonus +${Challenge.comebackBonus}! They stay here until solved',
                  'Giải xong được thêm ⭐ +${Challenge.comebackBonus}! Bài sẽ ở đây cho đến khi giải xong'),
              style: const TextStyle(fontSize: 13, color: Color(0xFF4527A0)),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(spacing: 8, runSpacing: 6, children: [
                  for (final e in list)
                    InputChip(
                      backgroundColor: Colors.white,
                      label: Text(e.value[lang] ?? e.value['ja'] ?? e.key, style: const TextStyle(fontSize: 14)),
                      onPressed: () {
                        final b = ch.builderOf(e.key);
                        final nav = Navigator.of(context);
                        if (b != null) {
                          nav.pop();
                          nav.push(MaterialPageRoute(builder: b));
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(t(lang, 'もんだいの いちらんで 🌙 マークの ついた ものを さがしてね',
                                'Look for the 🌙 mark in the problem lists', 'Hãy tìm bài có dấu 🌙 trong danh sách bài')),
                          ));
                        }
                      },
                    ),
                ]),
              ),
            ),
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
