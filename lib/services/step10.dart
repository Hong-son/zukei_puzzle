import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/kokugo_lesson.dart';
import '../models/step9_lesson.dart';
import '../models/step10_lesson.dart';
import '../models/book_dokkai_tsuribashi.dart';
import '../models/kasa_lesson.dart';
import '../screens/book_dokkai_screen.dart';
import '../screens/kasa_screen.dart';
import '../screens/fill_puzzle_screen.dart';
import '../screens/shiki_free_screen.dart';
import '../screens/tsumiki_game_screen.dart';
import 'kokugo_engine.dart';
import 'progress_service.dart';
import 'lesson_opener.dart';
import 'step9.dart';

// 小1後期10 (ウィークリーステップ 算数・国語) の もんだい いちらん。
// 小1後期9 と おなじ しくみ: ぜんぶ クリアすると graduated = true に なり、
// ふつうの 算数・国語の カテゴリーに くわわる。
class Step10 {
  static const _prefKey = 'step10_graduated';
  static bool graduated = false;
  static const String bookId = BookDataTsuri.id; // 本の どっかい「つりばしわたれ」

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      graduated = prefs.getBool(_prefKey) ?? false;
    } catch (_) {}
  }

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
      id: 'S10M01',
      title: _t('つみ木を つんだ かたち ①', 'Stacked Blocks 1', 'Khối gỗ xếp chồng ①'),
      question: _t(
        'つんで ある つみ木を 正めん・ま上・右から 見た ときの かたちに、そこに ある つみ木の かずを かきましょう。また、ぜんぶで なんこの つみ木が あるか こたえましょう。',
        'Write the number of blocks in each square of the front, top and right views, then answer how many blocks there are in all.',
        'Điền số khối gỗ vào từng ô khi nhìn từ trước, trên và phải, rồi trả lời tổng số khối gỗ.',
      ),
      h: const [
        [1, 1, 1],
        [1, 2, 0],
        [2, 2, 2],
      ],
      difficulty: 3,
    ),
    TsumikiLesson(
      id: 'S10M02',
      title: _t('つみ木を つんだ かたち ②', 'Stacked Blocks 2', 'Khối gỗ xếp chồng ②'),
      question: _t(
        'つんで ある つみ木を 正めん・ま上・右から 見た ときの かたちに、そこに ある つみ木の かずを かきましょう。また、ぜんぶで なんこの つみ木が あるか こたえましょう。',
        'Write the number of blocks in each square of the front, top and right views, then answer how many blocks there are in all.',
        'Điền số khối gỗ vào từng ô khi nhìn từ trước, trên và phải, rồi trả lời tổng số khối gỗ.',
      ),
      h: const [
        [1, 0, 1],
        [2, 1, 2],
        [3, 2, 3],
      ],
      difficulty: 3,
    ),
  ];

  // かずの へんしん: A = ＋3 / B = −2 / C = −3
  static final FillLesson henshin = FillLesson(
    id: 'S10M03',
    title: _t('かずの へんしん', 'Number Transformation', 'Biến đổi số'),
    question: _t(
      'やじるしは、かずを へんしんさせる やじるしです。それぞれ どんな きまりで へんしんさせるのか かんがえて、□に かずを かきましょう。（まずは やじるしの 左がわと 右がわの かずの 大きさを くらべてみよう）',
      'Each arrow changes a number by a rule. Find each rule and write the numbers in the □. (First, compare the number on the left and right of the arrow.)',
      'Mỗi mũi tên biến đổi số theo một quy tắc. Hãy tìm quy tắc và điền số vào □. (Trước hết hãy so sánh số bên trái và bên phải mũi tên.)',
    ),
    puzzles: [
      FillPuzzle.henshin(ruleArrow: 'A', nodes: const [
        [1, 4],
        [4, 7],
        [3, null],
      ], arrows: const [
        ['A'],
        ['A'],
        ['A'],
      ]),
      FillPuzzle.henshin(ruleArrow: 'B', nodes: const [
        [3, 1],
        [8, 6],
        [5, null],
      ], arrows: const [
        ['B'],
        ['B'],
        ['B'],
      ]),
      FillPuzzle.henshin(ruleArrow: 'C', nodes: const [
        [9, 6],
        [5, 2],
        [8, null],
      ], arrows: const [
        ['C'],
        ['C'],
        ['C'],
      ]),
      FillPuzzle.henshin(nodes: const [
        [3, null, null, null],
      ], arrows: const [
        ['A', 'B', 'C'],
      ]),
      FillPuzzle.henshin(nodes: const [
        [null, 3, null, null],
      ], arrows: const [
        ['C', 'B', 'A'],
      ]),
      FillPuzzle.henshin(nodes: const [
        [null, null, null, 3],
      ], arrows: const [
        ['A', 'C', 'B'],
      ]),
    ],
    difficulty: 3,
  );

  static const String _magicQ_ja =
      'たて・よこ・ななめの 3つの かずを 足すと、ぜんぶ おなじに なるように します。なにも かいていない ますに かずを かきましょう。';

  static Map<String, String> _magicQ() => _t(
        _magicQ_ja,
        'The numbers in every row, column and diagonal must add up to the same total. Fill in the empty squares.',
        'Tổng 3 số theo hàng ngang, hàng dọc và đường chéo đều phải bằng nhau. Hãy điền số vào các ô trống.',
      );

  static final FillLesson magic1 = FillLesson(
    id: 'S10M04',
    title: _t('まほうじん ①', 'Magic Squares 1', 'Ô vuông ma thuật ①'),
    question: _magicQ(),
    puzzles: [
      FillPuzzle.magic(
        grid: const [4, 0, 0, 8, 7, 0, 0, 0, 10],
        solution: const [4, 12, 5, 8, 7, 6, 9, 2, 10],
        hint: _t(
          'ななめの 4・7・10 は ぜんぶ そろって いるね。\n4 ＋ 7 ＋ 10 ＝ 21。たて・よこ・ななめの ごうけいは ぜんぶ 21 だよ。\nつぎに 2ばんめの ぎょう「8 ＋ 7 ＋ □ ＝ 21」の □を もとめよう。\nそのあと、のこった ますも「ごうけい 21」に なるように 1つずつ きめよう。',
          'The diagonal 4, 7, 10 is complete.\n4 + 7 + 10 = 21, so every row, column and diagonal adds up to 21.\nNext, find the □ in the middle row 「8 + 7 + □ = 21」.\nThen fill the other squares one by one so that each line makes 21.',
          'Đường chéo 4, 7, 10 đã đủ.\n4 + 7 + 10 = 21 nên mọi hàng, cột và đường chéo đều có tổng 21.\nTiếp theo tìm □ ở hàng giữa 「8 + 7 + □ = 21」.\nSau đó điền từng ô còn lại sao cho mỗi đường có tổng 21.',
        ),
      ),
      FillPuzzle.magic(
        grid: const [4, 3, 0, 0, 5, 0, 0, 7, 0],
        solution: const [4, 3, 8, 9, 5, 1, 2, 7, 6],
        hint: _t(
          'まん中の たての れつは 3 ＋ 5 ＋ 7 ＝ 15。たて・よこ・ななめの ごうけいは ぜんぶ 15 だよ。\nさいしょの ぎょうは「4 ＋ 3 ＋ □ ＝ 15」。\nつぎに 左上の 4 と まん中の 5 を とおる ななめ「4 ＋ 5 ＋ □ ＝ 15」で、右下の □も わかるよ。',
          'The middle column is 3 + 5 + 7 = 15, so every line adds up to 15.\nThe top row is 「4 + 3 + □ = 15」.\nThe diagonal through 4 and 5 is 「4 + 5 + □ = 15」, which gives the bottom-right □.',
          'Cột giữa là 3 + 5 + 7 = 15 nên mọi đường đều có tổng 15.\nHàng trên là 「4 + 3 + □ = 15」.\nĐường chéo qua 4 và 5 là 「4 + 5 + □ = 15」, cho ta ô □ ở góc dưới bên phải.',
        ),
      ),
      FillPuzzle.magic(
        grid: const [0, 12, 0, 0, 8, 0, 9, 4, 0],
        solution: const [5, 12, 7, 10, 8, 6, 9, 4, 11],
        hint: _t(
          'まん中の たての れつは 12 ＋ 8 ＋ 4 ＝ 24。ごうけいは ぜんぶ 24 だよ。\nいちばん下の ぎょうは「9 ＋ 4 ＋ □ ＝ 24」。\nつぎに 右上から 左下への ななめ「□ ＋ 8 ＋ 9 ＝ 24」で、右上の □も わかるよ。',
          'The middle column is 12 + 8 + 4 = 24, so every line adds up to 24.\nThe bottom row is 「9 + 4 + □ = 24」.\nThe diagonal from top-right to bottom-left is 「□ + 8 + 9 = 24」, which gives the top-right □.',
          'Cột giữa là 12 + 8 + 4 = 24 nên mọi đường đều có tổng 24.\nHàng dưới là 「9 + 4 + □ = 24」.\nĐường chéo từ góc trên phải xuống góc dưới trái là 「□ + 8 + 9 = 24」, cho ta ô □ ở góc trên phải.',
        ),
      ),
    ],
    difficulty: 3,
  );

  static final FillLesson magic2 = FillLesson(
    id: 'S10M05',
    title: _t('まほうじん ②（むずかしい）', 'Magic Squares 2 (hard)', 'Ô vuông ma thuật ② (khó)'),
    question: _magicQ(),
    puzzles: [
      FillPuzzle.magic(
        grid: const [6, 13, 0, 0, 0, 7, 10, 5, 0],
        solution: const [6, 13, 8, 11, 9, 7, 10, 5, 12],
        hint: _t(
          'ごうけいが まだ わからない ときは、2つの せんを くらべよう！\n「どちらにも ある ます」を とりのぞくのが コツだよ。\n（したの アニメを 見てね。▶で さいせい、⏸で とめられるよ）',
          'When the total is unknown, compare two lines!\nThe trick is to remove the square that is in both lines.\n（Watch the animation below. ▶ plays and ⏸ pauses.）',
          'Khi chưa biết tổng, hãy so sánh hai đường!\nMẹo là bỏ đi ô có trong cả hai đường.\n（Hãy xem hoạt cảnh bên dưới. ▶ để phát, ⏸ để dừng.）',
        ),
        steps: const [
          MagicStep.cmp(
            a: [0, 1, 2],
            b: [2, 5, 8],
            common: 2,
            target: 8,
            la: ['1ぎょうめ', 'the top row', 'hàng trên'],
            lb: ['いちばん右の れつ', 'the right column', 'cột bên phải'],
          ),
          MagicStep.total(line: [6, 7, 8], la: ['いちばん下の ぎょう', 'the bottom row', 'hàng dưới']),
        ],
      ),
      FillPuzzle.magic(
        grid: const [9, 0, 0, 0, 7, 6, 0, 0, 0],
        solution: const [9, 2, 10, 8, 7, 6, 4, 12, 5],
        hint: _t(
          'ごうけいが まだ わからない ときは、2つの せんを くらべよう！\n「どちらにも ある ます」を とりのぞくのが コツだよ。\n（したの アニメを 見てね。▶で さいせい、⏸で とめられるよ）',
          'When the total is unknown, compare two lines!\nThe trick is to remove the square that is in both lines.\n（Watch the animation below. ▶ plays and ⏸ pauses.）',
          'Khi chưa biết tổng, hãy so sánh hai đường!\nMẹo là bỏ đi ô có trong cả hai đường.\n（Hãy xem hoạt cảnh bên dưới. ▶ để phát, ⏸ để dừng.）',
        ),
        steps: const [
          MagicStep.cmp(
            a: [0, 3, 6],
            b: [3, 4, 5],
            common: 3,
            target: 6,
            la: ['ひだりの たての れつ', 'the left column', 'cột bên trái'],
            lb: ['2ぎょうめ', 'the middle row', 'hàng giữa'],
          ),
          MagicStep.cmp(
            a: [2, 4, 6],
            b: [2, 5, 8],
            common: 2,
            target: 8,
            la: ['右上から 左下への ななめ', 'the diagonal from top-right to bottom-left', 'đường chéo từ trên phải xuống dưới trái'],
            lb: ['右の れつ', 'the right column', 'cột bên phải'],
          ),
          MagicStep.total(
              line: [0, 4, 8],
              la: ['左上から 右下への ななめ', 'the diagonal from top-left to bottom-right', 'đường chéo từ trên trái xuống dưới phải']),
        ],
      ),
    ],
    difficulty: 4,
  );

  // 【 】の かずを ぜんぶ つかって ただしい しきを 1つ
  static final ShikiFreeLesson shikiFree = ShikiFreeLesson(
    id: 'S10M06',
    title: _t('しきを かんせいさせよう', 'Complete the Equations', 'Hoàn thành phép tính'),
    question: _t(
      '【 】の 中の かずを ぜんぶ つかって、正しい しきを 1つ かんせいさせましょう。（＋と−は タップで かえられるよ）',
      'Use all the numbers in 【 】 to make one correct equation. (Tap ＋/− to switch.)',
      'Dùng hết các số trong 【 】 để hoàn thành một phép tính đúng. (Chạm ＋/− để đổi dấu.)',
    ),
    sets: const [
      [2, 3, 5, 6],
      [3, 5, 6, 7, 9],
      [5, 6, 8, 9, 10],
      [3, 7, 9, 13, 14],
    ],
    difficulty: 3,
  );

  static Map<String, String> _hissanQ() => _t(
        '【 】の 中の かずを ぜんぶ つかって、たしざんと ひきざんの ひっさんを かんせいさせましょう。',
        'Use all the numbers in 【 】 to complete each column addition or subtraction.',
        'Dùng hết các số trong 【 】 để hoàn thành các phép cộng, trừ đặt tính.',
      );

  static final FillLesson hissan1 = FillLesson(
    id: 'S10M07',
    title: _t('ひっさんを かんせいさせよう ①', 'Complete the Column Math 1', 'Hoàn thành phép tính đặt tính ①'),
    question: _hissanQ(),
    puzzles: [
      FillPuzzle.hissan(
        op: '+',
        cells: const [null, 3, null, null, 3, 7],
        digits: const [1, 2, 3, 3, 4, 7],
        hint: _t(
          'もう かいて ある 3・3・7 を のぞくと、のこりの かずは 1・2・4 だよ。\nまず 一のくらいから。「3 ＋ □ ＝ 7」の □は いくつ？\nつぎに 十のくらい。のこった 2つの かずを つかって「□ ＋ □ ＝ 3」に なる くみあわせを さがそう。',
          'Without the 3, 3, 7 already written, the remaining numbers are 1, 2, 4.\nStart with the ones place: what is the □ in 「3 + □ = 7」?\nThen the tens place: find two of the remaining numbers that make 「□ + □ = 3」.',
          'Bỏ các số 3, 3, 7 đã viết, các số còn lại là 1, 2, 4.\nBắt đầu từ hàng đơn vị: □ trong 「3 + □ = 7」 là mấy?\nTiếp theo hàng chục: tìm hai số còn lại sao cho 「□ + □ = 3」.',
        ),
      ),
      FillPuzzle.hissan(
        op: '-',
        cells: const [null, 2, 3, null, null, 1],
        digits: const [1, 1, 2, 3, 6, 9],
        hint: _t(
          'もう かいて ある 2・3・1 を のぞくと、のこりの かずは 1・6・9 だよ。\nまず 一のくらい「2 − □ ＝ 1」の □を もとめよう。\nつぎに 十のくらい「□ − 3 ＝ □」。のこった 2つの かずで、ひき算が できる ものを さがそう。',
          'Without the 2, 3, 1 already written, the remaining numbers are 1, 6, 9.\nFirst the ones place: find the □ in 「2 − □ = 1」.\nThen the tens place 「□ − 3 = □」: use the two remaining numbers to make a subtraction that works.',
          'Bỏ các số 2, 3, 1 đã viết, các số còn lại là 1, 6, 9.\nTrước hết hàng đơn vị: tìm □ trong 「2 − □ = 1」.\nTiếp theo hàng chục 「□ − 3 = □」: dùng hai số còn lại để tạo phép trừ đúng.',
        ),
      ),
      FillPuzzle.hissan(
        op: '+',
        cells: const [3, null, null, 7, null, null],
        digits: const [2, 3, 5, 7, 8, 9],
        hint: _t(
          'かいて ある 3 と 7 を のぞくと、のこりの かずは 2・5・8・9 だよ。\n一のくらいは「□ ＋ 7」。2・5・8・9 の どれを たすと、こたえも のこりの かずに なるかな？ ひとつずつ ためして みよう。\n十のくらいは「3 ＋ □」で、のこった かずが こたえに なるよ。',
          'Without the 3 and 7 already written, the remaining numbers are 2, 5, 8, 9.\nThe ones place is 「□ + 7」. Try 2, 5, 8, 9 one by one: which one gives an answer that is also among the remaining numbers?\nThe tens place is 「3 + □」, and the answer must be one of the numbers left.',
          'Bỏ số 3 và 7 đã viết, các số còn lại là 2, 5, 8, 9.\nHàng đơn vị là 「□ + 7」. Thử lần lượt 2, 5, 8, 9: số nào cho kết quả cũng nằm trong các số còn lại?\nHàng chục là 「3 + □」, kết quả phải là một trong các số còn lại.',
        ),
      ),
    ],
    difficulty: 3,
  );

  static final FillLesson hissan2 = FillLesson(
    id: 'S10M08',
    title: _t('ひっさんを かんせいさせよう ②', 'Complete the Column Math 2', 'Hoàn thành phép tính đặt tính ②'),
    question: _hissanQ(),
    puzzles: [
      FillPuzzle.hissan(
        op: '-',
        cells: const [null, 8, 5, null, null, null],
        digits: const [2, 4, 4, 5, 7, 8],
        hint: _t(
          'かいて ある 8 と 5 を のぞくと、のこりの かずは 2・4・4・7 だよ。\nひき算は、ひかれる かず（上）の ほうが 大きいよ。\n十のくらいは「□ − 5 ＝ □」。のこりの 4つから 2つ えらんで、ひき算が できる くみあわせを さがそう。\n一のくらいは「8 − □ ＝ □」。のこりの 2つの かずで たしかめよう。',
          'Without the 8 and 5 already written, the remaining numbers are 2, 4, 4, 7.\nIn subtraction, the top number is the larger one.\nTens place 「□ − 5 = □」: choose two of the four remaining numbers that make a correct subtraction.\nOnes place 「8 − □ = □」: check with the last two numbers.',
          'Bỏ số 8 và 5 đã viết, các số còn lại là 2, 4, 4, 7.\nVới phép trừ, số ở trên (số bị trừ) là số lớn hơn.\nHàng chục 「□ − 5 = □」: chọn hai trong bốn số còn lại để được phép trừ đúng.\nHàng đơn vị 「8 − □ = □」: kiểm tra bằng hai số còn lại.',
        ),
      ),
      FillPuzzle.hissan(
        op: '+',
        cells: const [null, null, null, null, null, 7],
        digits: const [2, 3, 5, 6, 7, 9],
        hint: _t(
          'こたえの 一のくらいの 7 は もう かいて あるよ。のこりの かずは 2・3・5・6・9。\n一のくらいは「□ ＋ □ ＝ 7」（くりあがりなし）。のこりの かずから、たして 7に なる 2つを さがそう。\nそのあと 十のくらいは、のこった 3つの かずで「□ ＋ □ ＝ □」に なるよ。',
          'The 7 in the ones place of the answer is already written. The remaining numbers are 2, 3, 5, 6, 9.\nOnes place 「□ + □ = 7」 (no carrying): find two of them that add up to 7.\nThen the tens place uses the last three numbers as 「□ + □ = □」.',
          'Số 7 ở hàng đơn vị của kết quả đã viết sẵn. Các số còn lại là 2, 3, 5, 6, 9.\nHàng đơn vị 「□ + □ = 7」 (không nhớ): tìm hai số cộng lại bằng 7.\nSau đó hàng chục dùng ba số còn lại: 「□ + □ = □」.',
        ),
      ),
      FillPuzzle.hissan(
        op: '-',
        cells: const [null, null, null, 0, null, null],
        digits: const [0, 1, 7, 8, 8, 8],
        hint: _t(
          'かいて ある 0 を のぞくと、のこりの かずは 1・7・8・8・8 だよ。\n一のくらいは「□ − 0 ＝ □」。0を ひいても かずは かわらないから、2つの □は おなじ かずだよ。のこりの 中で おなじ かずが ある ものは？\nつぎに 十のくらい「□ − □ ＝ □」。のこった 3つの かずで ひき算を つくろう。',
          'Without the 0 already written, the remaining numbers are 1, 7, 8, 8, 8.\nOnes place 「□ − 0 = □」: subtracting 0 changes nothing, so both □ are the same number. Which number appears more than once?\nThen the tens place 「□ − □ = □」: make a subtraction with the last three numbers.',
          'Bỏ số 0 đã viết, các số còn lại là 1, 7, 8, 8, 8.\nHàng đơn vị 「□ − 0 = □」: trừ 0 thì số không đổi nên hai ô □ là cùng một số. Số nào xuất hiện nhiều lần?\nTiếp theo hàng chục 「□ − □ = □」: dùng ba số còn lại để tạo phép trừ.',
        ),
      ),
    ],
    difficulty: 3,
  );

  // かさを くらべよう (さんすうじっけんしつ): ますの かずで 水の かさを くらべる
  static final KasaLesson kasa = KasaLesson(
    id: 'S10M09',
    title: _t('かさを くらべよう', 'Compare the Volume', 'So sánh thể tích nước'),
    question: _t(
      'ますの かずを かぞえて、水の かさを くらべましょう。',
      'Count the squares and compare the amounts of water.',
      'Hãy đếm số ô vuông để so sánh lượng nước.',
    ),
    tanks: const [
      [1, 1],
      [2, 1],
      [2, 2],
      [3, 2],
      [3, 4],
    ],
    cups: const [6, 8, 7, 5, 9],
    ratioPair: const [3, 1],
    sumPair: const [1, 2],
    cupRank: 2,
    difficulty: 2,
  );

  static List<FillLesson> get fills => [henshin, magic1, magic2, hissan1, hissan2];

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
    out.add(_fill(henshin, '➡️'));
    out.add(_fill(magic1, '🔲'));
    out.add(_fill(magic2, '🔲'));
    out.add(S9Entry(
      id: shikiFree.id,
      subject: 'sansu',
      title: shikiFree.title,
      count: shikiFree.sets.length,
      difficulty: shikiFree.difficulty,
      icon: '🔢',
      builder: (_) => ShikiFreeScreen(lesson: shikiFree),
    ));
    out.add(S9Entry(
      id: kasa.id,
      subject: 'sansu',
      title: kasa.title,
      count: 3,
      difficulty: kasa.difficulty,
      icon: '💧',
      builder: (_) => KasaScreen(lesson: kasa),
    ));
    out.add(_fill(hissan1, '🧮'));
    out.add(_fill(hissan2, '🧮'));
    for (final k in KokugoEngine.step10()) {
      out.add(S9Entry(
        id: k.id,
        subject: 'kokugo',
        title: k.title,
        count: k.items.length,
        difficulty: k.difficulty,
        icon: _kokugoIcon(k),
        builder: (_) => LessonOpener.kokugoScreen(k),
      ));
    }
    // 本の ような どっかい (えらぶ・ならべる 式の 記述もんだい)
    out.add(S9Entry(
      id: BookDataTsuri.tsuribashi.id,
      subject: 'kokugo',
      title: BookDataTsuri.tsuribashi.title,
      count: BookDataTsuri.tsuribashi.qs.length,
      difficulty: BookDataTsuri.tsuribashi.difficulty,
      icon: '🌉',
      builder: (_) => BookDokkaiScreen(lesson: BookDataTsuri.tsuribashi),
    ));
    return out;
  }

  static S9Entry _fill(FillLesson l, String icon) => S9Entry(
        id: l.id,
        subject: 'sansu',
        title: l.title,
        count: l.puzzles.length,
        difficulty: l.difficulty,
        icon: icon,
        builder: (_) => FillPuzzleScreen(lesson: l),
      );

  static String _kokugoIcon(KokugoLesson k) {
    switch (k.kind) {
      case 'kaki':
        return '✍️';
      case 'yomi':
        return '🔤';
      case 'narabe':
        return '🧩';
      case 'bunsaku':
        return '📝';
      default:
        return '📖';
    }
  }

  // 算数で ひらく「つみ木・まほうじん・ひっさん」の もんだい (ぜんぶ クリアの あと)
  static Set<String> get customIds => {
        for (final l in tsumiki) l.id,
        for (final l in fills) l.id,
        shikiFree.id,
        kasa.id,
        bookId,
      };

  static S9Entry? byId(String id) {
    for (final e in entries()) {
      if (e.id == id) return e;
    }
    return null;
  }
}
