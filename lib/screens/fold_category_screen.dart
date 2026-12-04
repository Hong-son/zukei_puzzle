import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/locale_service.dart';
import '../services/progress_service.dart';
import '../services/challenge.dart';
import '../services/fold_engine.dart';
import '../models/fold_lesson.dart';
import 'fold_game_screen.dart';

// たいしょうな かたち: かみを おって きって ひらく
class FoldCategoryScreen extends StatelessWidget {
  final Map<String, dynamic> category;
  const FoldCategoryScreen({super.key, required this.category});

  static final List<FoldLesson> samples = [
    // 本の たいしょうな かたち 1・2 (4つに おって きる)。 1もん = 1かい ひらく / 2かい ひらく の どちらか ひとつ
    FoldLesson(
      id: 'FD001',
      title: {'ja': 'たいしょうな かたち 1 (1) 1かい ひらく', 'en': 'Symmetric Shapes 1 (1) unfold once', 'vi': 'Hình đối xứng 1 (1) mở 1 lần'},
      questions: [
        FoldQuestion(shape: 'sq', cut: [FoldEngine.code(0, 0, 0), FoldEngine.code(0, 0, 3)], step: 1),
      ],
      difficulty: 2,
    ),
    FoldLesson(
      id: 'FD002',
      title: {'ja': 'たいしょうな かたち 1 (2) 2かい ひらく', 'en': 'Symmetric Shapes 1 (2) unfold twice', 'vi': 'Hình đối xứng 1 (2) mở 2 lần'},
      questions: [
        FoldQuestion(shape: 'sq', cut: [FoldEngine.code(0, 0, 0), FoldEngine.code(0, 0, 3)], step: 2),
      ],
      difficulty: 2,
    ),
    FoldLesson(
      id: 'FD003',
      title: {'ja': 'たいしょうな かたち 2 (1) 1かい ひらく', 'en': 'Symmetric Shapes 2 (1) unfold once', 'vi': 'Hình đối xứng 2 (1) mở 1 lần'},
      questions: [
        FoldQuestion(shape: 'tri', cut: [FoldEngine.code(1, 0, 0)], step: 1),
      ],
      difficulty: 2,
    ),
    FoldLesson(
      id: 'FD004',
      title: {'ja': 'たいしょうな かたち 2 (2) 2かい ひらく', 'en': 'Symmetric Shapes 2 (2) unfold twice', 'vi': 'Hình đối xứng 2 (2) mở 2 lần'},
      questions: [
        FoldQuestion(shape: 'tri', cut: [FoldEngine.code(1, 0, 0)], step: 2),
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
    final lessons = [...samples, ...progress.generatedFolds];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: color,
        title: Text(catName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => progress.addGeneratedFold(FoldEngine.generate(level: 1 + (DateTime.now().millisecond % 3))),
        backgroundColor: color,
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: Text(lang == 'ja' ? 'あたらしい もんだい' : lang == 'en' ? 'New puzzle' : 'Bài mới',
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
                    MaterialPageRoute(builder: (_) => FoldGameScreen(lesson: lesson)),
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
