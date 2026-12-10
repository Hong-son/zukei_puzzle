import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/reward_service.dart';
import '../services/locale_service.dart';
import 'category_screen.dart';
import 'dice_menu_screen.dart';
import 'pyramid_category_screen.dart';
import 'calendar_category_screen.dart';
import 'half_category_screen.dart';
import 'dotsquare_category_screen.dart';
import 'view_menu_screen.dart';
import 'clock_category_screen.dart';
import 'fold_category_screen.dart';
import 'calc_category_screen.dart';
import 'flip_category_screen.dart';
import 'logic_category_screen.dart';
import 'step9_screen.dart';
import '../services/step9.dart';
import '../services/step10.dart';

// Man hinh cap 2: danh sach cac dang bai cua mot mon (sansu hoac kokugo).
class SubjectScreen extends StatelessWidget {
  final String subject; // 'sansu' | 'kokugo'
  final Map<String, dynamic> info;
  const SubjectScreen({super.key, required this.subject, required this.info});

  static const List<Map<String, dynamic>> categories = [
    {
      'id': 'zukei_puzzle',
      'icon': '🧩',
      'name': {'ja': 'ずけいパズル', 'en': 'Shape Puzzle', 'vi': 'Xếp Hình'},
      'desc': {'ja': 'ブロックを ならべよう', 'en': 'Arrange blocks', 'vi': 'Xếp khối'},
      'color': Color(0xFF4CAF50),
      'mode': 'draw_outline',
      'subject': 'sansu',
    },
    {
      'id': 'dice',
      'icon': '🎲',
      'name': {'ja': 'さいころ', 'en': 'Dice', 'vi': 'Xúc xắc'},
      'desc': {'ja': 'おりたたんで みよう', 'en': 'Fold the net', 'vi': 'Gấp hình khai triển'},
      'color': Color(0xFFFF7043),
      'mode': 'dice',
      'subject': 'sansu',
    },
    {
      'id': 'pyramid',
      'icon': '🧱',
      'name': {'ja': 'かずの つみ木', 'en': 'Number Tower', 'vi': 'Tháp số'},
      'desc': {'ja': 'たして うめよう', 'en': 'Add and fill in', 'vi': 'Cộng để điền số'},
      'color': Color(0xFF8D6E63),
      'mode': 'pyramid',
      'subject': 'sansu',
    },
    {
      'id': 'calendar',
      'icon': '📅',
      'name': {'ja': 'カレンダー', 'en': 'Calendar', 'vi': 'Lịch'},
      'desc': {'ja': '日ご・日まえ・日かん', 'en': 'Days after, before, between', 'vi': 'Tính ngày tháng'},
      'color': Color(0xFF26A69A),
      'mode': 'calendar',
      'subject': 'sansu',
    },
    {
      'id': 'half',
      'icon': '🎨',
      'name': {'ja': 'はんぶんだけぬる', 'en': 'Paint Half', 'vi': 'Tô một nửa'},
      'desc': {'ja': 'はんぶんの ひろさを みつけよう', 'en': 'Find the half-coloured squares', 'vi': 'Tìm hình tô đúng một nửa'},
      'color': Color(0xFFAB47BC),
      'mode': 'half',
      'subject': 'sansu',
    },
    {
      'id': 'dotsquare',
      'icon': '🔲',
      'name': {'ja': 'ましかくは いくつ？', 'en': 'Count the Squares', 'vi': 'Đếm hình vuông'},
      'desc': {'ja': 'てんを つないで かぞえよう', 'en': 'Join dots and count', 'vi': 'Nối điểm và đếm'},
      'color': Color(0xFF42A5F5),
      'mode': 'dotsquare',
      'subject': 'sansu',
    },
    {
      'id': 'clock',
      'icon': '🕐',
      'name': {'ja': 'とけい', 'en': 'Clocks', 'vi': 'Đồng hồ'},
      'desc': {
        'ja': 'はり・じこくと じかん・かがみの 中の とけい',
        'en': 'Hands, time & duration, clock in a mirror',
        'vi': 'Kim đồng hồ, giờ & thời gian, đồng hồ trong gương'
      },
      'color': Color(0xFFEC407A),
      'mode': 'clock',
      'subject': 'sansu',
    },
    {
      'id': 'calc',
      'icon': '➕',
      'name': {'ja': 'けいさん', 'en': 'Calculation', 'vi': 'Tính toán'},
      'desc': {'ja': 'たしざん・ひきざん', 'en': 'Addition & subtraction', 'vi': 'Cộng và trừ'},
      'color': Color(0xFFE53935),
      'mode': 'calc',
      'subject': 'sansu',
    },
    {
      'id': 'logic',
      'icon': '🧠',
      'name': {'ja': 'かんがえる パズル', 'en': 'Thinking Puzzles', 'vi': 'Câu đố tư duy'},
      'desc': {'ja': 'ならべる・つみ木・ますの みち', 'en': 'Tiles, cubes, number paths', 'vi': 'Xếp hình, khối, đường đi'},
      'color': Color(0xFF5C6BC0),
      'mode': 'logic',
      'subject': 'sansu',
    },
    {
      'id': 'flip',
      'icon': '🪞',
      'name': {'ja': 'かがみ・ころがし', 'en': 'Mirror & Rolling', 'vi': 'Phản chiếu & lăn hình'},
      'desc': {'ja': 'かがみに うつすと？ ころがすと？', 'en': 'Mirror it, roll it', 'vi': 'Soi gương, lăn hình'},
      'color': Color(0xFF7E57C2),
      'mode': 'flip',
      'subject': 'sansu',
    },
    {
      'id': 'fold',
      'icon': '✂️',
      'name': {'ja': 'たいしょうな かたち', 'en': 'Symmetric Shapes', 'vi': 'Hình đối xứng'},
      'desc': {'ja': 'おって きって ひらくと…？', 'en': 'Fold, cut, unfold', 'vi': 'Gấp, cắt rồi mở ra'},
      'color': Color(0xFF00897B),
      'mode': 'fold',
      'subject': 'sansu',
    },
    {
      'id': 'view',
      'icon': '👁️',
      'name': {'ja': 'みえかた・かげ', 'en': 'Views & Shadows', 'vi': 'Nhìn từ trên & bóng'},
      'desc': {'ja': 'ま上から・かげから かんがえよう', 'en': 'Think about how things look', 'vi': 'Suy nghĩ về cách nhìn vật'},
      'color': Color(0xFF00ACC1),
      'mode': 'view',
      'subject': 'sansu',
    },
  ];

  Widget _screenFor(Map<String, dynamic> cat) {
    switch (cat['mode']) {
      case 'dice':
        return DiceMenuScreen(category: cat);
      case 'pyramid':
        return PyramidCategoryScreen(category: cat);
      case 'calendar':
        return CalendarCategoryScreen(category: cat);
      case 'half':
        return HalfCategoryScreen(category: cat);
      case 'dotsquare':
        return DotSquareCategoryScreen(category: cat);
      case 'clock':
        return ClockCategoryScreen(category: cat);
      case 'logic':
        return LogicCategoryScreen(category: cat);
      case 'flip':
        return FlipCategoryScreen(category: cat);
      case 'calc':
        return CalcCategoryScreen(category: cat);
      case 'fold':
        return FoldCategoryScreen(category: cat);
      case 'view':
        return ViewMenuScreen(category: cat);
      case 'step9m':
        return const Step9ListScreen(subject: 'sansu', onlyCustom: true);
      case 'step10m':
        return const Step9ListScreen(subject: 'sansu', onlyCustom: true, step: 10);
      default:
        return CategoryScreen(category: cat);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stars = context.watch<RewardService>().totalStars;
    final lang = context.watch<LocaleService>().lang;
    final list = categories.where((c) => c['subject'] == subject).toList();
    // 小1後期9を クリアした あと: つみ木・しき の もんだいが ここに くわわる
    if (Step9.graduated && subject == 'sansu') {
      list.add(const {
        'id': 'step9m',
        'icon': '📦',
        'name': {'ja': 'つみ木・しき', 'en': 'Blocks & Equations', 'vi': 'Khối gỗ & phép tính'},
        'desc': {'ja': 'つみ木を つんだ かたち・しきを かんせい', 'en': 'Stacked blocks, complete the equations', 'vi': 'Khối gỗ xếp chồng, hoàn thành phép tính'},
        'color': Color(0xFF8D6E63),
        'mode': 'step9m',
        'subject': 'sansu',
      });
    }
    // 小1後期10を クリアした あと: つみ木・まほうじん・ひっさん の もんだいが ここに くわわる
    if (Step10.graduated && subject == 'sansu') {
      list.add(const {
        'id': 'step10m',
        'icon': '🔲',
        'name': {'ja': 'つみ木・まほうじん・ひっさん', 'en': 'Blocks, Magic Squares & Column Math', 'vi': 'Khối gỗ, ô ma thuật & đặt tính'},
        'desc': {'ja': 'かずの へんしん・まほうじん・ひっさん', 'en': 'Number changes, magic squares, column math', 'vi': 'Biến đổi số, ô ma thuật, đặt tính'},
        'color': Color(0xFF00897B),
        'mode': 'step10m',
        'subject': 'sansu',
      });
    }
    final name = (info['name'] as Map<String, String>)[lang] ?? '';
    final color = info['color'] as Color;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        backgroundColor: color,
        title: Text(name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(children: [
              const Icon(Icons.star, color: Colors.amber, size: 20),
              const SizedBox(width: 2),
              Text('$stars',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ]),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              lang == 'ja'
                  ? 'どの もんだいを やりますか？'
                  : lang == 'en'
                      ? 'Which problem do you want to try?'
                      : 'Bạn muốn làm dạng bài nào?',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final cat = list[i];
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => _screenFor(cat)),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: cat['color'] as Color,
                          borderRadius: BorderRadius.circular(20),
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
                            Text(cat['icon'] as String, style: const TextStyle(fontSize: 44)),
                            const SizedBox(height: 8),
                            Text(
                              (cat['name'] as Map<String, String>)[lang] ?? '',
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              (cat['desc'] as Map<String, String>)[lang] ?? '',
                              style: const TextStyle(fontSize: 11, color: Colors.white70),
                              textAlign: TextAlign.center,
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
