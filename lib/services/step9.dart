import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book_dokkai.dart';
import '../models/calc_lesson.dart';
import '../models/kokugo_lesson.dart';
import '../models/step9_lesson.dart';
import '../screens/book_dokkai_screen.dart';
import '../screens/calc_game_screen.dart';
import '../screens/eq_group_screen.dart';
import '../screens/shiki_game_screen.dart';
import '../screens/shiki_free_screen.dart';
import '../screens/tsumiki_game_screen.dart';
import 'kokugo_engine.dart';
import 'progress_service.dart';
import 'lesson_opener.dart';

// 小1後期9 (ウィークリーステップ 算数・国語) の もんだい いちらん。
// ぜんぶ クリアすると graduated = true に なり、ふつうの 算数・国語の カテゴリーに くわわる。
class S9Entry {
  final String id;
  final String subject; // 'sansu' | 'kokugo'
  final Map<String, String> title;
  final int count; // もん の かず
  final int difficulty;
  final String icon;
  final WidgetBuilder builder;
  const S9Entry({
    required this.id,
    required this.subject,
    required this.title,
    required this.count,
    required this.difficulty,
    required this.icon,
    required this.builder,
  });
}

class Step9 {
  static const _prefKey = 'step9_graduated';
  static bool graduated = false;
  static const String bookId = BookData.kowareta; // 本の どっかい (国語の とくべつな もんだい)

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      graduated = prefs.getBool(_prefKey) ?? false;
    } catch (_) {}
  }

  // 小1後期9の ぜんぶの もんだいを 1かい ずつ クリアしたら「ぜんぶ おわり」
  static Future<void> check(ProgressService ps) async {
    if (graduated) return;
    for (final e in entries()) {
      if (!ps.isDone(e.id)) return;
    }
    graduated = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, true);
    } catch (_) {}
  }

  static int doneCount(ProgressService ps, String subject) =>
      entries().where((e) => e.subject == subject && ps.isDone(e.id)).length;

  static Map<String, String> _t(String ja, String en, String vi) => {'ja': ja, 'en': en, 'vi': vi};

  // ---------- 算数 ----------
  static final List<TsumikiLesson> tsumiki = [
    TsumikiLesson(
      id: 'S9M01',
      title: _t('つみ木を つんだ かたち (1)', 'Stacked Blocks (1)', 'Khối gỗ xếp chồng (1)'),
      question: _t(
        'つみ木を つんだ かたちを、正めん・ま上・右 から 見ました。ますに つみ木の かずを かいて、つんで ある つみ木の かずを こたえましょう。',
        'Blocks were stacked. Write the number of blocks in each square of the front, top and right views, then answer how many blocks there are.',
        'Khối gỗ được xếp chồng, nhìn từ trước, trên và phải. Điền số khối gỗ vào từng ô rồi trả lời tổng số khối gỗ.',
      ),
      h: const [
        [1, 0, 0],
        [1, 1, 0],
        [3, 2, 1],
      ],
    ),
    TsumikiLesson(
      id: 'S9M02',
      title: _t('つみ木を つんだ かたち (2)', 'Stacked Blocks (2)', 'Khối gỗ xếp chồng (2)'),
      question: _t(
        'つみ木を つんだ かたちを、正めん・ま上・右 から 見ました。ますに つみ木の かずを かいて、つんで ある つみ木の かずを こたえましょう。',
        'Blocks were stacked. Write the number of blocks in each square of the front, top and right views, then answer how many blocks there are.',
        'Khối gỗ được xếp chồng, nhìn từ trước, trên và phải. Điền số khối gỗ vào từng ô rồi trả lời tổng số khối gỗ.',
      ),
      h: const [
        [1, 1, 1],
        [2, 1, 0],
        [3, 2, 2],
      ],
      difficulty: 3,
    ),
  ];

  static final List<CalcLesson> calcs = [
    CalcLesson(
      id: 'S9M03',
      title: _t('えにかずを 入れよう ❶', 'Pictures as Numbers 1', 'Hình thay số ❶'),
      question: _t(
        '♥＋♥＋★＋★＝16 のとき、□に あてはまる かずを かきましょう。（おなじ かたちは おなじ かずだよ）',
        'When ♥+♥+★+★=16, write the number for each □. (The same shape is the same number.)',
        'Khi ♥+♥+★+★=16, hãy điền số vào □. (Hình giống nhau thì số giống nhau)',
      ),
      items: [
        CalcItem('♥＋★＋♥＋★＝□', 16, visual: 'hs1', hint: _t(
          'ずを 見よう。もとの しきは「♥＋♥＋★＋★＝16」だよ。\nたし算は、ならべる じゅんばんを かえても こたえは かわらないよ。\n♥は 2つ、★も 2つ。つかって いる かずは おなじだね。\nだから この しきの こたえは、もとの しきの こたえと おなじに なるよ。',
          'Look at the picture. The original equation is 「♥+♥+★+★=16」.\nIn addition, changing the order does not change the answer.\nThere are two ♥ and two ★ — the same numbers are used.\nSo this equation has the same answer as the original one.',
          'Hãy xem hình. Phép tính ban đầu là 「♥+♥+★+★=16」.\nVới phép cộng, đổi thứ tự thì kết quả không đổi.\nCó 2 ♥ và 2 ★ — dùng đúng những số giống nhau.\nVì vậy kết quả của phép tính này giống phép tính ban đầu.')),
        CalcItem('♥＋★＝□', 8, visual: 'hs2', hint: _t(
          '♥＋♥＋★＋★＝16 を「♥＋★」の ペアに わけて みよう。\nペアが 2つ ならんで いて、ぜんぶで 16 だね。\n2つの ペアは おなじ かずだよ。\nだから「おなじ かずを 2つ たして 16」に なる かずを さがそう。\n□＋□＝16 の □が ♥＋★ の かずだよ。',
          'Split ♥+♥+★+★=16 into pairs of 「♥+★」.\nThere are two pairs, and together they make 16.\nThe two pairs are the same number.\nSo find the number that gives 16 when you add it to itself.\n□+□=16 — that □ is the value of ♥+★.',
          'Hãy chia ♥+♥+★+★=16 thành các cặp 「♥+★」.\nCó 2 cặp và tổng cộng là 16.\nHai cặp là hai số bằng nhau.\nVậy hãy tìm số mà cộng với chính nó được 16.\n□+□=16 — □ đó chính là giá trị của ♥+★.')),
        CalcItem('♥＋★＋♥＋★＋♥＋★＝□', 24, visual: 'hs3', hint: _t(
          '「♥＋★」の ペアが 3つ ならんで いるよ。\n(2)で ♥＋★ の かずが わかったね。\nそれを 3つ たせば いいんだ。\n「(2)の こたえ ＋ (2)の こたえ ＋ (2)の こたえ」を ノートで けいさんして みよう！',
          'There are three pairs of 「♥+★」.\nYou found the value of ♥+★ in (2).\nJust add that value three times.\nOn the notepad, calculate 「(2) + (2) + (2)」!',
          'Có 3 cặp 「♥+★」.\nỞ câu (2) con đã biết giá trị của ♥+★.\nChỉ cần cộng giá trị đó 3 lần.\nHãy tính nháp 「(2) + (2) + (2)」!')),
        CalcItem('♥が 5のとき、★は □', 3, visual: 'hs4', hint: _t(
          '(2)で わかった「♥＋★」の かずを つかうよ。\n♥が 5 だから「5 ＋ ★ ＝ ♥＋★の かず」と なるね。\n5に なにを たすと その かずに なるかな？\nこれは「5 ＋ □ ＝ ○」の ぎゃくさんと おなじだよ。ノートで けいさんして みよう！',
          'Use the value of 「♥+★」 you found in (2).\nSince ♥ is 5, we have 「5 + ★ = value of ♥+★」.\nWhat do you add to 5 to get that number?\nIt is the same as the reverse calculation 「5 + □ = ○」. Try it on the notepad!',
          'Dùng giá trị 「♥+★」 đã biết ở câu (2).\nVì ♥ là 5 nên 「5 + ★ = giá trị của ♥+★」.\nCộng 5 với số nào thì được số đó?\nĐây là phép tính ngược 「5 + □ = ○」. Hãy tính nháp nhé!')),
      ],
      difficulty: 2,
    ),
    CalcLesson(
      id: 'S9M04',
      title: _t('ぎゃくさん', 'Reverse Calculation', 'Phép tính ngược'),
      question: _t('□に あてはまる かずを かきましょう。', 'Write the number that fits in each □.', 'Điền số thích hợp vào □.'),
      items: const [
        CalcItem('2+□=3', 1),
        CalcItem('5+□=9', 4),
        CalcItem('3+□=7', 4),
        CalcItem('□+4=9', 5),
        CalcItem('7−□=3', 4),
        CalcItem('□−3=3', 6),
      ],
      difficulty: 1,
    ),
  ];

  // おなじ かずを さがそう: しき 2〜3こ ごとに 1もん。ぜんぶの かたちの かずを こたえる。
  static final List<EqGroupLesson> eqLessons = [
    EqGroupLesson(
      id: 'S9M05',
      title: _t('おなじ かずを さがそう ①', 'Find the Same Number 1', 'Tìm số giống nhau ①'),
      question: _t(
        'おなじ かたちの ところには、おなじ かずが 入るよ。どんな かずを 入れたら いいかな？ ぜんぶの かたちの かずを こたえよう。',
        'The same shape stands for the same number. Which numbers fit? Answer for every shape.',
        'Hình giống nhau là số giống nhau. Số nào phù hợp? Hãy trả lời số của tất cả các hình.',
      ),
      groups: [
        EqGroup(
          eqs: const [EqEq('●', '＋', '●', 8)],
          vars: const ['●'],
          answers: const [4],
          think: _t(
            '●が 2つ あるね。おなじ かたちは おなじ かずだよ。\n「●＋●＝8」は「おなじ かずを 2つ たして 8」と いう ことだよ。\n1＋1、2＋2、3＋3…と じゅんばんに ためして、8に なる かずを さがそう。',
            'There are two ●. The same shape is the same number.\n「●+●=8」 means 「the same number added twice makes 8」.\nTry 1+1, 2+2, 3+3… in order and find the number that makes 8.',
            'Có 2 hình ●. Hình giống nhau là số giống nhau.\n「●+●=8」 nghĩa là 「cộng một số với chính nó được 8」.\nHãy thử lần lượt 1+1, 2+2, 3+3… để tìm số cho kết quả 8.',
          ),
        ),
        EqGroup(
          eqs: const [EqEq('☆', '−', '◆', 3), EqEq('◆', '＋', '◆', 10)],
          vars: const ['☆', '◆'],
          answers: const [8, 5],
          think: _t(
            'ひき算の「☆−◆＝3」だけでは、かずが きまらないよ。\nまず ◆だけの しき「◆＋◆＝10」から かんがえよう。\nおなじ かずを 2つ たして 10に なる かずが ◆だよ。\n◆が わかったら「☆−◆＝3」の ◆に その かずを 入れて、☆を ぎゃくさんで もとめよう。',
            'The subtraction 「☆−◆=3」 alone cannot fix the numbers.\nStart with the equation that has only ◆: 「◆+◆=10」.\nThe number that makes 10 when added to itself is ◆.\nOnce you know ◆, put it into 「☆−◆=3」 and find ☆ by reverse calculation.',
            'Chỉ với phép trừ 「☆−◆=3」 thì chưa xác định được số.\nHãy bắt đầu từ phép tính chỉ có ◆: 「◆+◆=10」.\nSố cộng với chính nó được 10 chính là ◆.\nBiết ◆ rồi, thay vào 「☆−◆=3」 và tìm ☆ bằng phép tính ngược.',
          ),
        ),
        EqGroup(
          eqs: const [EqEq('△', '＋', '■', 10), EqEq('■', '−', '△', 2)],
          vars: const ['△', '■'],
          answers: const [4, 6],
          think: _t(
            'まず たし算の「△＋■＝10」に なる かずの くみあわせを ぜんぶ ならべて みよう。\n（0と10・1と9・2と8…）ノートに かいて いこう。\nつぎに、ならべた くみを ひとつずつ「■−△＝2」に あてはめて みよう。\nひき算の しきも ただしく なる くみが こたえだよ。',
            'First list every pair of numbers that makes 「△+■=10」.\n(0 and 10, 1 and 9, 2 and 8…) Write them on the notepad.\nThen test each pair in 「■−△=2」.\nThe pair that also makes the subtraction true is the answer.',
            'Trước hết hãy liệt kê mọi cặp số cho 「△+■=10」.\n(0 và 10, 1 và 9, 2 và 8…) Ghi vào bảng nháp.\nSau đó thử từng cặp vào 「■−△=2」.\nCặp nào làm phép trừ cũng đúng chính là đáp án.',
          ),
        ),
      ],
      difficulty: 2,
    ),
    EqGroupLesson(
      id: 'S9M07',
      title: _t('おなじ かずを さがそう ②', 'Find the Same Number 2', 'Tìm số giống nhau ②'),
      question: _t(
        'おなじ かたちの ところには、おなじ かずが 入るよ。どんな かずを 入れたら いいかな？ ぜんぶの かたちの かずを こたえよう。（五かくけいは ◆ で あらわして いるよ）',
        'The same shape stands for the same number. Which numbers fit? Answer for every shape. (The pentagon is shown as ◆.)',
        'Hình giống nhau là số giống nhau. Số nào phù hợp? Hãy trả lời số của tất cả các hình. (Hình ngũ giác được viết là ◆.)',
      ),
      groups: [
        EqGroup(
          eqs: const [EqEq('●', '＋', '△', 4), EqEq('△', '＋', '■', 6), EqEq('■', '＋', '●', 8)],
          vars: const ['●', '△', '■'],
          answers: const [3, 1, 5],
          think: _t(
            '3つの しきの うち、たして いちばん ちいさい「●＋△＝4」から かんがえよう。\n●と△に 入る かずの くみあわせを ぜんぶ ならべよう。（0と4・1と3・2と2…）\nひとつずつ「△＋■＝6」で ■を もとめて、\nそれが「■＋●＝8」にも あうか ためして みよう。\n3つの しきが ぜんぶ あう くみが こたえだよ。',
            'Start with the equation whose sum is the smallest: 「●+△=4」.\nList every pair for ● and △ (0 and 4, 1 and 3, 2 and 2…).\nFor each pair, find ■ from 「△+■=6」,\nthen check whether it also fits 「■+●=8」.\nThe pair that fits all three equations is the answer.',
            'Hãy bắt đầu từ phép tính có tổng nhỏ nhất: 「●+△=4」.\nLiệt kê mọi cặp số cho ● và △ (0 và 4, 1 và 3, 2 và 2…).\nVới mỗi cặp, tìm ■ từ 「△+■=6」,\nrồi kiểm tra xem có đúng với 「■+●=8」 không.\nCặp đúng cả ba phép tính là đáp án.',
          ),
        ),
        EqGroup(
          eqs: const [EqEq('♥', '＋', '★', 7), EqEq('◆', '−', '♥', 2), EqEq('★', '−', '◆', 3)],
          vars: const ['♥', '◆', '★'],
          answers: const [1, 3, 6],
          think: _t(
            'ひき算の しきだけでは かずが きまらないよ。まず たし算の「♥＋★＝7」から かんがえよう。\n♥と★に 入る かずの くみあわせを ぜんぶ ならべよう。（0と7・1と6・2と5…）\nひとつずつ「◆−♥＝2」で ◆を もとめて、\n「★−◆＝3」が ただしく なるか ためして みよう。\n3つの しきが ぜんぶ あう くみが こたえだよ。',
            'Subtraction equations alone cannot fix the numbers. Start with the addition 「♥+★=7」.\nList every pair for ♥ and ★ (0 and 7, 1 and 6, 2 and 5…).\nFor each pair, find ◆ from 「◆−♥=2」,\nthen check whether 「★−◆=3」 is true.\nThe pair that fits all three equations is the answer.',
            'Chỉ với các phép trừ thì chưa xác định được số. Hãy bắt đầu từ phép cộng 「♥+★=7」.\nLiệt kê mọi cặp số cho ♥ và ★ (0 và 7, 1 và 6, 2 và 5…).\nVới mỗi cặp, tìm ◆ từ 「◆−♥=2」,\nrồi kiểm tra xem 「★−◆=3」 có đúng không.\nCặp đúng cả ba phép tính là đáp án.',
          ),
        ),
      ],
      difficulty: 3,
    ),
  ];

  static final ShikiLesson shiki = ShikiLesson(
    id: 'S9M06',
    title: _t('しきを かんせいさせよう ①', 'Complete the Equations 1', 'Hoàn thành phép tính ①'),
    question: _t(
      '1 2 3 4 の かずを □に あてはめて、こたえが 5に なる しきを つくりましょう。1つの しきの 中で おなじ かずは 1かいしか つかえません。おなじ しきを つくらないように しよう！',
      'Put the numbers 1 2 3 4 in the boxes so that each answer is 5. Use each number only once in one equation, and do not make the same equation twice.',
      'Điền các số 1 2 3 4 vào ô để kết quả bằng 5. Trong một phép tính mỗi số chỉ dùng một lần, và không được làm hai phép tính giống nhau.',
    ),
  );

  // 5 2 3 7 を つかって こたえが 10に なる しき (3つの かず)
  static final ShikiLesson shiki10 = ShikiLesson(
    id: 'S9M08',
    title: _t('しきを かんせいさせよう ②', 'Complete the Equations 2', 'Hoàn thành phép tính ②'),
    question: _t(
      '下の □の 中に ある 4つの かずを □に あてはめて、こたえが 10に なる しきを つくりましょう。しきの 中で おなじ かずは 1かいしか つかえません。おなじ しきを つくらないように 気をつけよう！',
      'Put three of the four numbers in the boxes so that each answer is 10. Use each number only once in one equation, and do not make the same equation twice.',
      'Điền 3 trong 4 số vào ô để kết quả bằng 10. Trong một phép tính mỗi số chỉ dùng một lần, và không được làm hai phép tính giống nhau.',
    ),
    nums: const [5, 2, 3, 7],
    target: 10,
    pats: const ['a+b+c', 'a+b-c', 'a-b+c'],
    counts: const [6, 2, 2],
    example: const ['3 ＋ 7 ＝ 10', '7 ＋ 3 ＝ 10'],
    difficulty: 3,
  );

  // 【 】の かずを ぜんぶ つかって ただしい しきを 1つ
  static final ShikiFreeLesson shikiFree = ShikiFreeLesson(
    id: 'S9M09',
    title: _t('しきを かんせいさせよう ③', 'Complete the Equations 3', 'Hoàn thành phép tính ③'),
    question: _t(
      '【 】の 中の かずを ぜんぶ つかって、正しい しきを 1つ かんせいさせましょう。（＋と−は タップで かえられるよ）',
      'Use all the numbers in 【 】 to make one correct equation. (Tap ＋/− to switch.)',
      'Dùng hết các số trong 【 】 để hoàn thành một phép tính đúng. (Chạm ＋/− để đổi dấu.)',
    ),
    sets: const [
      [4, 5, 6, 7],
      [1, 3, 5, 7],
      [2, 6, 10, 14],
      [7, 8, 9, 10, 16],
    ],
    difficulty: 3,
  );

  static List<ShikiLesson> get shikis => [shiki, shiki10];

  // ---------- ぜんぶの いちらん ----------
  static List<S9Entry> entries() {
    final out = <S9Entry>[];
    for (final l in tsumiki) {
      out.add(S9Entry(
        id: l.id,
        subject: 'sansu',
        title: l.title,
        count: 1,
        difficulty: l.difficulty,
        icon: '📦',
        builder: (_) => TsumikiGameScreen(lesson: l),
      ));
    }
    for (final l in calcs) {
      out.add(S9Entry(
        id: l.id,
        subject: 'sansu',
        title: l.title,
        count: l.items.length,
        difficulty: l.difficulty,
        icon: '➕',
        builder: (_) => CalcGameScreen(lesson: l),
      ));
    }
    for (final l in eqLessons) {
      out.add(S9Entry(
        id: l.id,
        subject: 'sansu',
        title: l.title,
        count: l.groups.length,
        difficulty: l.difficulty,
        icon: '🔷',
        builder: (_) => EqGroupScreen(lesson: l),
      ));
    }
    for (final l in shikis) {
      out.add(S9Entry(
        id: l.id,
        subject: 'sansu',
        title: l.title,
        count: l.totalRows,
        difficulty: l.difficulty,
        icon: '🔢',
        builder: (_) => ShikiGameScreen(lesson: l),
      ));
    }
    out.add(S9Entry(
      id: shikiFree.id,
      subject: 'sansu',
      title: shikiFree.title,
      count: shikiFree.sets.length,
      difficulty: shikiFree.difficulty,
      icon: '🔢',
      builder: (_) => ShikiFreeScreen(lesson: shikiFree),
    ));
    for (final k in KokugoEngine.step9()) {
      out.add(S9Entry(
        id: k.id,
        subject: 'kokugo',
        title: k.title,
        count: k.kind == 'kanjipair' ? 10 : k.items.length,
        difficulty: k.difficulty,
        icon: _kokugoIcon(k),
        builder: (_) => LessonOpener.kokugoScreen(k),
      ));
    }
    // 本の ような どっかい (えらぶ・ならべる 式の 記述もんだい)
    out.add(S9Entry(
      id: BookData.kowareta1000.id,
      subject: 'kokugo',
      title: BookData.kowareta1000.title,
      count: BookData.kowareta1000.qs.length,
      difficulty: BookData.kowareta1000.difficulty,
      icon: '📚',
      builder: (_) => BookDokkaiScreen(lesson: BookData.kowareta1000),
    ));
    return out;
  }

  static String _kokugoIcon(KokugoLesson k) {
    switch (k.kind) {
      case 'kaki':
        return '✍️';
      case 'yomi':
        return '🔤';
      case 'kanjipair':
        return '🀄';
      case 'erabu':
        return '↔️';
      case 'bunsaku':
        return '📝';
      default:
        return '📖';
    }
  }

  // id から さがす
  static S9Entry? byId(String id) {
    for (final e in entries()) {
      if (e.id == id) return e;
    }
    return null;
  }

  // 算数の カテゴリーに くわわった ときの「けいさん」の もんだい
  static List<CalcLesson> get graduatedCalcs => graduated ? calcs : const [];
}
