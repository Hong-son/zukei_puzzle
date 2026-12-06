import '../widgets/word_scene.dart';

// 小1後期9 国語の「ことばの いみ」(S9K08)・「どちらにも つながる 文」(S9K09) の もんだい せんようの ヒント。
// think: かんがえかた ヒント (こたえの ア〜カ は いわない)。
// scene: うごく え (word_scene.dart)。 tests: つながるか ためす アニメ。
class S9Hint {
  final String word; // 「かばう」など (アニメの タイトル)
  final Map<String, String> think;
  final String? scene;
  final List<String> tails; // S9K09: ふたつの あとの 文
  final List<TsunagiTest> tests;
  const S9Hint({required this.word, required this.think, this.scene, this.tails = const [], this.tests = const []});

  // もんだいを えらぶ ときに みせる ことば
  String get pickLabel => scene != null ? word : (tails.isEmpty ? word : tails[0]);

  static Map<String, String> _m(String ja, String en, String vi) => {'ja': ja, 'en': en, 'vi': vi};

  static bool has(String lessonId) => lessonId == 'S9K08' || lessonId == 'S9K09';

  static S9Hint? of(String lessonId, int i) {
    final list = lessonId == 'S9K08' ? _meaning : (lessonId == 'S9K09' ? _tsunagi : null);
    if (list == null || i < 0 || i >= list.length) return null;
    return list[i];
  }

  // ---------- S9K08 ことばの いみ ----------
  static final List<S9Hint> _meaning = [
    S9Hint(
      word: 'かばう',
      scene: 'kabau',
      think: _m(
        '「かばう」は、よわい 人や こまって いる 人が ひどい 目に あわないように、まえに 立って まもって あげる ことだよ。\nれい：ともだちが いじめられそうな とき、「やめて！」と まえに 立って まもる のは「かばう」。\nこの 文は、ははに しかられて ないて いる おとうとを、あにが どう して あげる のかな？\nその いみに いちばん ちかい ものを えらぼう。「ほかの ものから まもり、たすける」が ヒントだよ。',
        '「かばう」 means standing up for someone weak or in trouble so that they are not treated badly.\nExample: when a friend is about to be bullied, you stand in front and say 「Stop!」 — that is 「かばう」.\nIn this sentence, what does the big brother do for the little brother who was scolded by mom?\nChoose the meaning closest to that.',
        '「かばう」 là đứng ra che chở cho người yếu hoặc đang gặp khó khăn để họ không bị đối xử tệ.\nVí dụ: khi bạn sắp bị bắt nạt, con đứng chắn trước và nói 「Dừng lại!」 — đó là 「かばう」.\nTrong câu này, anh trai làm gì cho em trai đang bị mẹ mắng?\nHãy chọn nghĩa gần nhất với việc đó.',
      ),
    ),
    S9Hint(
      word: 'いたわる',
      scene: 'itawaru',
      think: _m(
        '「いたわる」は、お年よりや からだが よわって いる 人に、やさしく して 大せつに する ことだよ。\nれい：おばあさんが おもい にもつを もって いたら「だいじょうぶ？」と こえを かけて、もって あげる。\nこの 文は「お年よりを（　）気もちを わすれては いけない」。お年よりに どんな 気もちで せっするのが いいかな？\nつよく しかったり、おいはらったり するのは ちがうね。',
        '「いたわる」 means treating an elderly or weak person gently and with care.\nExample: when a grandma carries a heavy bag, you ask 「Are you okay?」 and carry it for her.\nThe sentence says 「Do not forget the feeling of （　） the elderly」. What feeling should we have toward them?\nBeing harsh or chasing them away is not it.',
        '「いたわる」 là đối xử dịu dàng, quan tâm trân trọng người già hoặc người yếu.\nVí dụ: bà xách túi nặng thì con hỏi 「Bà có sao không ạ?」 rồi xách giúp.\nCâu này nói 「Đừng quên tấm lòng （　） người già」. Ta nên có tấm lòng thế nào với họ?\nQuát mắng hay xua đuổi thì không phải.',
      ),
    ),
    S9Hint(
      word: 'せがむ',
      scene: 'segamu',
      think: _m(
        '「せがむ」は、「ね、おねがい！ おねがい！」と、なんども しつこく たのむ ことだよ。\nれい：おもちゃやさんで「かって、かって〜」と おかあさんの ふくを ひっぱる ようす。\nこの 文は「ケーキが たべたいと ははに（　）」。ケーキが ほしい 子は、ははに どう する かな？\n「ねがいを かなえて くれる ように しつこく たのむ」が いちばん ちかい ものだよ。',
        '「せがむ」 means asking again and again, persistently: 「Please, please!」\nExample: at a toy shop, a child tugs mom\'s clothes saying 「Buy it, buy it~」.\nThe sentence is 「He wanted cake and （　） his mom」. What does a child who wants cake do?\nFind the meaning about asking persistently so that the wish comes true.',
        '「せがむ」 là nài nỉ dai dẳng, xin đi xin lại: 「Mẹ ơi, làm ơn mà!」\nVí dụ: ở tiệm đồ chơi, em bé kéo áo mẹ nói 「Mua đi, mua đi mà~」.\nCâu này là 「Muốn ăn bánh nên （　） mẹ」. Đứa trẻ muốn bánh sẽ làm gì với mẹ?\nHãy tìm nghĩa là nài nỉ dai dẳng để được toại nguyện.',
      ),
    ),
    S9Hint(
      word: 'そむく',
      scene: 'somuku',
      think: _m(
        '「そむく」は、いわれた ことや きまりに さからって、いう ことを きかない ことだよ。\nれい：王さまが「こっちへ 来い」と いったのに、わざと はんたいに いって しまう。\nこの 文は「けらいが 王さまに（　）」。けらいが 王さまの いう ことを きかなかった としたら、どう したことに なるかな？\n「さからう」と いう いみの ものを さがそう。',
        '「そむく」 means going against what you were told or the rules, and not obeying.\nExample: the king says 「Come here」, but the servant deliberately goes the opposite way.\nThe sentence is 「The servant （　） the king」. If he did not obey the king, what did he do?\nLook for the meaning 「go against」.',
        '「そむく」 là làm trái điều được bảo hoặc quy định, không nghe lời.\nVí dụ: vua bảo 「Lại đây」 nhưng người hầu cố tình đi hướng ngược lại.\nCâu này là 「Người hầu （　） nhà vua」. Nếu không nghe lời vua thì anh ta đã làm gì?\nHãy tìm nghĩa là 「làm trái」.',
      ),
    ),
    S9Hint(
      word: 'こばむ',
      scene: 'kobamu',
      think: _m(
        '「こばむ」は、たのまれた ことを「いやです」「だめです」と ことわって、うけ入れない ことだよ。\nれい：ともだちが「かして」と いっても「だめ」と ことわる。\nこの 文は「ともだちからの たのみを（　）」。たのみを うけ入れない とき、どう する ことに なるかな？\n「ことわる」と いう いみの ものを さがそう。',
        '「こばむ」 means saying 「No」 to a request and not accepting it.\nExample: a friend says 「Lend it to me」, and you refuse.\nThe sentence is 「（　） a friend\'s request」. What do you do when you do not accept a request?\nLook for the meaning 「refuse」.',
        '「こばむ」 là từ chối lời nhờ vả, nói 「Không」 và không chấp nhận.\nVí dụ: bạn nói 「Cho mượn với」 và con từ chối.\nCâu này là 「（　） lời nhờ của bạn」. Khi không chấp nhận lời nhờ thì ta làm gì?\nHãy tìm nghĩa là 「từ chối」.',
      ),
    ),
    S9Hint(
      word: 'はぶく',
      scene: 'habuku',
      think: _m(
        '「はぶく」は、いらない ところや つかわない ところを とりのぞいて、へらす ことだよ。\nれい：ながい 文の いらない ところを けして みじかく する。\nこの 文は「と中の 文しょうを（　）」。いらない 文しょうを どう するのかな？\n「とりのぞく。へらす。」と いう いみの ものを さがそう。',
        '「はぶく」 means taking out the parts you do not need so that it becomes less.\nExample: crossing out unnecessary parts of a long sentence to make it shorter.\nThe sentence is 「（　） the middle part of the text」. What do you do with unneeded text?\nLook for the meaning 「remove, reduce」.',
        '「はぶく」 là bỏ đi phần không cần thiết để rút gọn.\nVí dụ: gạch bỏ chỗ thừa trong câu dài để câu ngắn hơn.\nCâu này là 「（　） phần giữa của bài văn」. Với phần không cần thiết thì ta làm gì?\nHãy tìm nghĩa là 「loại bỏ, giảm bớt」.',
      ),
    ),
  ];

  // ---------- S9K09 どちらにも つながる 文 ----------
  static final List<S9Hint> _tsunagi = [
    S9Hint(
      word: 'でも・だから',
      tails: const ['でも、なかなかった。', 'だから、大きな こえで ないた。'],
      think: _m(
        'ふたつの 文は「でも」と「だから」で はじまって いるね。\n「でも」は、まえの ことと はんたいの ことが つづく ときの ことば。「だから」は、まえの ことが わけ（りゆう）に なる ときの ことば。\n「（　）でも、なかなかった。」…ふつうは なきそうな ことが あったのに、なかなかった、と つながる 文は？\n「（　）だから、大きな こえで ないた。」…大きな こえで ないた わけに なる 文は？\n（　）に 1つずつ 入れて、りょうほうで いみが とおる 文を えらぼう！',
        'Both sentences start with 「でも」 and 「だから」.\n「でも」 introduces the opposite of what came before. 「だから」 introduces a result, with the previous sentence as the reason.\n「（　）でも、なかなかった」 — which sentence says something that would normally make you cry, yet he did not?\n「（　）だから、大きな こえで ないた」 — which sentence gives a reason for crying loudly?\nTry each choice in both blanks and pick the one that works for both!',
        'Hai câu đều bắt đầu bằng 「でも」 và 「だから」.\n「でも」 nối với điều trái ngược với câu trước. 「だから」 nối với kết quả, câu trước là lý do.\n「（　）でも、なかなかった」 — câu nào là chuyện bình thường sẽ khiến khóc nhưng cậu vẫn không khóc?\n「（　）だから、大きな こえで ないた」 — câu nào là lý do để khóc to?\nHãy thử từng đáp án vào cả hai chỗ và chọn câu đúng với cả hai!',
      ),
      tests: [
        TsunagiTest('ころんで ひざを すりむいて、とても いたかった。', true, true,
            _m('ころんで とても いたかった。でも、なかなかった（ぎゃく）。いたかった。だから、ないた（わけ）。どちらにも つながるよ！',
                'Painful. But he did not cry (opposite). Painful, so he cried (reason). It works for both!',
                'Rất đau. Nhưng không khóc (trái ngược). Rất đau nên khóc (lý do). Nối được với cả hai!')),
        TsunagiTest('ころんだけれど、ぜんぜん いたくなかった。', false, false,
            _m('いたく なかった のなら、なかないのは ふつう。「でも」で ぎゃくに ならないし、ないた わけにも ならないよ。',
                'If it did not hurt, not crying is normal. It is not the opposite, and it is not a reason to cry.',
                'Nếu không đau thì không khóc là bình thường. Không trái ngược và cũng không phải lý do để khóc.')),
        TsunagiTest('ごはんを たくさん たべて、おなかが いっぱいだった。', false, false,
            _m('おなかが いっぱいなのと、ないた ことは かんけいが ないよ。', 'Being full has nothing to do with crying.', 'No bụng không liên quan đến việc khóc.')),
      ],
    ),
    S9Hint(
      word: 'でも・だから',
      tails: const ['でも、はしるのは きらいだ。', 'だから、れんしゅうを する。'],
      think: _m(
        '「でも」は ぎゃく、「だから」は わけ（りゆう）の ことばだったね。\n「（　）でも、はしるのは きらいだ。」…「サッカーは ○○だけど、はしるのは きらい」と ぎゃくに なる 文は？\n「（　）だから、れんしゅうを する。」…れんしゅうを する わけに なる 文は？\nえらびしを 1つずつ 入れて、りょうほうで いみが とおるか たしかめよう！',
        '「でも」 means opposite, 「だから」 means reason.\n「（　）でも、はしるのは きらいだ」 — which sentence says 「I like soccer, but I hate running」 (the opposite)?\n「（　）だから、れんしゅうを する」 — which sentence is a reason to practice?\nTry each choice in both blanks and check!',
        '「でも」 là trái ngược, 「だから」 là lý do.\n「（　）でも、はしるのは きらいだ」 — câu nào tạo nghĩa trái ngược kiểu 「Thích bóng đá nhưng ghét chạy」?\n「（　）だから、れんしゅうを する」 — câu nào là lý do để luyện tập?\nHãy thử từng đáp án vào cả hai chỗ rồi kiểm tra!',
      ),
      tests: [
        TsunagiTest('サッカーは すきだ。', true, true,
            _m('すきだ。でも、はしるのは きらい（ぎゃく）。すきだ。だから、れんしゅうする（わけ）。どちらにも つながるよ！',
                'I like it. But I hate running (opposite). I like it, so I practice (reason). It works for both!',
                'Thích. Nhưng ghét chạy (trái ngược). Thích nên luyện tập (lý do). Nối được với cả hai!')),
        TsunagiTest('サッカーは きらいだ。', false, false,
            _m('きらいなら「でも」で ぎゃくに ならないし、「きらいだから れんしゅうを する」も へんだね。',
                '「I dislike soccer. But I hate running」 is not an opposite, and 「I dislike it, so I practice」 is strange.',
                'Ghét bóng đá thì 「でも」 không tạo trái ngược, và 「ghét nên luyện tập」 cũng lạ.')),
        TsunagiTest('ひるごはんを たべた。', false, false,
            _m('サッカーとは かんけいが ないよ。', 'It has nothing to do with soccer.', 'Không liên quan đến bóng đá.')),
      ],
    ),
    S9Hint(
      word: 'でも・だから',
      tails: const ['でも、えん足に いった。', 'だから、いえで ねていた。'],
      think: _m(
        '「でも」は ぎゃく、「だから」は わけ（りゆう）だよ。\n「（　）でも、えん足に いった。」…えん足に いけなさそうな ことが あったのに、いった、と つながる 文は？\n「（　）だから、いえで ねていた。」…いえで ねて いる わけに なる 文は？\nどちらか 1つだけに つながる 文は ×。りょうほうに つながる 文が こたえだよ！',
        '「でも」 means opposite, 「だから」 means reason.\n「（　）でも、えん足に いった」 — which sentence is something that would stop you from going on the trip, yet you went?\n「（　）だから、いえで ねていた」 — which sentence is a reason to stay in bed at home?\nA sentence that fits only one is wrong. The answer must fit both!',
        '「でも」 là trái ngược, 「だから」 là lý do.\n「（　）でも、えん足に いった」 — câu nào là chuyện khiến khó đi dã ngoại nhưng vẫn đi?\n「（　）だから、いえで ねていた」 — câu nào là lý do ở nhà nằm nghỉ?\nCâu chỉ nối được với một bên là sai. Đáp án phải nối được với cả hai!',
      ),
      tests: [
        TsunagiTest('かぜを ひいた。', true, true,
            _m('かぜを ひいた。でも、えん足に いった（ぎゃく）。かぜを ひいた。だから、ねていた（わけ）。どちらにも つながるよ！',
                'I caught a cold. But I went (opposite). I caught a cold, so I stayed in bed (reason). It works for both!',
                'Bị cảm. Nhưng vẫn đi dã ngoại (trái ngược). Bị cảm nên nằm ở nhà (lý do). Nối được với cả hai!')),
        TsunagiTest('てんきが よかった。', false, false,
            _m('てんきが いいなら えん足に いくのは ふつう。「でも」には ならないし、いえで ねている わけにも ならないよ。',
                'With good weather, going is normal — not an opposite. It is also no reason to stay home.',
                'Trời đẹp thì đi dã ngoại là bình thường — không trái ngược, và cũng không phải lý do ở nhà.')),
        TsunagiTest('おべんとうを わすれた。', true, false,
            _m('「でも、えん足に いった」とは つながるけど、「だから、いえで ねていた」には ならないね。りょうほうに つながらないと だめだよ。',
                'It fits 「But I went on the trip」, but not 「so I stayed in bed」. It must fit both.',
                'Nối được với 「Nhưng vẫn đi dã ngoại」 nhưng không nối được 「nên nằm ở nhà」. Phải nối được cả hai.')),
      ],
    ),
    S9Hint(
      word: 'でも・だから',
      tails: const ['でも、正じきに いい出せなかった。', 'だから、「ごめんなさい。」と いった。'],
      think: _m(
        '「でも」は ぎゃく、「だから」は わけ（りゆう）だよ。\n「（　）でも、正じきに いい出せなかった。」…じぶんが した わるい ことを、正じきに いえなかった、と つながる 文は？（じぶんが 花びんを どうしたのか 見よう）\n「（　）だから、ごめんなさいと いった。」…「ごめんなさい」は どんな ときに いう ことばかな？ その わけに なる 文を さがそう。\nりょうほうに つながる 文が こたえだよ！',
        '「でも」 means opposite, 「だから」 means reason.\n「（　）でも、正じきに いい出せなかった」 — which sentence is something you should honestly say, yet could not?\n「（　）だから、ごめんなさいと いった」 — when do we say 「sorry」? Find the sentence that gives that reason.\nThe answer must fit both!',
        '「でも」 là trái ngược, 「だから」 là lý do.\n「（　）でも、正じきに いい出せなかった」 — câu nào là điều nên nói thật nhưng lại không nói được?\n「（　）だから、ごめんなさいと いった」 — ta nói 「xin lỗi」 khi nào? Hãy tìm câu là lý do đó.\nĐáp án phải nối được với cả hai!',
      ),
      tests: [
        TsunagiTest('ボールを けって あそんで いて、花びんを わって しまった。', true, true,
            _m('花びんを わって しまった。でも、いい出せなかった（ぎゃく）。わって しまった。だから、ごめんなさいと いった（わけ）。どちらにも つながるよ！',
                'I broke the vase. But I could not say it (opposite). I broke it, so I said sorry (reason). It works for both!',
                'Mình làm vỡ bình hoa. Nhưng không dám nói thật (trái ngược). Mình làm vỡ nên nói xin lỗi (lý do). Nối được với cả hai!')),
        TsunagiTest('わたしは さわって いないのに、花びんが われて いた。', false, false,
            _m('さわって いないなら、わるい ことを して いないね。「いい出せなかった」は へんだし、「ごめんなさい」と いう わけも ないよ。',
                'If I did not touch it, I did nothing wrong: 「could not say it」 is odd and there is no reason to say sorry.',
                'Nếu mình không chạm vào thì mình không có lỗi: 「không dám nói thật」 là lạ và cũng không có lý do xin lỗi.')),
        TsunagiTest('ともだちが ボールを なげて、花びんを わって しまった。', false, false,
            _m('花びんを わったのは ともだち。わたしが「ごめんなさい」と いう わけには ならないよ。',
                'The friend broke the vase, so that is no reason for me to say sorry.',
                'Bạn làm vỡ bình hoa nên mình không có lý do để xin lỗi.')),
      ],
    ),
  ];
}
