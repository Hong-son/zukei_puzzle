import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/locale_service.dart';
import '../services/progress_service.dart';
import '../services/challenge.dart';
import '../services/logic_engine.dart';
import '../models/logic_lesson.dart';
import 'logic_game_screen.dart';

// かんがえる パズル: ならべる・つみ木・おって きる・ますの みち
class LogicCategoryScreen extends StatelessWidget {
  final Map<String, dynamic> category;
  const LogicCategoryScreen({super.key, required this.category});

  static final List<LogicLesson> samples = [
    // 本の 3 (3)(4)
    LogicLesson(
      id: 'LG001',
      title: {'ja': 'かたちの もんだい 1', 'en': 'Shape Puzzles 1', 'vi': 'Bài về hình 1'},
      questions: [
        const LogicQuestion('tile', {
          'pieces': [
            [[0, 0], [0, 1], [0, 2], [1, 1]],
            [[0, 0], [0, 1], [0, 2], [1, 2]],
            [[0, 0], [1, 0], [1, 1], [2, 1]],
          ],
        }),
        const LogicQuestion('foldcut', {'answer': 2}),
      ],
      difficulty: 3,
    ),
    // 本の 4 (1)(2)
    LogicLesson(
      id: 'LG002',
      title: {'ja': 'つみ木の もんだい 1', 'en': 'Cube Puzzle 1', 'vi': 'Bài khối lập phương 1'},
      questions: [
        LogicQuestion('cubes1', {'pieces': LogicEngine.bookCubes()}),
        LogicQuestion('cubes2', {
          'pieces': LogicEngine.bookCubes(),
          'target': LogicEngine.bookTarget(),
          'given': [1, 4],
        }),
      ],
      difficulty: 3,
    ),
    // 本の 5 (1)(2)
    LogicLesson(
      id: 'LG003',
      title: {'ja': 'ますの みち 1', 'en': 'Number Path 1', 'vi': 'Đường đi trong bảng số 1'},
      questions: [
        const LogicQuestion('path', {
          'grid': [
            [1, 3, 4],
            [2, 2, 4],
            [5, 1, 5],
          ],
          'cells': 5,
          'ask': 'fill',
          'target': 0,
          'example': {
            'grid': [
              [1, 3, 7, 6],
              [5, 4, 6, 5],
              [1, 3, 2, 3],
              [2, 5, 1, 7],
            ],
            'path': [
              [0, 0], [1, 0], [1, 1], [1, 2], [2, 2], [2, 3], [3, 3],
            ],
          },
        }),
        const LogicQuestion('path', {
          'grid': [
            [1, 7, 6, 9, 3],
            [5, 3, 3, 2, 8],
            [2, 6, 9, 10, 8],
            [9, 4, 8, 5, 10],
          ],
          'cells': 10,
          'ask': 'order',
          'target': 9,
        }),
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
    final lessons = [...samples, ...progress.generatedLogics];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: color,
        title: Text(catName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => progress.addGeneratedLogic(LogicEngine.generate(level: 1 + (DateTime.now().millisecond % 3))),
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
                    MaterialPageRoute(builder: (_) => LogicGameScreen(lesson: lesson)),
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
