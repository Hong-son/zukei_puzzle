import 'dart:math';
import '../models/kokugo_lesson.dart';

// どっかい (ぶんしょうを よむ もんだい)。
// ぶんしょうは 本の ものでは なく、おなじ しゅるいの もんだい (きもち・ぬきだし・ようす・わけ・セリフ) を
// れんしゅう できるように つくった オリジナルです。
// 「プリントで やる」もんだい (paper) は、テストの プリントを 見ながら こたえだけ えらぶ ものです。
//
// ぶんしょうの かきかた (paragraphs): だんらくごとの リスト。
//  - String : ふつうの ぶん (漢字《よみ》 で ふりがな、スペースで ことばを くぎる)
//  - [番号, 'ぶん'] : 番号つきの 線 (①②…)。 ぶんが '' のときは □の 中に 番号が はいる (セリフの あな)
class DokkaiStory {
  final String title;
  final List<List<dynamic>> paragraphs;
  final List<String> en;
  final List<String> vi;
  const DokkaiStory({required this.title, required this.paragraphs, required this.en, required this.vi});
}

// 1つの ヒントは {ja,en,vi}。 だんかい: ① かんがえかた → ② もっと くわしく → ③ ✕を つける (ほし1つ)
class DokkaiData {
  static const Map<String, DokkaiStory> stories = {
    'asagao': DokkaiStory(
      title: 'あさがおの にわ',
      paragraphs: [
        [
          'かいとは、おばあちゃんの いえの にわで、あさがおを そだてています。となりに すむ ゆいは、いつも「ちいさい めだな。」と からかって くるので、かいとは こまっています。きょうも、ゆいが やってきました。'
        ],
        [
          '「いつまでたっても、はなが さかないね。」やっぱり ゆいの 声《こえ》です。かいとが ',
          [1, 'くちを とがらせて'],
          ' にらむと、ゆいは「べーっ。」と いって にげて いきました。'
        ],
        [
          'その 日《ひ》の ひるま、おひさまが ぎらぎらと てりつけました。つぎの あさ、おばあちゃんが まどを あけて、',
          [2, '「あら、まあ。」'],
          'と 声《こえ》を あげました。かいとが のぞくと、にわの すみに ゆいが いたのです。',
          [3, 'しゃがみこんで、なにか して います。'],
        ],
        [
          '「ゆい、なに やってんのよっ。」おばあちゃんと かいとの 声《こえ》が かさなりました。ふりかえった ゆいは、かおを しかめて います。かいとは ゆいを にらみつけて、「あさがおに へんな ことしたら、ゆるさないぞ。」と いいました。',
          [4, 'おばあちゃんが かいとの 手《て》を にぎります。'],
          '「おちついて、かいとちゃん。」「だって、おばあちゃん。」かいとが いいかえそうと した とき、ゆいが いいました。「はやく しないと、あさがおが ',
          [5, ''],
          '。」',
        ],
        [
          'かいとは「え?」と ふりかえりました。ゆいの あしもとには、みずの はいった バケツが ありました。「ゆいちゃん。あんた、あさがおに みずを やりに きて くれたのね。」おばあちゃんが いうと、ゆいは うなずいて、「この あさがお まだ ちいさいから、おひさまに やられたら、すぐ かれちゃうもん。」と、はっぱを 見《み》おろします。かいとは 目《め》を みはりました。ゆいは あさがおを しんぱいして いたのです。「いっしょに やろう。」ゆいが バケツを さしだします。かいとは ',
          [6, 'だまって、バケツを うけとりました。'],
        ],
      ],
      en: [
        'Kaito grows morning glories in the yard of his grandmother\'s house. Yui, who lives next door, always teases him with "What tiny sprouts!", and Kaito is troubled. Today, Yui came again.',
        '"They still haven\'t bloomed after all this time." It was Yui\'s voice, as always. When Kaito pouted and glared at her, Yui said "Bleh!" and ran away.',
        'The sun blazed down at noon that day. The next morning, Grandma opened the window and cried "Oh my!" When Kaito looked out, Yui was in the corner of the yard. She was crouching down, doing something.',
        '"Yui, what are you doing?!" Grandma\'s and Kaito\'s voices overlapped. Yui turned around, frowning. Kaito glared at her and said, "If you do anything strange to the morning glories, I won\'t forgive you!" Grandma took Kaito\'s hand. "Calm down, Kaito." "But, Grandma." As Kaito was about to argue back, Yui said, "If we don\'t hurry, the morning glories will ⑤."',
        'Kaito said "Huh?" and turned around. There was a bucket full of water by Yui\'s feet. "Yui, you came to water the morning glories, didn\'t you?" said Grandma. Yui nodded. "They are still small, so if the sun beats down on them they\'ll wither right away." She looked down at the leaves. Kaito\'s eyes widened. Yui had been worried about the morning glories. "Let\'s do it together." Yui held out the bucket. Kaito silently took the bucket.',
      ],
      vi: [
        'Kaito trồng hoa bìm bìm ở sân nhà bà. Yui nhà bên luôn trêu cậu: "Mầm bé xíu nhỉ!", nên Kaito rất khó chịu. Hôm nay Yui lại đến.',
        '"Mãi mà chưa nở hoa nhỉ." Đúng là giọng của Yui. Kaito bĩu môi lườm, Yui kêu "Lêu lêu!" rồi chạy mất.',
        'Trưa hôm đó nắng chói chang. Sáng hôm sau, bà mở cửa sổ và kêu lên "Ôi chao!". Kaito nhìn ra thì thấy Yui ở góc sân. Bạn ấy đang ngồi xổm làm gì đó.',
        '"Yui, cậu làm gì thế!" Giọng bà và Kaito vang lên cùng lúc. Yui quay lại, nhăn mặt. Kaito lườm rồi nói: "Cậu mà làm gì lạ với hoa bìm bìm là tớ không tha đâu!" Bà nắm lấy tay Kaito. "Bình tĩnh nào, Kaito." "Nhưng mà bà ơi." Đúng lúc Kaito định cãi lại thì Yui nói: "Không nhanh lên là hoa bìm bìm sẽ ⑤ đấy."',
        'Kaito "Hả?" rồi quay lại. Dưới chân Yui có một cái xô đựng đầy nước. "Yui, cháu đến tưới nước cho hoa bìm bìm phải không?" bà nói. Yui gật đầu. "Chúng còn bé nên nắng chiếu là héo ngay." Bạn ấy nhìn xuống những chiếc lá. Kaito mở to mắt. Yui đã lo lắng cho hoa bìm bìm. "Cùng làm nhé." Yui đưa cái xô ra. Kaito lặng lẽ nhận lấy cái xô.',
      ],
    ),
    'neko': DokkaiStory(
      title: 'しろい ねこ',
      paragraphs: [
        ['ひろしは、がっこうの かえりみちで、しろい ねこを 見《み》つけました。こうえんの すべりだいの したで、ぶるぶる ふるえて います。'],
        [
          '「うちでは ねこは かえないって、おかあさんが いっていたな。」ひろしは ',
          [1, 'うつむいて'],
          '、ちいさな 声《こえ》で いいました。ねこは「ミャア。」と ひろしを 見《み》あげます。',
        ],
        [
          'つぎの 日《ひ》、ひろしは きゅうしょくの パンを ポケットに いれて、こうえんへ はしりました。パンを たべおわると、',
          [2, 'ねこは ひろしの あしに すりすり しました。'],
        ],
        [
          'そのとき、あめが ふりだしました。ひろしは ',
          [3, 'かさを ねこの うえに さしかけて'],
          '、じぶんは ぬれながら しゃがんで いました。',
        ],
        [
          '「ひろし！ なにを して いるの！」うしろから おかあさんの 声《こえ》が しました。ひろしは びくっと して、「ごめんなさい。」と いいました。おかあさんは タオルを もって 立《た》っていました。',
          [4, 'おかあさんは なにも いわず、ひろしの あたまを タオルで ふきました。'],
          '「かぜを ひくでしょ。」',
        ],
        [
          '「ねこも さむいよね。」おかあさんは ねこを そっと だきあげて いいました。「ひろし、うちで この 子《こ》を いっしょに ',
          [5, ''],
          '。」',
        ],
      ],
      en: [
        'On his way home from school, Hiroshi found a white cat. It was shivering under the slide in the park.',
        '"Mom said we can\'t keep a cat at home." Hiroshi said this in a small voice, looking down. The cat looked up at him and meowed.',
        'The next day, Hiroshi put some bread from school lunch in his pocket and ran to the park. When the cat finished the bread, it rubbed against his leg.',
        'Just then, it started to rain. Hiroshi crouched down, holding his umbrella over the cat and getting wet himself.',
        '"Hiroshi! What are you doing?!" His mother\'s voice came from behind. Hiroshi flinched and said, "I\'m sorry." But Mom was standing there with a towel. Without a word, she wiped Hiroshi\'s head with the towel. "You\'ll catch a cold."',
        '"The cat must be cold too." Mom gently picked up the cat. "Hiroshi, let\'s ⑤ this little one together at home."',
      ],
      vi: [
        'Trên đường đi học về, Hiroshi thấy một chú mèo trắng. Nó đang run cầm cập dưới cầu trượt ở công viên.',
        '"Mẹ bảo nhà mình không nuôi mèo mà." Hiroshi cúi đầu nói nhỏ. Chú mèo ngước nhìn cậu và kêu "Meo".',
        'Hôm sau, Hiroshi nhét bánh mì bữa trưa ở trường vào túi rồi chạy đến công viên. Ăn xong bánh mì, chú mèo cọ cọ vào chân cậu.',
        'Đúng lúc đó, trời đổ mưa. Hiroshi ngồi xổm, che ô lên người chú mèo còn mình thì ướt.',
        '"Hiroshi! Con đang làm gì thế!" Giọng mẹ vang lên phía sau. Hiroshi giật mình nói "Con xin lỗi." Nhưng mẹ đứng đó cầm khăn. Mẹ không nói gì, lau đầu cho Hiroshi bằng khăn. "Con sẽ cảm lạnh mất."',
        '"Chú mèo chắc cũng lạnh nhỉ." Mẹ nhẹ nhàng bế chú mèo lên. "Hiroshi, nhà mình cùng ⑤ bé này nhé."',
      ],
    ),
    'piano': DokkaiStory(
      title: 'ゆうなの ピアノ',
      paragraphs: [
        [
          'きょうは ゆうなの ピアノの はっぴょうかいです。ゆうなは ステージの そでで、',
          [1, 'むねに 手《て》を あてて ふかく いきを すいました。'],
        ],
        [
          '「しっぱいしたら どうしよう。」ゆうなの 手《て》は つめたく なって います。となりに いた ともだちの りんが、「ゆうなちゃんなら できるよ。ぜんぶ きいて たもん。」と ささやきました。'
        ],
        [
          'ゆうなは ',
          [2, 'こくりと うなずいて'],
          '、ステージへ あるいて いきました。ライトが まぶしくて、ざわざわと 人《ひと》の 声《こえ》が きこえます。',
        ],
        [
          'ゆうなは ピアノの まえに すわって、ゆびを けんばんに のせました。',
          [3, 'さいしょの おとが ひびいた とき、むねの ドキドキが すこし しずまりました。'],
        ],
        [
          'ひきおわると、大《おお》きな はくしゅが なりやみませんでした。ゆうなが そでに もどると、りんが だきついて いいました。「すごかった！ ゆうなちゃん、',
          [4, ''],
          'みたい だったよ！」',
        ],
      ],
      en: [
        'Today is Yuna\'s piano recital. Standing in the wings of the stage, Yuna put her hand on her chest and took a deep breath.',
        '"What if I make a mistake?" Yuna\'s hands were cold. Her friend Rin, standing next to her, whispered, "You can do it, Yuna. I listened to all of it."',
        'Yuna nodded and walked onto the stage. The lights were dazzling, and she could hear the murmur of people\'s voices.',
        'Yuna sat down at the piano and placed her fingers on the keys. When the first note rang out, her pounding heart calmed down a little.',
        'When she finished, the applause did not stop. When Yuna returned to the wings, Rin hugged her and said, "That was amazing! Yuna, you were like ⑤!"',
      ],
      vi: [
        'Hôm nay là buổi biểu diễn piano của Yuna. Đứng ở cánh gà, Yuna đặt tay lên ngực và hít một hơi thật sâu.',
        '"Lỡ mình đàn sai thì sao." Tay Yuna lạnh ngắt. Rin, bạn đứng cạnh, thì thầm: "Yuna làm được mà. Mình nghe cậu tập hết rồi."',
        'Yuna gật đầu rồi bước ra sân khấu. Đèn chói mắt, và tiếng người rì rầm vang lên.',
        'Yuna ngồi trước cây đàn, đặt các ngón tay lên phím. Khi nốt nhạc đầu tiên vang lên, tim cô bé bớt đập thình thịch.',
        'Đàn xong, tiếng vỗ tay mãi không dứt. Khi Yuna quay lại cánh gà, Rin ôm chầm lấy và nói: "Tuyệt quá! Yuna cứ như ⑤ ấy!"',
      ],
    ),
  };

  static DokkaiStory storyOf(KokugoLesson l) =>
      stories[(l.items.first.extra['story'] as String?) ?? 'asagao'] ?? stories['asagao']!;

  static bool isPaper(KokugoLesson l) => l.items.isNotEmpty && l.items.first.extra['paper'] == true;

  static Map<String, String> _m(String ja, String en, String vi) => {'ja': ja, 'en': en, 'vi': vi};

  // えらぶ もんだい
  static KokugoItem _c(String story, int no, int mark, Map<String, String> q, String ctx, List<String> opts, int ans,
      String em, Map<String, String> h1, Map<String, String> h2,
      {bool paper = false}) {
    return KokugoItem(label: '($no)', parts: const [], extra: {
      'story': story,
      if (paper) 'paper': true,
      'type': 'choice',
      'mark': mark,
      'q': q,
      if (ctx.isNotEmpty) 'ctx': ctx,
      'opts': opts,
      'ans': ans,
      'em': em,
      'h': [h1, h2],
    });
  }

  // ぬきだし もんだい (ぶんしょうの もじを タップ / プリントの ときは もじカードを ならべる)
  static KokugoItem _x(String story, int no, int mark, Map<String, String> q, int para, String head, String tail,
      String answer, String em, Map<String, String> h1, Map<String, String> h2,
      {List<String>? tiles, bool paper = false}) {
    return KokugoItem(label: '($no)', parts: const [], extra: {
      'story': story,
      if (paper) 'paper': true,
      'type': 'extract',
      'mark': mark,
      'q': q,
      'para': para,
      'head': head,
      'tail': tail,
      'answer': answer,
      if (tiles != null) 'tiles': tiles,
      'em': em,
      'h': [h1, h2],
    });
  }

  static KokugoLesson _lesson(String id, String story, Map<String, String> title, int diff, List<KokugoItem> items) =>
      KokugoLesson(
        id: id,
        title: title,
        question: {
          'ja': 'つぎの 文しょうを よんで、あとの もんだいに こたえましょう。',
          'en': 'Read the story and answer the questions.',
          'vi': 'Đọc đoạn văn rồi trả lời các câu hỏi.',
        },
        kind: 'dokkai',
        difficulty: diff,
        items: items,
      );

  static List<KokugoLesson> samples() => [paper(), lesson1(), lesson2(), lesson3()];

  // ---- プリントで やる (テストの もんだい。ぶんしょうは プリントを 見る) ----
  static KokugoLesson paper() {
    const s = 'asagao';
    return KokugoLesson(
      id: 'DK004',
      title: {
        'ja': 'ぶんしょうを よもう (プリントで)',
        'en': 'Reading Test (with the printout)',
        'vi': 'Đọc hiểu (làm theo tờ đề giấy)',
      },
      question: {
        'ja': 'プリントの 文しょうを よんで、もんだいに こたえましょう。',
        'en': 'Read the passage on your printed sheet and answer.',
        'vi': 'Đọc đoạn văn trên tờ đề giấy rồi trả lời.',
      },
      kind: 'dokkai',
      difficulty: 3,
      items: [
        _c(
          s, 1, 1,
          _m('――せん①「にらむ」と ありますが、このときの さつきは どのような 気《き》もちですか。ア〜ウから えらびましょう。',
              'Underline ① "glare". How does Satsuki feel? Choose one.', 'Gạch chân ① "lườm". Lúc này Satsuki có tâm trạng thế nào? Chọn 1.'),
          '',
          ['おこっている', 'かなしんでいる', 'つらくなっている'],
          0,
          '😠',
          _m('「にらむ」ときの かおを まねして みよう！ 😠 どんな きもちの ときに、こんな かおに なるかな？',
              'Try making the "glaring" face! Which feeling makes this face?', 'Thử làm mặt "lườm" xem! Khi nào mình làm mặt này?'),
          _m('さつきは しょうたに いじわるを いわれたね。📄 プリントの ①の まえと あとを もういちど よんでみよう。',
              'Satsuki was teased by Shota. Read the lines before and after ① again.', 'Satsuki bị Shota trêu. Đọc lại câu trước và sau ① trên tờ đề nhé.'),
          paper: true,
        ),
        _x(
          s, 2, 2,
          _m('――せん②「あら、まあ。」と ありますが、おばあちゃんは なぜ こう いったのですか。□に あてはまる ことばを、プリントの 文しょうから さがして、下の もじカードを ならべて こたえましょう。',
              'Underline ② "Oh my!". Why did Grandma say this? Find the words in your printout and arrange the letter cards.',
              'Gạch chân ② "Ôi chao!". Vì sao bà nói vậy? Tìm từ trong tờ đề rồi xếp các thẻ chữ.'),
          0,
          'せっこおばちゃんは',
          'に しょうたが いるのが 見《み》えたから。',
          'イチゴばたけ',
          '🔍',
          _m('📄 プリントで ②の すぐ あとを 見てね。さつきも「あっ。」と 声を あげたよ。そこに なにが あったかな？',
              'Look right after ② on the printout. Satsuki also cried "Oh!". What was there?', 'Xem ngay sau ② trên tờ đề. Satsuki cũng kêu "A!". Ở đó có gì?'),
          _m('イチゴを そだてて いる ところだよ。もじカードの 中から「イチゴ」と「〜ばたけ」を さがしてね 🍓',
              'It is where the strawberries are grown. Find "strawberry" and "field" in the cards.', 'Đó là nơi trồng dâu tây. Tìm thẻ "dâu tây" và "ruộng/vườn".'),
          tiles: ['ば', 'ゆ', 'チ', 'た', 'き', 'ゴ', 'け', 'イ', 'は', 'ま'],
          paper: true,
        ),
        _c(
          s, 3, 3,
          _m('――せん③「しゃがみこんで、なにか して います」と ありますが、このとき しょうたは なにを していたのですか。ア〜ウから えらびましょう。',
              'Underline ③ says Shota was crouching, doing something. What was he doing? Choose one.', 'Gạch chân ③ Shota ngồi xổm làm gì đó. Bạn ấy đang làm gì? Chọn 1.'),
          '',
          ['イチゴの なえを ほりかえしていた。', 'イチゴを まもる じゅんびを していた。', 'イチゴの ゆきよけを こわしていた。'],
          1,
          '🤔',
          _m('しょうたは いじわるな 子に 見えたけど…？ おはなしの さいごまで よむと ほんとうの きもちが わかるよ 🤫',
              'Shota looked mean, but…? You will learn his real feelings at the end of the story.', 'Shota trông có vẻ xấu tính, nhưng…? Đọc đến cuối truyện sẽ biết bạn ấy nghĩ gì.'),
          _m('ゆきが ふりだした 夜だったね ❄️ しょうたは イチゴを どう してあげようと していたのかな？ プリントの さいごの ほうを よんでね 📄',
              'It was a night when snow began to fall. What was Shota trying to do for the strawberries? Read the end of the printout.',
              'Đêm tuyết bắt đầu rơi. Shota định làm gì cho cây dâu? Đọc đoạn cuối trên tờ đề nhé.'),
          paper: true,
        ),
        _c(
          s, 4, 4,
          _m('――せん④「せっこおばちゃんが さつきを おさえます」と ありますが、せっこおばちゃんが こう したのは なぜですか。文しょうに あうように えらびましょう。',
              'Underline ④ says Grandma held Satsuki back. Why? Choose the answer that fits the story.', 'Gạch chân ④ bà giữ Satsuki lại. Vì sao? Chọn đáp án hợp với đoạn văn.'),
          '',
          ['さつきを ほめて あげたかったから。', 'さつきが おこって、しょうたに とびかかりそうだったから。', 'しょうたを おいかえして ほしかったから。'],
          1,
          '✋',
          _m('おさえる って どんな ときに する？ 人が とびだしそうな ときに「まって！」と とめる ときだよ ✋',
              'When do you hold someone back? When they are about to rush out.', 'Khi nào ta giữ ai đó lại? Khi họ sắp lao vào.'),
          _m('さつきは こぶしを にぎりしめて、しょうたを にらみつけて いたね。おばちゃんは「おちついて」と いったよ 📄',
              'Satsuki clenched her fists and glared at Shota. Grandma told her to calm down.', 'Satsuki nắm chặt tay và lườm Shota. Bà bảo: "Bình tĩnh nào".'),
          paper: true,
        ),
        _c(
          s, 5, 5,
          _m('⑤に 入る しょうたの ことばを つぎから えらんで、ア〜ウの きごうで こたえましょう。',
              'Choose Shota\'s words that go in ⑤.', 'Chọn lời của Shota điền vào ⑤.'),
          'しょうたが いいました。「はやく しないと、イチゴが ⑤。」',
          ['ぬすまれてしまうぞ', 'たべられちゃうぞ', 'ゆきに うもれるぞ'],
          2,
          '❄️',
          _m('そとでは なにが ふって いたかな？ ❄️ イチゴの うえに つもると どうなる？',
              'What was falling outside? What happens when it piles up on the strawberries?', 'Bên ngoài có gì đang rơi? Nếu nó phủ lên cây dâu thì sao?'),
          _m('ゆきが はげしく なって、じめんが 白く なって いたね。ちいさな イチゴの なえは ゆきの 下に…？ ⛄',
              'The snow got heavier and the ground turned white. The small plants would be…?', 'Tuyết rơi dày, mặt đất trắng xóa. Những cây dâu nhỏ sẽ bị…?'),
          paper: true,
        ),
        _c(
          s, 6, 6,
          _m('――せん⑥「だまって、こぶしを ほどいて いきました」と ありますが、さつきが こう したのは なぜですか。文しょうに あうように えらびましょう。',
              'Underline ⑥ says Satsuki silently relaxed her fists. Why? Choose the answer that fits the story.', 'Gạch chân ⑥ Satsuki lặng lẽ thả lỏng nắm tay. Vì sao? Chọn đáp án hợp với đoạn văn.'),
          '',
          ['しょうたが イチゴを まもろうと していると わかり、おこる 気《き》もちが なくなったから。', 'さむくて 手が いたく なったから。', 'おばちゃんに しかられたから。'],
          0,
          '😊',
          _m('さつきは さいしょ おこって いたね 😠 でも さいごは どうなったかな？ きもちが かわった わけを かんがえよう。',
              'Satsuki was angry at first. How did she feel at the end? Think about why it changed.', 'Lúc đầu Satsuki giận. Cuối cùng thì sao? Hãy nghĩ vì sao tâm trạng đổi.'),
          _m('こぶしを ほどく ＝ ちからを ぬく ＝ おこりが きえた ということ。しょうたの ほんとうの きもちを しって、どう おもったのかな？ 💗',
              'Relaxing your fists means the anger is gone. What did she realize about Shota?', 'Thả lỏng nắm tay nghĩa là hết giận. Bạn ấy nhận ra điều gì về Shota?'),
          paper: true,
        ),
      ],
    );
  }

  // ---- あさがおの にわ ----
  static KokugoLesson lesson1() {
    const s = 'asagao';
    return _lesson('DK001', s, {'ja': 'あさがおの にわ', 'en': 'The Morning Glory Yard', 'vi': 'Khu vườn hoa bìm bìm'}, 3, [
      _c(
        s, 1, 1,
        _m('――せん①「くちを とがらせて」と ありますが、このときの かいとは どのような 気《き》もちですか。ア〜ウから えらびましょう。',
            'Underline ① says Kaito "pouted". How does Kaito feel at this moment? Choose one.', 'Gạch chân ① "bĩu môi". Lúc này Kaito có tâm trạng thế nào? Chọn 1.'),
        'かいとが くちを とがらせて にらむと、ゆいは「べーっ。」と いって にげて いきました。',
        ['おこっている', 'かなしんでいる', 'たのしんでいる'],
        0,
        '😗',
        _m('くちを とがらせると どんな かお？ まねして みよう！ 😗 どんな ときに この かおに なるかな？',
            'Try pouting! When do you make this face?', 'Thử bĩu môi xem! Khi nào ta làm mặt này?'),
        _m('ゆいに「はなが さかないね」と からかわれたね。かいとは どう おもったかな？ 😠',
            'Yui teased him about the flowers. How did Kaito feel?', 'Yui trêu rằng hoa chưa nở. Kaito cảm thấy thế nào?'),
      ),
      _x(
        s, 2, 2,
        _m('――せん②「あら、まあ。」と ありますが、おばあちゃんは なぜ こう いったのですか。つぎの □に あてはまる ことばを、下の 文しょうから タップして ぬきだしましょう。（はじめの もじと おわりの もじを タップ）',
            'Underline ② says Grandma said "Oh my!". Why? Tap the words in the passage below to fill the blank (tap the first letter and then the last letter).',
            'Gạch chân ② bà kêu "Ôi chao!". Vì sao? Bấm chọn từ trong đoạn văn bên dưới để điền vào ô (bấm chữ đầu rồi chữ cuối).'),
        2,
        'おばあちゃんは',
        'に ゆいが いるのが 見《み》えたから。',
        'にわのすみ',
        '🔍',
        _m('「のぞくと、」の あとを よく 見てね 🔍 ゆいが いた ところが かいて あるよ',
            'Look right after "peeked out". It says where Yui was.', 'Hãy xem đoạn sau "nhìn ra". Có viết Yui ở đâu.'),
        _m('ひらがなで 5もじ。「にわの」から はじまる ことばだよ 🏡',
            'Five hiragana, starting with "niwa no" (of the yard).', 'Năm chữ hiragana, bắt đầu bằng "にわの" (của sân vườn).'),
      ),
      _c(
        s, 3, 3,
        _m('――せん③「しゃがみこんで、なにか して います」と ありますが、このとき ゆいは なにを していたのですか。ア〜ウから えらびましょう。',
            'Underline ③ says Yui was "crouching, doing something". What was she doing? Choose one.', 'Gạch chân ③ Yui "ngồi xổm làm gì đó". Lúc này bạn ấy đang làm gì? Chọn 1.'),
        'にわの すみに ゆいが いたのです。しゃがみこんで、なにか して います。',
        ['あさがおの たねを ほって いた。', 'あさがおに みずを やって いた。', 'あさがおを ひっこぬこうと して いた。'],
        1,
        '🪣',
        _m('ゆいの あしもとに なにが あったか、うしろの ばめんを よんで みよう 🪣',
            'Read the later scene: what was at Yui\'s feet?', 'Đọc đoạn sau: dưới chân Yui có gì?'),
        _m('バケツには みずが はいって いたね。おばあちゃんも「みずを やりに きてくれたのね」と いって いるよ 💧',
            'The bucket had water. Grandma also said Yui came to water them.', 'Cái xô có nước. Bà cũng nói Yui đến để tưới nước.'),
      ),
      _c(
        s, 4, 4,
        _m('――せん④「おばあちゃんが かいとの 手《て》を にぎります」と ありますが、おばあちゃんが こう したのは なぜですか。文しょうに あうように えらびましょう。',
            'Underline ④ says Grandma took Kaito\'s hand. Why did she do this? Choose the answer that fits the story.', 'Gạch chân ④ bà nắm tay Kaito. Vì sao bà làm vậy? Chọn đáp án hợp với đoạn văn.'),
        'かいとは ゆいを にらみつけて、「あさがおに へんな ことしたら、ゆるさないぞ。」と いいました。おばあちゃんが かいとの 手を にぎります。「おちついて、かいとちゃん。」',
        ['かいとを ほめたかったから。', 'かいとが ゆいに おこって、けんかに なりそうだったから。', 'ゆいに みずを かけて ほしかったから。'],
        1,
        '😤',
        _m('おばあちゃんは「おちついて」と いったよ。かいとは どんな ようすだったかな？ 😤',
            'Grandma said "calm down". What state was Kaito in?', 'Bà nói "bình tĩnh nào". Lúc đó Kaito như thế nào?'),
        _m('かいとは ゆいを にらみつけて「ゆるさないぞ」と いったね。おばあちゃんは ふたりが けんかに ならないように したんだよ 🤝',
            'Kaito glared and said "I won\'t forgive you". Grandma wanted to stop a fight.', 'Kaito lườm và nói "không tha đâu". Bà muốn ngăn hai bạn cãi nhau.'),
      ),
      _c(
        s, 5, 5,
        _m('⑤に 入る ゆいの ことばを ア〜ウから えらびましょう。', 'Choose Yui\'s words that go in ⑤.', 'Chọn lời của Yui điền vào ⑤.'),
        'ゆいが いいました。「はやく しないと、あさがおが ⑤。」',
        ['ぬすまれちゃうぞ', 'かれちゃうぞ', 'ふきとばされるぞ'],
        1,
        '🌱',
        _m('ゆいは あさがおに みずを やりに きて いたね 🌱 みずが ないと あさがおは どうなる？',
            'Yui came to water them. What happens to the flowers without water?', 'Yui đến tưới nước. Không có nước thì hoa sẽ ra sao?'),
        _m('ひるま おひさまが ぎらぎら あつかったね ☀️ みずが たりないと あさがおは しおれて…',
            'The sun was blazing at noon. Without enough water, the plants wilt…', 'Trưa nắng gắt. Thiếu nước thì cây sẽ héo…'),
      ),
      _c(
        s, 6, 6,
        _m('――せん⑥「だまって、バケツを うけとりました」と ありますが、かいとが こう したのは なぜですか。文しょうに あうように えらびましょう。',
            'Underline ⑥ says Kaito silently took the bucket. Why did he do this? Choose the answer that fits the story.', 'Gạch chân ⑥ Kaito lặng lẽ nhận cái xô. Vì sao cậu làm vậy? Chọn đáp án hợp với đoạn văn.'),
        'ゆいは あさがおを しんぱいして いたのです。「いっしょに やろう。」ゆいが バケツを さしだします。かいとは だまって、バケツを うけとりました。',
        ['ゆいが あさがおを まもろうと して いたと わかり、おこっていた 気《き》もちが きえたから。', 'バケツが おもそうで しんぱいに なったから。', 'ゆいに また からかわれるのが こわかったから。'],
        0,
        '💗',
        _m('かいとは さいしょ ゆいを おこっていたね。さいごは どうなったかな？ 🙂',
            'Kaito was angry at Yui at first. How did he feel at the end?', 'Lúc đầu Kaito giận Yui. Cuối cùng thì sao?'),
        _m('ゆいが あさがおを まもろうと して いたと わかって、かいとの おこりは きえたんだよ 💗',
            'Kaito realized Yui was protecting the flowers, so his anger disappeared.', 'Kaito nhận ra Yui đang bảo vệ hoa nên hết giận.'),
      ),
    ]);
  }

  // ---- しろい ねこ ----
  static KokugoLesson lesson2() {
    const s = 'neko';
    return _lesson('DK002', s, {'ja': 'しろい ねこ', 'en': 'The White Cat', 'vi': 'Chú mèo trắng'}, 2, [
      _c(
        s, 1, 1,
        _m('――せん①「うつむいて」と ありますが、このときの ひろしの 気《き》もちは どれですか。ア〜ウから えらびましょう。',
            'Underline ① "looking down". How does Hiroshi feel? Choose one.', 'Gạch chân ① "cúi đầu". Hiroshi cảm thấy thế nào? Chọn 1.'),
        '「うちでは ねこは かえないって、おかあさんが いっていたな。」ひろしは うつむいて、ちいさな 声で いいました。',
        ['うれしくて わくわくしている', 'さびしくて がっかりしている', 'おこっている'],
        1,
        '😞',
        _m('うつむく って どんな かお？ 下を むいて、げんきが ない かおだよ。やって みよう 🙇',
            'Looking down: head lowered, no energy. Try it!', 'Cúi đầu: nhìn xuống, không có sức sống. Thử xem!'),
        _m('おかあさんは「ねこは かえない」と いって いたね。ひろしは ねこを かいたかったのかな？ 🐱',
            'Mom said they cannot keep a cat. Did Hiroshi want one?', 'Mẹ bảo không nuôi mèo. Hiroshi có muốn nuôi không?'),
      ),
      _c(
        s, 2, 2,
        _m('――せん②「ねこは ひろしの あしに すりすり しました」と ありますが、ねこは ひろしを どう おもっていますか。',
            'Underline ② says the cat rubbed against Hiroshi\'s leg. How does the cat feel about him?', 'Gạch chân ② mèo cọ vào chân Hiroshi. Mèo nghĩ gì về cậu?'),
        'パンを たべおわると、ねこは ひろしの あしに すりすり しました。',
        ['ひろしが きらいで おいはらいたい', 'ひろしに なついて、うれしい', 'ひろしを おどろかせたい'],
        1,
        '🐾',
        _m('ねこが すりすり してくるのは どんな ときかな？ ねこや いぬを おもいだして みよう 🐾',
            'When does a cat rub against you? Think of a cat or dog you know.', 'Khi nào mèo cọ vào mình? Hãy nghĩ đến mèo hay chó em biết.'),
        _m('ひろしは パンを あげたよ。やさしく してくれた ひろしに「ありがとう」って いいたいのかも 🍞',
            'Hiroshi gave it bread. Maybe the cat is saying thank you.', 'Hiroshi cho nó bánh mì. Có thể mèo đang nói cảm ơn.'),
      ),
      _c(
        s, 3, 3,
        _m('――せん③「かさを ねこの うえに さしかけて」と ありますが、ひろしは なぜ こう したのですか。',
            'Underline ③ says Hiroshi held his umbrella over the cat. Why?', 'Gạch chân ③ Hiroshi che ô lên mèo. Vì sao?'),
        'そのとき、あめが ふりだしました。ひろしは かさを ねこの うえに さしかけて、じぶんは ぬれながら しゃがんで いました。',
        ['ねこを あめから まもりたかったから。', 'かさを なくしたかったから。', 'ねこと あそびたかったから。'],
        0,
        '☔',
        _m('かさは ふつう、だれが ぬれないように さすものかな？ ☔ ひろしは かさを どこに さしたかな？',
            'Who does an umbrella usually protect? Where did Hiroshi hold it?', 'Ô thường che cho ai? Hiroshi che ô ở đâu?'),
        _m('ひろしは ぬれても いいから、ねこを ぬらしたく なかったんだね。それは ねこが…？ 💗',
            'Hiroshi did not mind getting wet; he did not want the cat wet. Because he…?', 'Hiroshi không ngại ướt, chỉ không muốn mèo ướt. Vì cậu…?'),
      ),
      _x(
        s, 4, 0,
        _m('おかあさんは なにを もって 立《た》っていましたか。ぶんしょうの 中から タップして ぬきだしましょう。（はじめの もじと おわりの もじを タップ）',
            'What was Mom holding? Tap the words in the passage (first letter, then last letter).', 'Mẹ đang cầm gì? Bấm chọn từ trong đoạn văn (chữ đầu rồi chữ cuối).'),
        4,
        'おかあさんは',
        'を もって 立《た》っていました。',
        'タオル',
        '🔍',
        _m('おかあさんが 立っている ばめんを さがそう。「ひろし！」と よばれた ところの あとだよ 🔍',
            'Find the scene where Mom is standing, right after "Hiroshi!".', 'Tìm cảnh mẹ đứng, ngay sau tiếng "Hiroshi!".'),
        _m('カタカナ 3もじの ことばだよ。あたまや からだを ふく ものだよ 🧖',
            'Three katakana. You use it to dry your head and body.', 'Ba chữ katakana. Dùng để lau đầu và người.'),
      ),
      _c(
        s, 5, 4,
        _m('――せん④「おかあさんは なにも いわず、ひろしの あたまを タオルで ふきました」と ありますが、おかあさんは なぜ こう したのですか。',
            'Underline ④: why did Mom wipe Hiroshi\'s head with the towel?', 'Gạch chân ④: vì sao mẹ lau đầu cho Hiroshi bằng khăn?'),
        'おかあさんは なにも いわず、ひろしの あたまを タオルで ふきました。「かぜを ひくでしょ。」',
        ['ひろしが かぜを ひかないように したかったから。', 'ひろしを しかりたかったから。', 'タオルを かわかしたかったから。'],
        0,
        '🌧️',
        _m('おかあさんは あとで なんと いったかな？ ひろしは あめで ぬれていたよ 🌧️',
            'What did Mom say afterwards? Hiroshi was soaked by the rain.', 'Sau đó mẹ nói gì? Hiroshi bị ướt mưa.'),
        _m('「かぜを ひくでしょ。」って いっているね。おかあさんは ひろしを どう おもっているのかな？ 💗',
            'She said "you\'ll catch a cold". How does Mom feel about Hiroshi?', 'Mẹ nói "con sẽ cảm lạnh". Mẹ nghĩ gì về Hiroshi?'),
      ),
      _c(
        s, 6, 5,
        _m('⑤に 入る おかあさんの ことばを ア〜ウから えらびましょう。', 'Choose Mom\'s words that go in ⑤.', 'Chọn lời của mẹ điền vào ⑤.'),
        '「ひろし、うちで この 子を いっしょに ⑤。」',
        ['あきらめよう', 'おせわ しようね', 'ないしょに しようね'],
        1,
        '🐱',
        _m('おかあさんは ねこを そっと だきあげたよ。ねこを どう して あげたいのかな？ 🐱💕',
            'Mom gently picked up the cat. What does she want to do for it?', 'Mẹ nhẹ nhàng bế mèo lên. Mẹ muốn làm gì cho nó?'),
        _m('「ねこも さむいよね」と やさしく いっているよ。いっしょに うちで かって あげる ことに したんだね 🏠',
            'She said the cat must be cold too. They will take care of it at home.', 'Mẹ nói mèo cũng lạnh. Hai mẹ con sẽ chăm sóc nó ở nhà.'),
      ),
    ]);
  }

  // ---- ゆうなの ピアノ ----
  static KokugoLesson lesson3() {
    const s = 'piano';
    return _lesson('DK003', s, {'ja': 'ゆうなの ピアノ', 'en': 'Yuna\'s Piano', 'vi': 'Cây đàn của Yuna'}, 2, [
      _c(
        s, 1, 1,
        _m('――せん①「むねに 手を あてて ふかく いきを すいました」と ありますが、このときの ゆうなは どんな 気《き》もちですか。',
            'Underline ①: how does Yuna feel when she puts her hand on her chest and breathes deeply?', 'Gạch chân ①: Yuna cảm thấy thế nào khi đặt tay lên ngực và hít sâu?'),
        '',
        ['きんちょうして、おちつこうとしている', 'ねむくて ぼんやりしている', 'おこっている'],
        0,
        '😰',
        _m('むねに 手を あてて ふかく いきを すうのは どんな ときに するかな？ ちょっと やって みよう 🌬️',
            'When do you take a deep breath with your hand on your chest? Try it!', 'Khi nào ta đặt tay lên ngực và hít sâu? Thử xem!'),
        _m('「しっぱいしたら どうしよう」と おもっているね。むねが ドキドキ しているんだ 💓',
            'She is thinking "what if I fail". Her heart is pounding.', 'Cô bé nghĩ "lỡ sai thì sao". Tim đang đập thình thịch.'),
      ),
      _c(
        s, 2, 2,
        _m('――せん②「こくりと うなずいて」と ありますが、ゆうなが こう したのは なぜですか。',
            'Underline ②: why did Yuna nod?', 'Gạch chân ②: vì sao Yuna gật đầu?'),
        '',
        ['りんに はげまされて、すこし ゆうきが でたから。', 'ピアノが きらいに なったから。', 'りんと けんかを したから。'],
        0,
        '💪',
        _m('うなずく ときは こころの 中で「うん」と いっているよ 🙂 りんは ゆうなに なんと いったかな？',
            'Nodding means "yes" inside. What did Rin say to Yuna?', 'Gật đầu nghĩa là "ừ" trong lòng. Rin đã nói gì với Yuna?'),
        _m('りんは「ゆうなちゃんなら できるよ」と いったね。ゆうなは それを きいて どんな きもちに なったかな？ 💪',
            'Rin said "you can do it". How did that make Yuna feel?', 'Rin nói "cậu làm được". Yuna cảm thấy thế nào?'),
      ),
      _x(
        s, 3, 0,
        _m('ステージで 人の 声《こえ》は どのように きこえましたか。ぶんしょうの 中から タップして ぬきだしましょう。（はじめの もじと おわりの もじを タップ）',
            'How did the people\'s voices sound on stage? Tap the words in the passage (first letter, then last letter).', 'Trên sân khấu, tiếng người nghe như thế nào? Bấm chọn từ trong đoạn văn (chữ đầu rồi chữ cuối).'),
        2,
        'ライトが まぶしくて、',
        'と 人《ひと》の 声《こえ》が きこえます。',
        'ざわざわ',
        '👂',
        _m('「きこえます」の ちかくを 見てね 👂 人の 声が どんな ふうに きこえたかな？',
            'Look near "could be heard". How did the voices sound?', 'Xem gần chỗ "nghe thấy". Tiếng người nghe thế nào?'),
        _m('ひらがな 4もじの、おとを あらわす ことばだよ。「ざ」から はじまるよ 🔊',
            'Four hiragana describing a sound, starting with "za".', 'Bốn chữ hiragana mô tả âm thanh, bắt đầu bằng "ざ".'),
      ),
      _c(
        s, 4, 3,
        _m('――せん③「むねの ドキドキが すこし しずまりました」と ありますが、それは なぜですか。',
            'Underline ③: why did her pounding heart calm down a little?', 'Gạch chân ③: vì sao tim bớt đập thình thịch?'),
        'さいしょの おとが ひびいた とき、むねの ドキドキが すこし しずまりました。',
        ['ひきはじめて、おとが ひびいたから。', 'ライトが きえたから。', 'りんが ステージに 来《き》たから。'],
        0,
        '🎹',
        _m('ドキドキが しずまる 前に、ゆうなは なにを した かな？ 🎹',
            'What did Yuna do right before her heart calmed down?', 'Ngay trước khi bớt hồi hộp, Yuna đã làm gì?'),
        _m('「さいしょの おとが ひびいた とき」と かいて あるね。ひきはじめたら ちょっと あんしん したんだよ 🎶',
            'It says "when the first note rang out". Starting to play eased her mind.', 'Có viết "khi nốt đầu tiên vang lên". Bắt đầu đàn thì cô bé yên tâm hơn.'),
      ),
      _c(
        s, 5, 4,
        _m('⑤に 入る ことばを ア〜ウから えらびましょう。', 'Choose the words that go in ⑤.', 'Chọn từ điền vào ⑤.'),
        '「すごかった！ ゆうなちゃん、⑤ みたい だったよ！」',
        ['ほんものの ピアニスト', 'ねむっている ねこ', 'こわれた ロボット'],
        0,
        '🌟',
        _m('りんは ゆうなを ほめているよ。ほめる ときに つかう ことばは どれかな？ 🌟',
            'Rin is praising Yuna. Which one is a compliment?', 'Rin đang khen Yuna. Câu nào là lời khen?'),
        _m('ひきおわって、大きな はくしゅが なりやまなかったね。それくらい じょうずだったんだ 👏',
            'The applause did not stop. She played very well.', 'Tiếng vỗ tay mãi không dứt. Cô bé đã đàn rất hay.'),
      ),
    ]);
  }

  // じどう さくせい: ほかの はなしを えらんで、えらぶ ばんごうを シャッフル
  static KokugoLesson generate(Random r, {int level = 1}) {
    final pool = [lesson1(), lesson2(), lesson3()]..shuffle(r);
    final src = pool.first;
    final items = <KokugoItem>[];
    for (final it in src.items) {
      final e = Map<String, dynamic>.from(it.extra);
      if (e['type'] == 'choice') {
        final opts = (e['opts'] as List).cast<String>();
        final ans = opts[e['ans'] as int];
        final sh = List<String>.from(opts)..shuffle(r);
        e['opts'] = sh;
        e['ans'] = sh.indexOf(ans);
      }
      items.add(KokugoItem(label: it.label, parts: const [], extra: e));
    }
    return KokugoLesson(
      id: 'kj_${DateTime.now().microsecondsSinceEpoch}',
      title: {for (final k in src.title.entries) k.key: '${k.value} ✨'},
      question: src.question,
      kind: 'dokkai',
      difficulty: src.difficulty,
      isAutoGenerated: true,
      items: items,
    );
  }
}
