// 本の ような どっかい (ぶんしょう + 記述の もんだい) の データ。
// パソコンでも とけるよう、「かく」かわりに えらぶ・ならべる・ひらがなひょうで こたえる。
//   kind: 'feel'    = 気もちの ことばを えらぶ + りゆうを えらぶ (2だん)
//         'extract' = ひらがな 4もじを ひょうから えらぶ (かきぬき)
//         'choice'  = ア・イ・ウ から えらぶ
//         'arrange' = ぶんの かけらを ならべて 1ぶんを つくる
//         'build'   = 3つの わく (できごと・わかること・つたえたいこと) から ことばを えらんで 文しょうを つくる
// ふりがなは「漢字《よみ》」の かきかた (widgets/ruby_text.dart と おなじ)。

typedef L3 = Map<String, String>;

L3 l3(String ja, String en, String vi) => {'ja': ja, 'en': en, 'vi': vi};

// ぶんしょうの 1かたまり。mark = 「①」など せんの ばんごう。hl = ヒントで 光らせる グループ (カンマで ふくすう)。
class BookSeg {
  final String text;
  final String? mark;
  final String? hl;
  const BookSeg(this.text, {this.mark, this.hl});
}

class BookPara {
  final List<BookSeg> segs;
  final String en;
  final String vi;
  const BookPara(this.segs, this.en, this.vi);
}

// えらぶ ことば・かけら。ok = せいかい。
class BookOpt {
  final String id;
  final String ja;
  final String en;
  final String vi;
  final bool ok;
  const BookOpt(this.id, this.ja, this.en, this.vi, {this.ok = false});
}

class BookFrame {
  final L3 label;
  final List<BookOpt> opts;
  const BookFrame(this.label, this.opts);
}

class BookQ {
  final String id; // 'q1'...'lv'
  final String label; // 「問1」など
  final String kind;
  final L3 prompt; // ja は ふりがな つき
  final L3 hint; // 「かんがえかた」ヒント
  final String hl; // ヒントで ひからせる ぶんしょうの グループ
  final L3? labelA; // feel: 1だんめの みだし
  final L3? labelB; // feel: 2だんめの みだし
  final List<BookOpt> opts;
  final List<BookOpt> opts2;
  final String answer; // extract: こたえの ひらがな
  final List<String> order; // arrange: ただしい ならび (id)
  final List<List<String>> alsoOk; // arrange: ほかに ただしいと する ならび
  final List<BookFrame> frames; // build
  final int maxPick; // build: 1つの わくで えらべる かず
  final bool optional; // レベルアップ: やらなくても よい。できたら ⭐ ボーナス
  const BookQ({
    required this.id,
    required this.label,
    required this.kind,
    required this.prompt,
    required this.hint,
    required this.hl,
    this.labelA,
    this.labelB,
    this.opts = const [],
    this.opts2 = const [],
    this.answer = '',
    this.order = const [],
    this.alsoOk = const [],
    this.frames = const [],
    this.maxPick = 2,
    this.optional = false,
  });
}

class BookDokkai {
  final String id;
  final L3 title;
  final int difficulty;
  final L3 intro;
  final String credit;
  final List<BookPara> paras;
  final List<BookQ> qs;
  const BookDokkai({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.intro,
    required this.credit,
    required this.paras,
    required this.qs,
  });
}

// ============================================================
//  「こわれた1000の楽器」 (野呂昶) 小1後期9 国語
// ============================================================
class BookData {
  static const String kowareta = 'S9K30';

  static final BookDokkai kowareta1000 = BookDokkai(
    id: kowareta,
    title: l3('どっかい「こわれた1000の楽器」', 'Reading: The 1000 Broken Instruments', 'Đọc hiểu: 1000 nhạc cụ hỏng'),
    difficulty: 3,
    intro: l3(
      'おはなしを よんで、もんだいに こたえよう。かく かわりに、ことばを えらんだり ならべたり するよ。',
      'Read the story and answer the questions. Instead of writing, you choose and arrange words.',
      'Đọc truyện rồi trả lời câu hỏi. Thay vì viết, con sẽ chọn và sắp xếp các từ.',
    ),
    credit: '野呂昶「こわれた1000の楽器」『教科書にでてくるお話 4年生』所収（ポプラ社）より\n※作問の都合上、一部表記を変えています。',
    paras: _paras,
    qs: _qs,
  );

  static const List<BookPara> _paras = [
    BookPara(
      [BookSeg('ある大きなまちのかたすみに、楽器《がっき》そうこがありました。')],
      'In a corner of a big town, there was an instrument warehouse.',
      'Ở một góc của một thị trấn lớn có một cái kho nhạc cụ.',
    ),
    BookPara(
      [BookSeg('そこには、こわれてつかえなくなった楽器《がっき》たちが、くものすをかぶって、ねむっていました。')],
      'There, instruments that had broken and could no longer be used lay sleeping, covered in cobwebs.',
      'Ở đó, những nhạc cụ đã hỏng không dùng được nằm ngủ, phủ đầy mạng nhện.',
    ),
    BookPara(
      [BookSeg('あるとき、月がそうこのたかまどからなかをのぞきました。')],
      'One day, the moon peeked into the warehouse through a high window.',
      'Có lần, mặt trăng nhìn vào trong kho qua ô cửa sổ cao.',
    ),
    BookPara(
      [BookSeg('「おやおや、ここはこわれた楽器《がっき》のそうこだな」')],
      '"Well, well, this is a warehouse of broken instruments."',
      '"Ôi chao, đây là kho nhạc cụ hỏng nhỉ."',
    ),
    BookPara(
      [BookSeg('その声《こえ》で、いままでねむっていた楽器《がっき》たちが目をさましました。')],
      'At that voice, the instruments that had been sleeping woke up.',
      'Nghe giọng nói đó, các nhạc cụ đang ngủ đều tỉnh dậy.',
    ),
    BookPara(
      [BookSeg('「いいえ、わたしたちは、こわれてなんかいません。はたらきつかれて、ちょっとやすんでいるんです」')],
      '"No, we are not broken at all. We are just tired from working and resting for a little while."',
      '"Không đâu, chúng tôi không hỏng chút nào. Chúng tôi chỉ mệt vì làm việc nên nghỉ một chút thôi."',
    ),
    BookPara(
      [BookSeg('チェロがまぶしそうに月をながめていいました。そして、あわてて、ひびわれたせなかをかくしました。')],
      'The cello said this, looking at the moon as if dazzled. Then, in a hurry, it hid its cracked back.',
      'Cây đàn cello nói thế, nhìn mặt trăng với vẻ chói mắt. Rồi vội vàng giấu cái lưng bị nứt.',
    ),
    BookPara(
      [BookSeg('「いやいや、これはどうもしつれい」')],
      '"Oh no, no, how rude of me."',
      '"Ồ không, không, thật là thất lễ."',
    ),
    BookPara(
      [BookSeg('月は、きまりわるそうに、まどからはなれました。')],
      'The moon looked embarrassed and moved away from the window.',
      'Mặt trăng có vẻ ngượng ngùng, rời khỏi cửa sổ.',
    ),
    BookPara(
      [BookSeg('まちは、月のひかりにつつまれて、ぎんいろにかすんでいます。')],
      'The town was wrapped in moonlight, hazy and silver.',
      'Thị trấn được ánh trăng bao phủ, mờ mờ màu bạc.',
    ),
    BookPara(
      [
        BookSeg('月がいってしまうと、'),
        BookSeg('チェロは、しょんぼりとしていいました。', mark: '①', hl: 'q1'),
        BookSeg('「わたしは、うそをいってしまった。こわれているのに、こわれていないなんて」', hl: 'q1'),
      ],
      'When the moon had gone, the cello said, looking dejected: "I told a lie. Even though I am broken, I said I was not broken..."',
      'Khi mặt trăng đi rồi, cello nói với vẻ buồn thiu: "Mình đã nói dối. Rõ ràng là hỏng mà lại nói là không hỏng..."',
    ),
    BookPara(
      [BookSeg('すると、すぐよこのハープが、はんぶんしかないげんをふるわせて、いいました。')],
      'Then the harp right beside it, trembling its strings of which only half were left, said:',
      'Rồi cây đàn hạc ngay bên cạnh, rung những sợi dây chỉ còn một nửa, nói:',
    ),
    BookPara(
      [BookSeg('「じぶんがこわれた楽器《がっき》だなんて、だれが思《おも》いたいものですか。わたしだって、ゆめのなかでは、いつもすてきなえんそうをしているわ」')],
      '"Who would want to think of themselves as a broken instrument? In my dreams, I am always giving a wonderful performance."',
      '"Ai lại muốn nghĩ mình là nhạc cụ hỏng chứ? Trong mơ, tôi lúc nào cũng biểu diễn thật tuyệt."',
    ),
    BookPara(
      [BookSeg('ホルンがすみのほうからいいました。')],
      'The horn spoke from a corner.',
      'Cây kèn horn nói từ trong góc.',
    ),
    BookPara(
      [BookSeg('「ああもういちどえんそうがしたいなあ」', hl: 'q2')],
      '"Ah, I want to perform just once more."',
      '"Ôi, giá mà được biểu diễn thêm một lần nữa."',
    ),
    BookPara(
      [BookSeg('「'), BookSeg('□□□□', mark: '②', hl: 'q2'), BookSeg('がしたい」')],
      '"I want to ____." (Question 2 is about this blank.)',
      '"Muốn ____." (Câu hỏi 2 hỏi về chỗ trống này.)',
    ),
    BookPara(
      [BookSeg('トランペットもよこからいいました。「でも、できないなあ。こんなにこわれてしまっていて、できるはずがないよ」')],
      'The trumpet said from the side too: "But we can\'t. We are so broken, there is no way we could."',
      'Cây kèn trumpet cũng nói từ bên cạnh: "Nhưng không thể được. Hỏng thế này thì làm sao mà làm được."',
    ),
    BookPara(
      [BookSeg('やぶれたたいこがいいました。')],
      'The torn drum spoke.',
      'Cái trống rách lên tiếng.',
    ),
    BookPara(
      [
        BookSeg(
            '「いや、できるかもしれない。いやいや、きっとできる。たとえば、こわれた10の楽器《がっき》で、一つの楽器《がっき》になろう。10がだめなら15で、15がだめなら20で、一つの楽器《がっき》になるんだ」',
            hl: 'q3,q4,lv'),
      ],
      '"No, maybe we can. No, no, we surely can. For example, let ten broken instruments become one instrument. If ten is not enough, then fifteen; if fifteen is not enough, then twenty, to become one instrument."',
      '"Không, có thể làm được đấy. Không, chắc chắn làm được. Ví dụ, 10 nhạc cụ hỏng cùng thành một nhạc cụ. Nếu 10 chưa đủ thì 15, nếu 15 chưa đủ thì 20, cùng thành một nhạc cụ."',
    ),
    BookPara(
      [
        BookSeg('ビオラがいいました。', hl: 'q3'),
        BookSeg('「それは、', hl: 'q3'),
        BookSeg('めいあん', mark: '③', hl: 'q3'),
        BookSeg('だわ」', hl: 'q3'),
      ],
      'The viola said: "That is a fine idea."',
      'Cây viola nói: "Đó là một ý hay đấy."',
    ),
    BookPara(
      [BookSeg('ピッコロがいいました。「それならぼくにもできるかもしれない」')],
      'The piccolo said: "Then maybe even I can do it."',
      'Cây piccolo nói: "Vậy thì có lẽ mình cũng làm được."',
    ),
    BookPara(
      [BookSeg('もっきんがはずんだ声《こえ》でいいました。「やろう」「やろう」')],
      'The xylophone said in a bouncing voice: "Let\'s do it!" "Let\'s do it!"',
      'Cây mộc cầm nói bằng giọng háo hức: "Làm thôi!" "Làm thôi!"',
    ),
    BookPara(
      [BookSeg('バイオリンやコントラバス、オーボエ、フルートなども、立ちあがっていいました。')],
      'The violin, double bass, oboe, flute and others also stood up and spoke.',
      'Violin, contrabass, oboe, flute... cũng đứng dậy và nói.',
    ),
    BookPara(
      [BookSeg('楽器《がっき》たちは、それぞれあつまってれんしゅうをはじめました。')],
      'The instruments gathered in groups and began to practice.',
      'Các nhạc cụ tụ lại thành từng nhóm và bắt đầu luyện tập.',
    ),
    BookPara(
      [BookSeg('「もっとやさしい音を！」「レとソはなったぞ」「げんをもうちょっとしめて……、うん、いい音だ。」「ぼくはミの音をひく。きみはファの音をだしてくれないか」')],
      '"A softer sound, please!" "Re and Sol sounded!" "Tighten the strings a little more... yes, a good sound." "I\'ll play Mi. Could you play Fa?"',
      '"Âm dịu hơn nữa nhé!" "Nốt Rê và Sol kêu rồi!" "Siết dây thêm chút nữa... ừ, âm hay đấy." "Mình chơi nốt Mi. Cậu chơi nốt Fa được không?"',
    ),
    BookPara(
      [
        BookSeg('まいにちまいにちれんしゅうがつづけられました。そして、やっと音がでると、「できた」「できた」', hl: 'q4'),
        BookSeg('おどりあがってよろこびました。', mark: '④', hl: 'q4'),
      ],
      'They kept practicing day after day. Then, when at last a sound came out, "We did it!" "We did it!" They jumped up and down for joy.',
      'Ngày nào họ cũng tiếp tục luyện tập. Rồi khi cuối cùng cũng phát ra âm thanh, "Được rồi!" "Được rồi!" Họ nhảy lên vui mừng.',
    ),
    BookPara(
      [BookSeg('ある夜《よる》のこと、月は、楽器《がっき》そうこの上をとおりかかりました。すると、どこからか音楽《おんがく》がながれてきました。')],
      'One night, the moon was passing above the instrument warehouse. Then, from somewhere, music came flowing.',
      'Một đêm nọ, mặt trăng đi ngang qua phía trên kho nhạc cụ. Rồi từ đâu đó, tiếng nhạc vọng đến.',
    ),
    BookPara(
      [BookSeg('「なんときれいな音。だれがえんそうしているんだろう」月は、音のするほうへちかづいていきました。')],
      '"What a beautiful sound. Who is playing?" The moon drew closer to where the sound came from.',
      '"Âm thanh đẹp làm sao. Ai đang biểu diễn vậy nhỉ?" Mặt trăng tiến lại gần nơi có tiếng nhạc.',
    ),
    BookPara(
      [BookSeg('それは、まえにのぞいたことのある楽器《がっき》そうこからでした。')],
      'It came from the instrument warehouse it had peeked into before.',
      'Âm thanh đến từ kho nhạc cụ mà trước đây nó đã nhìn vào.',
    ),
    BookPara(
      [
        BookSeg('そこでは、1000の楽器《がっき》がいきいきと、えんそうにむちゅうでした。こわれた楽器《がっき》は、ひとつもありません。', hl: 'q5'),
        BookSeg('ひとつひとつがみんなりっぱな楽器《がっき》です。おたがいにたりないところをおぎないあって、音楽《おんがく》をつくっているのです。', hl: 'q5,lv'),
      ],
      'There, 1000 instruments were lively and absorbed in playing. There was not a single broken instrument. Every one was a splendid instrument. They made up for each other\'s shortcomings and were creating music.',
      'Ở đó, 1000 nhạc cụ đang sống động, mải mê biểu diễn. Không còn nhạc cụ nào hỏng cả. Từng cái đều là nhạc cụ tuyệt vời. Họ bù đắp chỗ thiếu cho nhau và cùng tạo nên âm nhạc.',
    ),
    BookPara(
      [
        BookSeg('月は、音楽《おんがく》におしあげられるように、空《そら》たかくのぼっていきました。', hl: 'q5'),
        BookSeg('「ああ、いいなあ」', hl: 'q5'),
      ],
      'As if pushed up by the music, the moon rose high into the sky. "Ah, how wonderful."',
      'Như được âm nhạc nâng lên, mặt trăng bay lên cao trên bầu trời. "Ôi, thích quá."',
    ),
    BookPara(
      [
        BookSeg('月は、うっとりときほれました。', mark: '⑤', hl: 'q5'),
        BookSeg('そして、ときどき思《おも》いだしては、ひかりのいとを大空《おおぞら》いっぱいにふきあげました。'),
      ],
      'The moon was enchanted. And from time to time, remembering it, it blew threads of light all across the great sky.',
      'Mặt trăng say mê ngây ngất. Và thỉnh thoảng nhớ lại, nó thổi những sợi ánh sáng khắp bầu trời rộng lớn.',
    ),
  ];

  static final List<BookQ> _qs = [
    // ---------- 問1 ----------
    BookQ(
      id: 'q1',
      label: '問1',
      kind: 'feel',
      prompt: l3(
        '――せん①「チェロは、しょんぼりとしていいました」とありますが、このときのチェロはどんな気《き》もちですか。',
        'Line ① says "The cello said, looking dejected." How does the cello feel at this time?',
        'Gạch chân ① nói "Cello nói với vẻ buồn thiu". Lúc này cello có cảm xúc thế nào?',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。チェロは「わたしは、うそを いってしまった」と いって いるね。\nこわれて いるのに「こわれて いない」と いって しまったんだ。\nうそを ついた あと、むねが ちくちく するような きもちを あらわす ことばは どれかな？\nそれと、どうして そう おもったか（りゆう）も えらぼう。',
        'Look at the highlighted part. The cello says "I told a lie."\nIt is broken, but it said "I am not broken."\nWhich word shows the uneasy feeling after telling a lie?\nAlso choose the reason why it feels that way.',
        'Hãy xem phần được tô sáng. Cello nói "Mình đã nói dối".\nDù đã hỏng nhưng lại nói "không hỏng".\nTừ nào diễn tả cảm giác day dứt sau khi nói dối?\nCũng hãy chọn lý do vì sao lại có cảm xúc đó.',
      ),
      hl: 'q1',
      labelA: l3('① どんな 気もち？', '① What feeling?', '① Cảm xúc gì?'),
      labelB: l3('② どうして？ (りゆう)', '② Why? (reason)', '② Vì sao? (lý do)'),
      opts: const [
        BookOpt('a', 'うしろめたい', 'guilty, uneasy', 'áy náy, day dứt', ok: true),
        BookOpt('b', 'うれしい', 'happy', 'vui'),
        BookOpt('c', 'ほっとした', 'relieved', 'nhẹ nhõm'),
        BookOpt('d', 'わくわくする', 'excited', 'háo hức'),
        BookOpt('e', 'おこっている', 'angry', 'tức giận'),
      ],
      opts2: const [
        BookOpt('r1', 'うそを いって しまって', 'because it told a lie', 'vì đã nói dối', ok: true),
        BookOpt('r2', '月が まどから のぞいて きて', 'because the moon peeked in the window', 'vì mặt trăng nhìn vào cửa sổ'),
        BookOpt('r3', '楽器たちが ねむって いて', 'because the instruments were sleeping', 'vì các nhạc cụ đang ngủ'),
        BookOpt('r4', 'ハープに わらわれて', 'because the harp laughed at it', 'vì bị đàn hạc cười'),
      ],
    ),
    // ---------- (問1) ----------
    BookQ(
      id: 'lv1',
      label: 'レベルアップ(問1)',
      kind: 'build',
      optional: true,
      prompt: l3(
        '――せん①「チェロは、しょんぼりとしていいました」とありますが、このときのチェロはどんな気《き》もちですか。（レベルアップ: 3つの わくを つないで、もっと くわしく こたえよう）',
        'Line ① says "The cello said, looking dejected." How does the cello feel at this time? (Level up: connect the three frames and answer in more detail)',
        'Gạch chân ① nói "Cello nói với vẻ buồn thiu". Lúc này cello có cảm xúc thế nào? (Level up: nối 3 khung lại và trả lời chi tiết hơn)',
      ),
      hint: l3(
        'ひかって いる ところと、そのまえを 見よう。ながい こたえは、できごとを じゅんばんに つなぐと つくれるよ。\n① 月に なにを いわれたかな？\n② チェロは なにを して しまったかな？\n③ そのあと、どんな 気もちに なったかな？\n1つずつ えらんで、つなげよう。',
        'Look at the highlighted part and what comes before. A long answer links events in order.\n① What did the moon say?\n② What did the cello end up doing?\n③ How did it feel afterwards?\nChoose one from each frame and connect them.',
        'Hãy xem phần được tô sáng và đoạn trước nó. Câu trả lời dài là nối các sự việc theo thứ tự.\n① Mặt trăng đã nói gì?\n② Cello đã làm gì?\n③ Sau đó cảm xúc ra sao?\nChọn mỗi khung một cụm rồi nối lại.',
      ),
      hl: 'q1',
      maxPick: 1,
      frames: [
        BookFrame(l3('① きっかけ', '① What started it', '① Khởi đầu'), const [
          BookOpt('lv111', 'チェロは、月に「こわれた 楽器の そうこだな」と いわれて、', 'the moon said "a warehouse of broken instruments," and the cello,', 'mặt trăng nói "kho nhạc cụ hỏng nhỉ", và cello', ok: true),
          BookOpt('lv112', 'こわれて いる ことを 月に 見られて、', 'the moon saw that it was broken, and the cello', 'bị mặt trăng nhìn thấy chỗ hỏng, và cello', ok: true),
          BookOpt('lv113', '月が まどから のぞいて きて おどろき、', 'the moon peeked in the window, startling the cello,', 'mặt trăng nhìn vào cửa sổ làm cello giật mình,', ok: true),
          BookOpt('lv114', 'チェロは、月に ほめられて、', 'the moon praised the cello, and the cello', 'mặt trăng khen cello, và cello'),
          BookOpt('lv115', 'チェロは、ハープに わらわれて、', 'the harp laughed at the cello, and the cello', 'đàn hạc cười cello, và cello'),
          BookOpt('lv116', 'チェロは、ほかの 楽器に おこされて、', 'other instruments woke the cello, and the cello', 'các nhạc cụ khác đánh thức cello, và cello'),
        ]),
        BookFrame(l3('② して しまった こと', '② What it ended up doing', '② Điều đã làm'), const [
          BookOpt('lv121', 'あわてて、ひびわれた せなかを かくし、', 'hurriedly hid its cracked back,', 'vội vàng giấu cái lưng bị nứt,', ok: true),
          BookOpt('lv122', '「こわれて なんか いません」と うそを いって しまい、', 'lied and said "we are not broken at all,"', 'lỡ nói dối "chúng tôi không hỏng chút nào",', ok: true),
          BookOpt('lv123', 'まぶしそうに 月を ながめながら、うそを ついて しまい、', 'gazing at the moon, dazzled, ended up lying,', 'vừa nhìn mặt trăng chói mắt vừa lỡ nói dối,', ok: true),
          BookOpt('lv124', 'まどから 月に とびついて、', 'jumped at the moon through the window,', 'nhảy tới mặt trăng qua cửa sổ,'),
          BookOpt('lv125', '月を おいはらい、', 'chased the moon away,', 'đuổi mặt trăng đi,'),
          BookOpt('lv126', 'すてきな えんそうを はじめて、', 'began a wonderful performance,', 'bắt đầu một buổi biểu diễn tuyệt vời,'),
        ]),
        BookFrame(l3('③ そのあとの 気もち', '③ The feeling afterwards', '③ Cảm xúc sau đó'), const [
          BookOpt('lv131', '月が いって しまった あと、うしろめたい 気もちに なった。', 'after the moon left, it felt guilty.', 'sau khi mặt trăng đi, cello thấy áy náy.', ok: true),
          BookOpt('lv132', 'うそを ついた ことが むねに ひっかかり、うしろめたい 気もちで しょんぼりして いる。', 'the lie weighed on its heart, and it felt guilty and dejected.', 'lời nói dối cứ day dứt, cello buồn thiu và áy náy.', ok: true),
          BookOpt('lv133', '「こわれて いないなんて うそを いって しまった」と、うしろめたく おもって いる。', 'it felt guilty, thinking "I lied that I am not broken."', 'cello áy náy nghĩ "mình đã nói dối là không hỏng".', ok: true),
          BookOpt('lv134', 'うまく ごまかせて、ほっと して いる。', 'it managed to fool the moon and felt relieved.', 'cello lừa được mặt trăng nên nhẹ nhõm.'),
          BookOpt('lv135', 'うそが うまく いき、とても うれしい 気もちだ。', 'the lie worked, and it felt very happy.', 'lời nói dối trót lọt nên rất vui.'),
          BookOpt('lv136', 'つよい 月に おこって、はらを たてて いる。', 'it was angry at the powerful moon.', 'cello giận mặt trăng mạnh mẽ.'),
        ]),
      ],
    ),
    // ---------- 問2 ----------
    BookQ(
      id: 'q2',
      label: '問2',
      kind: 'extract',
      prompt: l3(
        '□②に あてはまる 四字《よじ》の ことばを、文しょうの 中から かきぬきましょう。',
        'Find the four-letter word that fits in the blank ② from the story.',
        'Hãy tìm trong bài từ gồm 4 chữ điền vào chỗ trống ②.',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。ホルンが「もういちど ○○○○が したいなあ」と いって いるね。\n□②の ところにも「○○○○が したい」と かいてあるよ。\nホルンは どんな ことが したいのかな？ ことばを そのまま 見つけて、ひらがなを 1もじずつ えらぼう。',
        'Look at the highlighted part. The horn says "I want to ____ once more."\nThe blank ② also says "I want to ____."\nWhat does the horn want to do? Find the word as it is written and choose the hiragana one by one.',
        'Hãy xem phần được tô sáng. Horn nói "Muốn ____ thêm một lần nữa".\nChỗ trống ② cũng ghi "Muốn ____".\nHorn muốn làm gì? Tìm đúng từ trong bài rồi chọn từng chữ hiragana.',
      ),
      hl: 'q2',
      answer: 'えんそう',
    ),
    // ---------- 問3 ----------
    BookQ(
      id: 'q3',
      label: '問3',
      kind: 'choice',
      prompt: l3(
        '――せん③「めいあん」とありますが、どのようなかんがえですか。ふさわしいものを つぎから えらび、きごうで こたえましょう。',
        'Line ③ says "fine idea". What kind of idea is it? Choose the best one and answer with its letter.',
        'Gạch chân ③ nói "ý hay". Đó là ý kiến như thế nào? Chọn câu phù hợp nhất và trả lời bằng ký hiệu.',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。たいこが「こわれた 10の 楽器で、一つの 楽器に なろう」と いって いるね。\nビオラは それを「めいあん」と いったんだ。\nたいこの かんがえと おなじ ことを いって いる ものを えらぼう。\n「ひとりでは できなくても、みんなで…」と いう ことかな？',
        'Look at the highlighted part. The drum says "Let ten broken instruments become one instrument."\nThe viola called that a "fine idea."\nChoose the one that says the same thing as the drum.\nIs it about "even if one cannot alone, together…"?',
        'Hãy xem phần được tô sáng. Trống nói "10 nhạc cụ hỏng cùng thành một nhạc cụ".\nViola gọi đó là "ý hay".\nHãy chọn câu nói đúng điều giống ý của trống.\nCó phải là "một mình không làm được thì cùng nhau…" không?',
      ),
      hl: 'q3',
      opts: const [
        BookOpt('ア', 'みんなで 力《ちから》を あわせれば 一つの 楽器《がっき》として えんそうできると いう かんがえ。',
            'The idea that if everyone joins forces, they can perform as one instrument.',
            'Ý kiến rằng nếu mọi người hợp sức thì có thể biểu diễn như một nhạc cụ.',
            ok: true),
        BookOpt('イ', 'えんそうが したくても こわれて しまって できないと いう かんがえ。',
            'The idea that even though they want to perform, they are broken and cannot.',
            'Ý kiến rằng dù muốn biểu diễn nhưng đã hỏng nên không thể.'),
        BookOpt('ウ', '楽器《がっき》を いちど こわして 一つに すれば えんそうできると いう かんがえ。',
            'The idea that if you break instruments once and make them into one, they can perform.',
            'Ý kiến rằng nếu phá hỏng nhạc cụ một lần rồi gộp thành một thì có thể biểu diễn.'),
      ],
    ),
    // ---------- 問4 ----------
    BookQ(
      id: 'q4',
      label: '問4',
      kind: 'arrange',
      prompt: l3(
        '――せん④「おどりあがってよろこびました」とありますが、このときの 楽器《がっき》たちは どんな 気《き》もちですか。ことばの かけらを ならべて こたえましょう。',
        'Line ④ says "They jumped up and down for joy." How do the instruments feel? Arrange the word pieces to answer.',
        'Gạch chân ④ nói "Họ nhảy lên vui mừng". Các nhạc cụ có cảm xúc thế nào? Hãy sắp xếp các mảnh câu để trả lời.',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。まいにち なにを して いたかな？ そして、やっと どうなったかな？\n①「なにを したか」→ ②「どうなったか」→ ③「どんな きもちか」の じゅんに ならべると 1つの ぶんに なるよ。\nおはなしに かいて ない かけらは つかわないよ。',
        'Look at the highlighted part. What were they doing every day? And what finally happened?\nArrange in this order: ① what they did → ② what happened → ③ how they felt.\nDo not use pieces that are not in the story.',
        'Hãy xem phần được tô sáng. Mỗi ngày họ làm gì? Và cuối cùng điều gì xảy ra?\nSắp theo thứ tự: ① đã làm gì → ② điều gì xảy ra → ③ cảm xúc ra sao.\nĐừng dùng mảnh không có trong truyện.',
      ),
      hl: 'q4',
      opts: const [
        BookOpt('a', 'まいにち れんしゅうを つづけて', 'by practicing every day', 'luyện tập mỗi ngày'),
        BookOpt('b', 'やっと 音が でたので', 'because at last a sound came out', 'vì cuối cùng đã phát ra âm thanh'),
        BookOpt('c', 'とても うれしい 気もち。', 'a very happy feeling.', 'cảm giác rất vui.'),
        BookOpt('d', '月に ほめられたので', 'because the moon praised them', 'vì được mặt trăng khen'),
        BookOpt('e', 'こわれた ところが なおったので', 'because the broken parts were fixed', 'vì chỗ hỏng đã được sửa'),
      ],
      order: const ['a', 'b', 'c'],
    ),
    // ---------- (問4) ----------
    BookQ(
      id: 'lv4',
      label: 'レベルアップ(問4)',
      kind: 'build',
      optional: true,
      prompt: l3(
        '――せん④「おどりあがってよろこびました」とありますが、このときの 楽器《がっき》たちは どんな 気《き》もちですか。（レベルアップ: 3つの わくを つないで、もっと くわしく こたえよう）',
        'Line ④ says "They jumped up and down for joy." How do the instruments feel? (Level up: connect the three frames and answer in more detail)',
        'Gạch chân ④ nói "Họ nhảy lên vui mừng". Các nhạc cụ có cảm xúc thế nào? (Level up: nối 3 khung lại và trả lời chi tiết hơn)',
      ),
      hint: l3(
        'ひかって いる ところと、たいこの ことばを 見よう。\n① どんな きっかけが あったかな？\n② 楽器たちは、どんな ことを つづけたかな？\n③ やっと どう なって、どんな 気もちに なったかな？\n1つずつ えらんで、つなげよう。',
        'Look at the highlighted part and the drum\'s words.\n① What got them started?\n② What did the instruments keep doing?\n③ What finally happened, and how did they feel?\nChoose one from each frame and connect them.',
        'Hãy xem phần được tô sáng và lời của cái trống.\n① Điều gì là khởi đầu?\n② Các nhạc cụ đã tiếp tục làm gì?\n③ Cuối cùng chuyện gì xảy ra và họ cảm thấy thế nào?\nChọn mỗi khung một cụm rồi nối lại.',
      ),
      hl: 'q3,q4',
      maxPick: 1,
      frames: [
        BookFrame(l3('① きっかけ', '① What started it', '① Khởi đầu'), const [
          BookOpt('lv411', 'たいこが「みんなで 一つの 楽器に なろう」と いい、', 'the drum said "Let\'s become one instrument together,"', 'trống nói "Cùng nhau thành một nhạc cụ nào",', ok: true),
          BookOpt('lv412', 'ビオラが「めいあんだわ」と いって くれて、', 'the viola said "That is a fine idea,"', 'viola nói "Ý hay đấy",', ok: true),
          BookOpt('lv413', '「できるかもしれない」と おもえる ように なり、', 'they came to think "maybe we can do it,"', 'họ bắt đầu nghĩ "có lẽ mình làm được",', ok: true),
          BookOpt('lv414', '月に ほめて もらいたくて、', 'wanting the moon to praise them,', 'muốn được mặt trăng khen,'),
          BookOpt('lv415', 'こわれた ところが ひとりでに なおって、', 'their broken parts healed by themselves,', 'chỗ hỏng tự lành,'),
          BookOpt('lv416', 'しなければ おこられるので、', 'they would be scolded if they did not,', 'vì không làm sẽ bị mắng,'),
        ]),
        BookFrame(l3('② つづけた こと', '② What they kept doing', '② Điều họ đã tiếp tục'), const [
          BookOpt('lv421', 'みんなが あつまって、まいにち れんしゅうを つづけ、', 'they gathered and kept practicing every day,', 'mọi người tụ lại và luyện tập mỗi ngày,', ok: true),
          BookOpt('lv422', 'さいしょは うまく いかなくても、あきらめずに れんしゅうして、', 'even when it did not go well at first, they practiced without giving up,', 'dù lúc đầu không suôn sẻ vẫn luyện tập không bỏ cuộc,', ok: true),
          BookOpt('lv423', '「もっと やさしい 音を」と、おたがいに こえを かけあって、', 'they called out to each other "a softer sound,"', 'họ hô nhau "âm dịu hơn nữa nhé",', ok: true),
          BookOpt('lv424', 'ほかの 楽器と きょうそうして、', 'they competed with other instruments,', 'họ thi đua với các nhạc cụ khác,'),
          BookOpt('lv425', 'ねむって ばかり いて、', 'they just kept sleeping,', 'họ cứ ngủ mãi,'),
          BookOpt('lv426', 'そうこから でて いこうと して、', 'they tried to leave the warehouse,', 'họ cố rời khỏi kho,'),
        ]),
        BookFrame(l3('③ やっと…きもち', '③ At last... the feeling', '③ Cuối cùng... cảm xúc'), const [
          BookOpt('lv431', 'やっと 音が でたので、とても うれしい 気もちに なった。', 'at last a sound came out, and they felt very happy.', 'cuối cùng phát ra âm thanh nên họ rất vui.', ok: true),
          BookOpt('lv432', '「できた」と わかり、うれしくて おどりあがった。', 'they realized "we did it," and jumped for joy.', 'họ nhận ra "được rồi" và nhảy lên vì vui.', ok: true),
          BookOpt('lv433', 'れんしゅうが みのって、みんなで よろこびあった。', 'their practice paid off and they rejoiced together.', 'luyện tập có kết quả và họ cùng vui mừng.', ok: true),
          BookOpt('lv434', '月に ほめられて、てれくさい 気もちに なった。', 'the moon praised them and they felt shy.', 'được mặt trăng khen nên họ ngượng.'),
          BookOpt('lv435', 'こわれた ところが なおり、ほっと した。', 'their broken parts were fixed and they felt relieved.', 'chỗ hỏng được sửa nên họ nhẹ nhõm.'),
          BookOpt('lv436', 'れんしゅうが いやに なり、おこった。', 'they got sick of practicing and became angry.', 'họ chán luyện tập nên giận.'),
        ]),
      ],
    ),
    // ---------- 問5 ----------
    BookQ(
      id: 'q5',
      label: '問5',
      kind: 'feel',
      prompt: l3(
        '――せん⑤「月は、うっとりときほれました」とありますが、このときの 月は どんな 気《き》もちですか。かんがえて こたえましょう。',
        'Line ⑤ says "The moon was enchanted." How does the moon feel at this time? Think and answer.',
        'Gạch chân ⑤ nói "Mặt trăng say mê ngây ngất". Lúc này mặt trăng có cảm xúc gì? Hãy suy nghĩ và trả lời.',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。1000の 楽器が いきいきと えんそうして いるよ。\nこわれた 楽器は ひとつも ありません。みんなが たりない ところを おぎないあって いるね。\n月は それを 見て（きいて）どう おもったかな？ 「ああ、いいなあ」が ヒントだよ。\nきもちの ことばと、その りゆうを えらぼう。',
        'Look at the highlighted part. 1000 instruments are playing lively.\nThere is not a single broken instrument. They make up for each other\'s shortcomings.\nHow did the moon feel seeing (hearing) this? "Ah, how wonderful" is a clue.\nChoose the feeling word and the reason.',
        'Hãy xem phần được tô sáng. 1000 nhạc cụ đang biểu diễn sống động.\nKhông còn nhạc cụ hỏng nào. Mọi người bù đắp chỗ thiếu cho nhau.\nMặt trăng nghĩ gì khi thấy (nghe) điều đó? "Ôi, thích quá" là gợi ý.\nHãy chọn từ chỉ cảm xúc và lý do.',
      ),
      hl: 'q5',
      labelA: l3('① どんな 気もち？', '① What feeling?', '① Cảm xúc gì?'),
      labelB: l3('② どうして？ (りゆう)', '② Why? (reason)', '② Vì sao? (lý do)'),
      opts: const [
        BookOpt('a', 'かんどうした', 'moved, touched', 'xúc động'),
        BookOpt('b', 'さびしい', 'lonely', 'cô đơn'),
        BookOpt('c', 'つまらない', 'bored', 'chán'),
        BookOpt('d', 'こわい', 'scared', 'sợ'),
        BookOpt('e', 'おこっている', 'angry', 'tức giận'),
      ],
      opts2: const [
        BookOpt('r1', 'こわれた 楽器たちが 力を あわせて すてきな えんそうを して いるのを 見て',
            'because it saw the broken instruments joining forces for a wonderful performance',
            'vì thấy các nhạc cụ hỏng hợp sức biểu diễn thật tuyệt', ok: true),
        BookOpt('r2', '自分の ひかりが きれいだと ほめられて',
            'because its own light was praised as beautiful', 'vì ánh sáng của mình được khen đẹp'),
        BookOpt('r3', '楽器そうこが しずかに ねむって いて',
            'because the warehouse was sleeping quietly', 'vì kho nhạc cụ đang ngủ yên lặng'),
        BookOpt('r4', 'チェロが うそを ついた ことを 思いだして',
            'because it remembered the cello telling a lie', 'vì nhớ lại chuyện cello nói dối'),
      ],
    ),
    // ---------- レベルアップ ----------
    BookQ(
      id: 'lv5',
      label: 'レベルアップ(問5)',
      kind: 'build',
      optional: true,
      prompt: l3(
        '作者《さくしゃ》が この おはなしを よんだ 人に つたえたい ことは どんな ことだろう？ 3つの わくから ことばを えらんで、文しょうを つくろう。',
        'What does the author want to tell the readers of this story? Choose phrases from the three frames and build a paragraph.',
        'Tác giả muốn nhắn gửi điều gì đến người đọc truyện này? Hãy chọn các cụm từ trong 3 khung để tạo thành đoạn văn.',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。こわれた 楽器たちが 力を あわせる ところと、さいごの えんそうの ところだよ。\n① できごと: おはなしで なにが おこったかな？\n② わかること: そこから なにが わかるかな？\n③ つたえたいこと: さくしゃは なにを いいたいのかな？\nおはなしと ちがう こと、かんけいの ない ことは えらばないよ。',
        'Look at the highlighted part: the broken instruments joining forces, and the final performance.\n① Event: what happened in the story?\n② What we learn: what can we understand from it?\n③ The message: what does the author want to say?\nDo not choose things that differ from the story or are unrelated.',
        'Hãy xem phần được tô sáng: cảnh các nhạc cụ hỏng hợp sức và buổi biểu diễn cuối.\n① Sự việc: trong truyện đã xảy ra gì?\n② Điều rút ra: từ đó hiểu được gì?\n③ Điều muốn nhắn gửi: tác giả muốn nói gì?\nĐừng chọn điều khác với truyện hoặc không liên quan.',
      ),
      hl: 'lv',
      maxPick: 2,
      frames: [
        BookFrame(l3('① できごと', '① What happened', '① Sự việc'), const [
          BookOpt('f1a', 'こわれた 楽器たちが、力を あわせて れんしゅうを つづけ、すてきな 音楽を つくった。',
              'The broken instruments joined forces, kept practicing and made wonderful music.',
              'Các nhạc cụ hỏng hợp sức, tiếp tục luyện tập và tạo nên âm nhạc tuyệt vời.', ok: true),
          BookOpt('f1b', '月は、楽器たちの えんそうを きいて、うっとり した。',
              'The moon listened to the instruments\' performance and was enchanted.',
              'Mặt trăng nghe các nhạc cụ biểu diễn và say mê.', ok: true),
          BookOpt('f1c', '楽器たちは、おたがいの たりない ところを おぎなって えんそうした。',
              'The instruments made up for each other\'s shortcomings as they played.',
              'Các nhạc cụ bù đắp chỗ thiếu cho nhau khi biểu diễn.', ok: true),
          BookOpt('f1d', '月が、こわれた 楽器そうこを ぜんぶ こわして しまった。',
              'The moon destroyed the whole broken-instrument warehouse.',
              'Mặt trăng phá hủy toàn bộ kho nhạc cụ hỏng.'),
          BookOpt('f1e', 'チェロが ひとりで ぜんぶの 楽器を なおした。',
              'The cello alone fixed all the instruments.',
              'Cello một mình sửa hết các nhạc cụ.'),
          BookOpt('f1f', '楽器たちは、月を おいかけて そらへ とんで いった。',
              'The instruments chased the moon and flew into the sky.',
              'Các nhạc cụ đuổi theo mặt trăng bay lên trời.'),
        ]),
        BookFrame(l3('② わかること', '② What we learn', '② Điều rút ra'), const [
          BookOpt('f2a', 'ひとりでは できない ことも、みんなで 力を あわせれば できる。',
              'Even what one cannot do alone, we can do if we join forces.',
              'Điều một mình không làm được, hợp sức lại thì làm được.', ok: true),
          BookOpt('f2b', 'こわれて いても、一つ一つに ねうちが ある。',
              'Even if broken, each one has value.',
              'Dù hỏng, mỗi cái đều có giá trị.', ok: true),
          BookOpt('f2c', 'たりない ところは、たがいに おぎない あう ことが できる。',
              'We can make up for each other\'s shortcomings.',
              'Chỗ thiếu sót có thể bù đắp cho nhau.', ok: true),
          BookOpt('f2d', 'ひとりで がんばる ほうが、いい 音が でる。',
              'Working hard alone makes a better sound.',
              'Cố gắng một mình thì âm thanh hay hơn.'),
          BookOpt('f2e', 'こわれた ものは、すてた ほうが いい。',
              'Broken things are better thrown away.',
              'Đồ hỏng thì nên vứt đi.'),
          BookOpt('f2f', '月は、いつも ひとりで かがやいて いる。',
              'The moon always shines alone.',
              'Mặt trăng lúc nào cũng tỏa sáng một mình.'),
        ]),
        BookFrame(l3('③ つたえたいこと', '③ The message', '③ Điều muốn nhắn gửi'), const [
          BookOpt('f3a', 'みんなが 力を あわせる ことが たいせつだと つたえたい。',
              'Wants to say that joining forces is important.',
              'Muốn nhắn rằng hợp sức với nhau là quan trọng.', ok: true),
          BookOpt('f3b', 'ひとりひとりの たりない ところを みとめて、たすけ あおうと つたえたい。',
              'Wants to say that we should accept each other\'s shortcomings and help one another.',
              'Muốn nhắn rằng hãy chấp nhận chỗ thiếu của nhau và giúp đỡ nhau.', ok: true),
          BookOpt('f3c', 'こわれて いても、あきらめずに れんしゅうすれば、すてきな ことが できると つたえたい。',
              'Wants to say that even if broken, if we keep practicing without giving up, we can do wonderful things.',
              'Muốn nhắn rằng dù hỏng, nếu không bỏ cuộc và luyện tập thì làm được điều tuyệt vời.', ok: true),
          BookOpt('f3d', 'うそは どんな ときも ついて よいと つたえたい。',
              'Wants to say that lies are always fine to tell.',
              'Muốn nhắn rằng nói dối lúc nào cũng được.'),
          BookOpt('f3e', 'ほかの 人に まけないように がんばろうと つたえたい。',
              'Wants to say that we should try hard not to lose to others.',
              'Muốn nhắn rằng hãy cố gắng để không thua người khác.'),
          BookOpt('f3f', '月は えらいと つたえたい。',
              'Wants to say that the moon is great.',
              'Muốn nhắn rằng mặt trăng thật giỏi.'),
        ]),
      ],
    ),
  ];
}
