import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import 'subject_screen.dart';
import 'kokugo_menu_screen.dart';
import '../widgets/parked_card.dart';
import '../services/progress_service.dart';
import '../services/step9.dart';
import '../services/step10.dart';
import 'step9_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<Map<String, dynamic>> subjects = [
    {
      'id': 'sansu',
      'icon': '🔢',
      'name': {'ja': '算数', 'en': 'Math', 'vi': 'Toán (算数)'},
      'desc': {'ja': 'パズル・さいころ・ずけい', 'en': 'Puzzles, dice, shapes', 'vi': 'Xếp hình, xúc xắc, hình học'},
      'color': Color(0xFF4CAF50),
    },
    {
      'id': 'kokugo',
      'icon': '📖',
      'name': {'ja': '国語', 'en': 'Japanese', 'vi': 'Tiếng Nhật (国語)'},
      'desc': {'ja': 'かん字を かいて よもう', 'en': 'Write and read kanji', 'vi': 'Viết và đọc chữ Hán'},
      'color': Color(0xFF5C6BC0),
    },
  ];

  // 小1後期9: ぜんぶ クリアするまで ホームに でる (クリアしたら 算数・国語の カテゴリーに うつる)
  static const Map<String, dynamic> step9Subject = {
    'id': 'step9',
    'icon': '📘',
    'name': {'ja': '小1後期9', 'en': 'Grade 1 Late 9', 'vi': 'Lớp 1 hậu kỳ 9 (小1後期9)'},
    'desc': {'ja': '算数 と 国語', 'en': 'Math and Japanese', 'vi': 'Toán và Tiếng Nhật'},
    'color': Color(0xFFEF6C00),
  };

  // 小1後期10: 小1後期9と おなじ しくみ
  static const Map<String, dynamic> step10Subject = {
    'id': 'step10',
    'icon': '📗',
    'name': {'ja': '小1後期10', 'en': 'Grade 1 Late 10', 'vi': 'Lớp 1 hậu kỳ 10 (小1後期10)'},
    'desc': {'ja': '算数 と 国語', 'en': 'Math and Japanese', 'vi': 'Toán và Tiếng Nhật'},
    'color': Color(0xFF00897B),
  };

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final locale = context.watch<LocaleService>();
    final lang = locale.lang;
    context.watch<ProgressService>(); // 小1後期9を クリアしたら ホームから きえる
    final list = [...subjects, if (!Step9.graduated) step9Subject, if (!Step10.graduated) step10Subject];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4CAF50),
        title: const Text(
          'かんがえるん 🧠',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 2),
                Text(
                  '$stars',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFFE8F5E9),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('言語 / Language / Ngôn ngữ: ',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                _LangButton(label: '日本語', code: 'ja', current: lang, onTap: locale.setLang),
                const SizedBox(width: 6),
                _LangButton(label: 'English', code: 'en', current: lang, onTap: locale.setLang),
                const SizedBox(width: 6),
                _LangButton(label: 'Tiếng Việt', code: 'vi', current: lang, onTap: locale.setLang),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              lang == 'ja'
                  ? 'どの きょうかを やりますか？'
                  : lang == 'en'
                      ? 'Which subject do you want to study?'
                      : 'Bạn muốn học môn nào?',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const NebariChip(),
          const ParkedCard(),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 320,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final sub = list[i];
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          // 国語: vao thang danh sach cac nhom bai tap (khong qua man trung gian)
                          builder: (_) => sub['id'] == 'step9'
                              ? Step9HomeScreen(info: sub)
                              : sub['id'] == 'step10'
                                  ? Step9HomeScreen(info: sub, step: 10)
                                  : sub['id'] == 'kokugo'
                                  ? KokugoMenuScreen(category: sub)
                                  : SubjectScreen(subject: sub['id'] as String, info: sub),
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: sub['color'] as Color,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(sub['icon'] as String, style: const TextStyle(fontSize: 64)),
                            const SizedBox(height: 10),
                            Text(
                              (sub['name'] as Map<String, String>)[lang] ?? '',
                              style: const TextStyle(
                                  fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                (sub['desc'] as Map<String, String>)[lang] ?? '',
                                style: const TextStyle(fontSize: 12, color: Colors.white70),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  final String label;
  final String code;
  final String current;
  final Future<void> Function(String) onTap;

  const _LangButton({
    required this.label,
    required this.code,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = code == current;
    return GestureDetector(
      onTap: () => onTap(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF4CAF50) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? const Color(0xFF4CAF50) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isActive ? Colors.white : Colors.grey.shade700,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
