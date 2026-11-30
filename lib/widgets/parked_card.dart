import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/challenge.dart';
import '../services/locale_service.dart';

// ホームに でる 「🌙 ねかせて いる もんだい」。とけたら ボーナスの ほし。
class ParkedCard extends StatelessWidget {
  const ParkedCard({super.key});

  String _t(String lang, String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  @override
  Widget build(BuildContext context) {
    final ch = context.watch<Challenge>();
    final lang = context.watch<LocaleService>().lang;
    if (ch.count == 0) return const SizedBox.shrink();
    final list = ch.entries.take(8).toList();
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEDE7F6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF7E57C2), width: 2),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              _t(lang, '🌙 ねかせて いる もんだい (${ch.count})  とけたら ⭐ボーナス +${Challenge.comebackBonus}！',
                  '🌙 Sleeping problems (${ch.count})  Solve them for ⭐ bonus +${Challenge.comebackBonus}!',
                  '🌙 Bài đang ngủ (${ch.count})  Giải được nhận thêm ⭐ +${Challenge.comebackBonus}!'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF4527A0)),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 6, children: [
              for (final e in list)
                InputChip(
                  backgroundColor: Colors.white,
                  label: Text(e.value[lang] ?? e.value['ja'] ?? e.key, style: const TextStyle(fontSize: 14)),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => ch.unpark(e.key),
                  onPressed: () {
                    final b = ch.builderOf(e.key);
                    if (b != null) {
                      Navigator.push(context, MaterialPageRoute(builder: b));
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(_t(lang, 'もんだいの いちらんで 🌙 マークの ついた ものを さがしてね',
                            'Look for the 🌙 mark in the problem lists', 'Hãy tìm bài có dấu 🌙 trong danh sách bài')),
                      ));
                    }
                  },
                ),
            ]),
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
        margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEF6C00), width: 1.5),
        ),
        child: Text(text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFE65100))),
      ),
    );
  }
}
