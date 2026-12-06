import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/locale_service.dart';
import '../services/progress_service.dart';
import '../services/challenge.dart';
import '../services/step9.dart';
import '../services/calc_engine.dart';
import '../models/calc_lesson.dart';
import 'calc_game_screen.dart';

// けいさん: たしざん・ひきざん
class CalcCategoryScreen extends StatelessWidget {
  final Map<String, dynamic> category;
  const CalcCategoryScreen({super.key, required this.category});

  static const List<CalcLesson> samples = [
    // 本の 小1 ① 1 (1)〜(5)
    CalcLesson(
      id: 'CL001',
      title: {'ja': 'けいさん 1', 'en': 'Calculation 1', 'vi': 'Tính toán 1'},
      question: CalcEngine.question,
      items: [
        CalcItem('16+3=□', 19),
        CalcItem('21−5=□', 16),
        CalcItem('34+9=□', 43),
        CalcItem('46−□=6', 40),
        CalcItem('51−6+8−4=□', 49),
      ],
      difficulty: 2,
    ),
    // 本の 2 (1)〜(4): ぶんしょうもんだい
    CalcLesson(
      id: 'CL002',
      title: {'ja': 'ぶんしょうもんだい 1', 'en': 'Word Problems 1', 'vi': 'Toán đố 1'},
      question: CalcEngine.question,
      kind: 'word',
      items: [
        CalcItem('りんごが 11こ ありましたが、□こ たべたので のこりが 7こに なりました。', 4),
        CalcItem('10円玉《えんだま》を 2まいと、5円玉を □まいと、1円玉を 10まい あわせると 40円《えん》に なります。', 2),
        CalcItem(
            'りくさんと みゆさんは 2人とも あめを □こずつ もっています。れいさんは あめを 8こ もっています。りくさんと みゆさんと れいさんは あめを あわせて 18こ もっています。',
            5),
        CalcItem(
            'あねは おりがみを 12まい もっていて、いもうとは おりがみを 4まい もっています。\nあねが いもうとに □まい あげると、あねの ほうが いもうとよりも 2まい おおく なります。',
            3),
      ],
      difficulty: 3,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LocaleService>().lang;
    final progress = context.watch<ProgressService>();
    context.watch<Challenge>(); // 🌙 の ひょうじを こうしん
    final catName = (category['name'] as Map<String, String>)[lang] ?? '';
    final color = category['color'] as Color;
    final doneLabel = lang == 'ja' ? 'かいクリア' : lang == 'en' ? 'times cleared' : 'lần hoàn thành';
    final lessons = [...samples, ...Step9.graduatedCalcs, ...progress.generatedCalcs];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: color,
        title: Text(catName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final ms = DateTime.now().microsecondsSinceEpoch;
          final lv = 1 + (ms ~/ 7) % 3;
          progress.addGeneratedCalc(ms % 2 == 0 ? CalcEngine.generate(level: lv) : CalcEngine.generateWord(level: lv));
        },
        backgroundColor: color,
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: Text(lang == 'ja' ? 'あたらしい もんだい' : lang == 'en' ? 'New problem' : 'Bài mới',
            style: const TextStyle(color: Colors.white)),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: lessons.length,
            itemBuilder: (context, index) {
              final lesson = lessons[index];
              final n = progress.completions(lesson.id);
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
                        : Text('${index + 1}',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(lesson.title[lang] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${lesson.items.length}もん${done ? '   ✓ $n $doneLabel' : ''}'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('⭐${Challenge.rewardFor(lesson.difficulty)}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFF9A825))),
                    const SizedBox(width: 6),
                    Challenge.I.isParked(lesson.id)
                        ? const Text('🌙', style: TextStyle(fontSize: 26))
                        : const Icon(Icons.arrow_forward_ios),
                  ]),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CalcGameScreen(lesson: lesson)),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
