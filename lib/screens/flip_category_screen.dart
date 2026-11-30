import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/locale_service.dart';
import '../services/progress_service.dart';
import '../services/challenge.dart';
import '../services/flip_engine.dart';
import '../models/flip_lesson.dart';
import 'flip_game_screen.dart';

// かがみ・ころがし: かがみに うつした かたち / ころがした あとの かたち
class FlipCategoryScreen extends StatelessWidget {
  final Map<String, dynamic> category;
  const FlipCategoryScreen({super.key, required this.category});

  static const List<FlipLesson> samples = [
    // 本の 3 (1)(2)
    FlipLesson(
      id: 'FP001',
      title: {'ja': 'かがみ・ころがし 1', 'en': 'Mirror & Rolling 1', 'vi': 'Phản chiếu & lăn hình 1'},
      questions: [
        FlipQuestion(
          type: 'mirror',
          base: ['rf', 'df', 'lo', 'uo'],
          options: [
            ['lf', 'uo', 'ro', 'df'],
            ['lf', 'uf', 'ro', 'do'],
            ['rf', 'uo', 'lo', 'df'],
          ],
          answer: 0,
        ),
        FlipQuestion(
          type: 'roll',
          base: ['c', 'tl', 'd', 'tr'],
          rolls: 2,
          options: [
            ['d', 'tr', 'c', 'tl'],
            ['tl', 'd', 'tr', 'c'],
            ['tr', 'd', 'tl', 'c'],
          ],
          answer: 1,
        ),
      ],
      difficulty: 2,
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
    final lessons = [...samples, ...progress.generatedFlips];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: color,
        title: Text(catName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => progress.addGeneratedFlip(FlipEngine.generate(level: 1 + (DateTime.now().millisecond % 3))),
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
                  subtitle: Text('${lesson.questions.length}もん${done ? '   ✓ $n $doneLabel' : ''}'),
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
                    MaterialPageRoute(builder: (_) => FlipGameScreen(lesson: lesson)),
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
