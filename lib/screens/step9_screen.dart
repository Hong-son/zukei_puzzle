import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/challenge.dart';
import '../services/locale_service.dart';
import '../services/progress_service.dart';
import '../services/reward_service.dart';
import '../services/step9.dart';

// 小1後期9: 算数 / 国語 の 2つの サブカテゴリー
class Step9HomeScreen extends StatelessWidget {
  final Map<String, dynamic> info;
  const Step9HomeScreen({super.key, required this.info});

  static const Map<String, Map<String, dynamic>> _subs = {
    'sansu': {
      'icon': '🔢',
      'name': {'ja': '算数', 'en': 'Math', 'vi': 'Toán (算数)'},
      'color': Color(0xFF4CAF50),
    },
    'kokugo': {
      'icon': '📖',
      'name': {'ja': '国語', 'en': 'Japanese', 'vi': 'Tiếng Nhật (国語)'},
      'color': Color(0xFF5C6BC0),
    },
  };

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LocaleService>().lang;
    final stars = context.watch<RewardService>().totalStars;
    final progress = context.watch<ProgressService>();
    final title = (info['name'] as Map<String, String>)[lang] ?? '';
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: info['color'] as Color,
        title: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(children: [
              const Icon(Icons.star, color: Colors.amber, size: 20),
              const SizedBox(width: 2),
              Text('$stars', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ]),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            lang == 'ja'
                ? 'どちらを やりますか？'
                : lang == 'en'
                    ? 'Which one do you want to try?'
                    : 'Con muốn làm phần nào?',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        if (Step9.graduated) _graduatedBanner(lang),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: GridView.count(
                padding: const EdgeInsets.all(16),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.0,
                children: [
                  for (final e in _subs.entries)
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => Step9ListScreen(subject: e.key)),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: e.value['color'] as Color,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 8, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(e.value['icon'] as String, style: const TextStyle(fontSize: 60)),
                          const SizedBox(height: 8),
                          Text((e.value['name'] as Map<String, String>)[lang] ?? '',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(
                            '${Step9.doneCount(progress, e.key)} / ${Step9.entries().where((x) => x.subject == e.key).length}',
                            style: const TextStyle(fontSize: 16, color: Colors.white70, fontWeight: FontWeight.bold),
                          ),
                        ]),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

Widget _graduatedBanner(String lang) => Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(14)),
      child: Text(
        lang == 'ja'
            ? '🎓 ぜんぶ クリア！ これらの もんだいは、ふつうの 算数・国語の カテゴリーに うつったよ。'
            : lang == 'en'
                ? '🎓 All cleared! These problems have moved to the regular Math and Japanese categories.'
                : '🎓 Hoàn thành hết! Các bài này đã chuyển sang mục 算数 và 国語 thông thường.',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
      ),
    );

// 小1後期9の もんだい いちらん (subject = 'sansu' | 'kokugo')。
// onlyCustom: ぜんぶ クリアの あと、算数の カテゴリーに うつった「つみ木・しき」だけを みせる。
class Step9ListScreen extends StatelessWidget {
  final String subject;
  final bool onlyCustom;
  const Step9ListScreen({super.key, required this.subject, this.onlyCustom = false});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LocaleService>().lang;
    final progress = context.watch<ProgressService>();
    context.watch<Challenge>(); // 🌙 の ひょうじを こうしん
    final color = subject == 'sansu' ? const Color(0xFF4CAF50) : const Color(0xFF5C6BC0);
    final doneLabel = lang == 'ja' ? 'かいクリア' : lang == 'en' ? 'times cleared' : 'lần hoàn thành';
    final customIds = <String>{for (final l in Step9.tsumiki) l.id, for (final l in Step9.eqLessons) l.id, for (final l in Step9.shikis) l.id, Step9.shikiFree.id};
    final list = [
      for (final e in Step9.entries())
        if (e.subject == subject && (!onlyCustom || customIds.contains(e.id))) e,
    ];
    final name = onlyCustom
        ? (lang == 'ja' ? 'つみ木・しき' : (lang == 'en' ? 'Blocks & Equations' : 'Khối gỗ & phép tính'))
        : (subject == 'sansu' ? '算数' : '国語') + (lang == 'ja' ? '  小1後期9' : '  (小1後期9)');
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: color,
        title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final e = list[index];
              final n = progress.completions(e.id);
              final done = n > 0;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: done ? const Color(0xFFE8F5E9) : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: done ? Colors.green : color,
                    child: done
                        ? const Icon(Icons.check, color: Colors.white)
                        : Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  title: Text('${e.icon} ${e.title[lang] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${e.count}もん${done ? '   ✓ $n $doneLabel' : ''}'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('⭐${Challenge.rewardFor(e.difficulty)}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFF9A825))),
                    const SizedBox(width: 6),
                    Challenge.I.isParked(e.id) ? const Text('🌙', style: TextStyle(fontSize: 26)) : const Icon(Icons.arrow_forward_ios),
                  ]),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: e.builder)),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
