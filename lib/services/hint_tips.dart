import 'package:flutter/material.dart';
import '../widgets/hint_dialog.dart';
import 'reward_service.dart';

// ヒントの だんかい。
//  ① かんがえかた ヒント (むりょう): こたえは おしえない。どう かんがえるかを つたえる。
//  ② くわしく みる (⭐1): ① を 見て、じぶんで 2かい こたえて みてから つかえる。
class HintLadder {
  static int tries = 0; // この もんだいで「こたえる」を おした かず
  static bool tipSeen = false; // ① を 見たか
  static const int needTries = 2; // 「じっくり ためした」と みとめる かいすう
  static const int minGapSec = 20; // 1かい ごとに あける さいていの びょうすう (れんだ ぼうし)
  static bool revealedAnswer = false; // こたえを そのまま 見た (ごほうび なし・「できた」に ならない)
  static bool penaltyCharged = false; // ためさずに こたえを 見て ⭐を へらした
  static const int giveUpPenalty = 2; // ためさずに こたえを 見た ときの ⭐
  static int genuine = 0; // 「じっくり ためした」かず
  static DateTime _mark = DateTime.now();
  static int lastLost = 0; // さいごの ペナルティで へった ⭐

  // ヒントの ボタンを だす/かくす ために、こたえた かずが かわった ことを しらせる
  static final ValueNotifier<int> version = ValueNotifier<int>(0);
  static void _bump() {
    version.value++;
  }

  static void reset() {
    tries = 0;
    tipSeen = false;
    revealedAnswer = false;
    penaltyCharged = false;
    genuine = 0;
    lastLost = 0;
    _mark = DateTime.now();
    // ビルドちゅうに よばれても だいじょうぶな よう、つぎの フレームで しらせる
    WidgetsBinding.instance.addPostFrameCallback((_) => _bump());
  }

  // 「こたえる」を おした とき (Cheer.onWrong から よばれる)。
  // まえの こたえから minGapSec びょう いじょう たって いれば「じっくり ためした 1かい」。
  static void onSubmit(int t) {
    tries = t;
    _bump();
    final now = DateTime.now();
    if (now.difference(_mark).inSeconds >= minGapSec) {
      genuine++;
      _mark = now;
    }
  }

  // じっくり 2かい ためした か
  static bool get tried => genuine >= needTries;

  // 「こたえを 見る」を じっさいに みせる ときに よぶ。
  //  ・ぜんぶ みせる (opt.full): ごほうびが なくなり「できた」にも ならない。
  //    まだ ためして いなかったら ⭐を へらす (1レッスンに 1かい)
  //  ・いちぶ だけ (opt.full == false): ⭐を opt.cost へらす だけ
  static Future<bool> commit(RewardService rs, HintOption opt) async {
    if (!opt.reveal) return true;
    final ok = await rs.spendStars(opt.cost);
    if (!ok) return false;
    if (!opt.full) return true;
    lastLost = 0;
    if (!revealedAnswer && !tried && !penaltyCharged) {
      lastLost = await rs.penalize(giveUpPenalty);
      penaltyCharged = true;
    }
    revealedAnswer = true;
    return true;
  }
}

class HintTips {
  static void show(BuildContext context, String lang, String key) {
    HintLadder.tipSeen = true;
    final t = _tips[key] ?? _tips['default']!;
    final text = lang == 'ja' ? t[0] : (lang == 'en' ? t[1] : t[2]);
    showDialog(context: context, builder: (_) => KidHintDialog(lang: lang, text: text));
  }

  // [ja, en, vi] の じゅんばん。\n で ステップを わける。
  static const Map<String, List<String>> _tips = {
    'default': [
      'もんだいを もういちど ゆっくり よもう。\nわかる ところから、ひとつずつ やってみよう。\nまよったら、まず じぶんで こたえて みよう！',
      'Read the problem again slowly.\nStart with the parts you understand, one at a time.\nIf you are unsure, try an answer first!',
      'Hãy đọc lại đề thật chậm.\nBắt đầu từ chỗ con hiểu, làm từng bước một.\nNếu phân vân, cứ thử trả lời trước nhé!',
    ],
    'back': [
      'さいころの「うしろ」は、「まえ」と むかいあう めだよ。\nむかいあう めを たすと、いつも「7」に なるよ。\n「7 − まえの め」を けいさんしてみよう！',
      'The back of a die faces the front.\nOpposite faces always add up to 「7」.\nTry 「7 − the front number」!',
      'Mặt sau của xúc xắc đối diện mặt trước.\nHai mặt đối nhau cộng lại luôn bằng 「7」.\nHãy tính 「7 − số mặt trước」!',
    ],
    'dice': [
      'さいころの むかいあう めを たすと、いつも「7」に なるよ。\nみえて いる めの はんたいがわを かんがえよう。\n「7 − みえて いる め」で もとめられるよ！',
      'Opposite faces of a die always add up to 「7」.\nThink about the face opposite to the one you can see.\nTry 「7 − the visible number」!',
      'Hai mặt đối nhau của xúc xắc cộng lại luôn bằng 「7」.\nHãy nghĩ tới mặt đối diện với mặt đang thấy.\nThử 「7 − số đang thấy」!',
    ],
    'stack': [
      'さいころの むかいあう めを たすと「7」だよ。\nつみあげた ところは、したの めと うえの めが かくれて しまうね。\nかくれた めは「7」から ひいて かんがえよう。',
      'Opposite faces add up to 「7」.\nWhen dice are stacked, the touching faces are hidden.\nUse 7 minus a visible face to find the hidden one.',
      'Hai mặt đối nhau cộng lại bằng 「7」.\nKhi xếp chồng, các mặt tiếp xúc bị che.\nDùng 7 trừ đi mặt đang thấy để tìm mặt bị che.',
    ],
    'hide': [
      'さいころの むかいあう めは あわせて「7」だよ。\nみえて いる めから、かくれて いる めを かんがえよう。\nヒントの かずを よく 見て、ますを えらぼう。',
      'Opposite faces add up to 「7」.\nFrom the faces you can see, work out the hidden ones.\nLook carefully at the clue numbers before choosing.',
      'Hai mặt đối nhau cộng lại bằng 「7」.\nTừ các mặt nhìn thấy, hãy suy ra mặt bị che.\nXem kỹ các số gợi ý rồi mới chọn ô.',
    ],
    'pick': [
      'さいころの めの ならびかたを たしかめよう。\nまず 1つの めに ちゅうもくして、となりに くる めを おもいだそう。\nちがう ところが 1つでも あれば、その こたえは ちがうよ。',
      'Check how the faces are arranged.\nFocus on one face and think about which faces sit next to it.\nIf even one thing does not match, that choice is wrong.',
      'Hãy kiểm tra cách sắp xếp các mặt.\nTập trung vào một mặt và nghĩ xem mặt nào nằm cạnh nó.\nChỉ cần một chỗ không khớp là lựa chọn đó sai.',
    ],
    'net': [
      'ひらいた かたちを、あたまの なかで おりたたんで みよう。\n6まいの めが かさならずに、ぴったり さいころに なるかな？\nかさなって しまう ところが あれば、さいころには ならないよ。',
      'Fold the shape in your head.\nDo the 6 faces fit exactly without overlapping?\nIf any faces overlap, it cannot become a die.',
      'Hãy gấp hình trong đầu.\n6 mặt có khớp vừa vặn mà không chồng lên nhau không?\nNếu có mặt bị chồng lên nhau thì không gấp được thành xúc xắc.',
    ],
    'mark': [
      'ずを あたまの なかで おりたたんで みよう。\n◎の めの まわりに、どの めが くるかな？\nとなりあう めと、むかいあう めを くべつ しよう。',
      'Fold the net in your head.\nWhich faces end up around the ◎ face?\nTell apart neighbouring faces and opposite faces.',
      'Hãy gấp hình trong đầu.\nCác mặt nào sẽ nằm quanh mặt ◎?\nPhân biệt mặt kề nhau và mặt đối nhau.',
    ],
    'blocks': [
      'うえ・まえ・よこから 見た ずを、ぜんぶ いっしょに 見よう。\nぜんぶの ずに あう つみかたを かんがえるよ。\nまず「ぜったいに ある ところ」から きめよう。',
      'Look at the top, front and side views together.\nFind an arrangement that matches all of them.\nStart with the places that must have a block.',
      'Hãy xem hình nhìn từ trên, trước và bên cạnh cùng lúc.\nTìm cách xếp khớp với tất cả các hình.\nBắt đầu từ những chỗ chắc chắn phải có khối.',
    ],
    'box': [
      'はこの なかの ぼうが、どの ほうこうから どう 見えるか かんがえよう。\n見る ほうこうが かわると、すうじの むきも かわるよ。\n1つの ほうこうずつ たしかめよう。',
      'Think about how the bars in the box look from each side.\nWhen the viewing direction changes, so does the direction of the digits.\nCheck one direction at a time.',
      'Hãy nghĩ xem các thanh trong hộp nhìn từ mỗi phía trông thế nào.\nĐổi hướng nhìn thì hướng của chữ số cũng đổi.\nKiểm tra từng hướng một.',
    ],
    'segbox': [
      '見る ほうこうを ひとつずつ たしかめよう。\nうしろから 見ると、ひだりと みぎが はんたいに なるよ。\nあたまの なかで はこを ぐるっと まわしてみよう。',
      'Check each viewing direction one by one.\nSeen from behind, left and right are swapped.\nTurn the box around in your head.',
      'Kiểm tra từng hướng nhìn một.\nNhìn từ phía sau thì trái và phải bị đảo ngược.\nHãy xoay chiếc hộp trong đầu.',
    ],
    'shadow': [
      'かげは、ひかりが あたる ほうこうの うらがわに できるよ。\nうえから・よこから 見た かたちを おもいうかべよう。\nかげの かたちに なる ものを、ひとつずつ ためしてみよう。',
      'A shadow forms on the opposite side of the light.\nImagine the shape seen from above and from the side.\nTest each object one by one.',
      'Bóng nằm ở phía đối diện với nguồn sáng.\nHãy tưởng tượng hình nhìn từ trên và từ bên cạnh.\nThử từng vật một.',
    ],
    'water': [
      'みずは いつも「たいら」に なるよ。\nいれものを かたむけたり、ま上から 見たり したら、どう 見えるかな？\nおもいうかべて、じゅんばんに ならべてみよう。',
      'Water always stays flat.\nHow would it look if the container were tilted or seen from straight above?\nPicture it, then put them in order.',
      'Nước luôn nằm phẳng.\nNếu nghiêng bình hoặc nhìn thẳng từ trên xuống thì trông thế nào?\nHãy hình dung rồi sắp xếp theo thứ tự.',
    ],
    'outline': [
      'おおきい ブロックから おいて いくと やりやすいよ。\nすみっこ（かど）から うめて いこう。\nはみだしたら、すこし もどって べつの おきかたを ためしてみよう。',
      'Place the big blocks first.\nFill in from the corners.\nIf something sticks out, step back and try another way.',
      'Đặt các khối lớn trước.\nLấp từ các góc.\nNếu bị thừa ra, lùi lại một bước và thử cách đặt khác.',
    ],
    'pyramid': [
      'したの 2つの かずを たすと、うえの かずに なるよ。\nわかって いる かずから、じゅんばんに うめて いこう。\nひとつ きまれば、つぎも きまるよ！',
      'Add the two numbers below to get the number above.\nFill in step by step from the numbers you know.\nOnce one is known, the next follows!',
      'Cộng hai số bên dưới để ra số ở trên.\nĐiền lần lượt từ những số đã biết.\nBiết được một ô thì ô tiếp theo cũng suy ra được!',
    ],
    'dotsquare': [
      'ましかくは、たて・よこだけじゃなくて「ななめ」にも あるよ。\nおおきさごとに、ばしょを かぞえて いこう。\nかぞえた ものは メモして、かさならないように しよう。',
      'Squares can also be tilted, not only straight.\nCount the places for each size.\nKeep notes so you do not count the same one twice.',
      'Hình vuông không chỉ thẳng mà còn có thể nghiêng.\nĐếm các vị trí theo từng kích thước.\nGhi chú lại để không đếm trùng.',
    ],
    'half': [
      'ぜんたいを 16こに わけて、ぬった ところが なんこぶんか かぞえよう。\nぬった ぶんが ちょうど はんぶん（8こぶん）なら ○だよ。\nななめの ところは「ふたつで 1こぶん」と かんがえよう。',
      'Split the whole into 16 parts and count the coloured parts.\nIf the coloured part is exactly half (8 parts), mark it ○.\nFor diagonal pieces, think of two halves as one part.',
      'Chia cả hình thành 16 phần và đếm phần được tô màu.\nNếu phần tô đúng bằng một nửa (8 phần) thì đánh ○.\nVới phần chéo, hai nửa ghép lại bằng một phần.',
    ],
    'calc': [
      'どんな けいさんか、もういちど たしかめよう。\nくらいを そろえて、いちのくらいから じゅんばんに けいさんしよう。\nできたら、ぎゃくの けいさんで たしかめてみよう。',
      'Check what kind of calculation it is.\nLine up the places and work from the ones place.\nCheck your result with the opposite operation.',
      'Hãy xem lại đây là phép tính gì.\nĐặt thẳng hàng các hàng và tính từ hàng đơn vị.\nTính xong thì kiểm tra lại bằng phép tính ngược.',
    ],
    'calendar': [
      'はじめの 日と おわりの 日を ふくめて かぞえるか、たしかめよう。\n1しゅうかんは 7日。カレンダーの よこの ならびを つかおう。\n「おわり − はじめ + 1」の けいさんも つかえるよ。',
      'Check whether the first and last days are both counted.\nOne week is 7 days; use the rows of the calendar.\nYou can also use 「last − first + 1」.',
      'Hãy kiểm tra xem có tính cả ngày đầu và ngày cuối không.\nMột tuần có 7 ngày; hãy dùng các hàng của lịch.\nCũng có thể dùng 「cuối − đầu + 1」.',
    ],
    'clock': [
      'みじかい はり（○じ）→ ながい はり（○ふん）の じゅんに よもう。\nながい はりが「12」を さしたら ちょうど、「6」なら 30ぷんだよ。\nみじかい はりが すうじの あいだに いたら、ながい はりは どこかな？',
      'Read the short hand (hour) first, then the long hand (minutes).\nLong hand on 「12」 means o\'clock; on 「6」 means 30 minutes.\nIf the short hand is between numbers, where must the long hand be?',
      'Đọc kim ngắn (giờ) trước, rồi kim dài (phút).\nKim dài chỉ 「12」 là giờ đúng; chỉ 「6」 là 30 phút.\nNếu kim ngắn nằm giữa hai số thì kim dài phải ở đâu?',
    ],
    'clockspan': [
      'はじまりの じこくと おわりの じこくを、よみとろう。\nちょうどの じこくまで あと なんぷんか、まず かぞえよう。\n「じかん」と「ふん」を わけて けいさんしよう。',
      'Read the start time and the end time.\nFirst count how many minutes until the next full hour.\nCalculate hours and minutes separately.',
      'Hãy đọc giờ bắt đầu và giờ kết thúc.\nTrước tiên đếm xem còn bao nhiêu phút nữa đến giờ tròn.\nTính riêng phần giờ và phần phút.',
    ],
    'flip': [
      'かがみは「ひだり」と「みぎ」が ぎゃくに なるよ。ころがす ときは 90ど ずつ まわるよ。\nまず 1つの かたちに ちゅうもくして、どこへ うつるか おいかけよう。\nゆびで なぞりながら かんがえても いいよ。',
      'A mirror swaps 「left」 and 「right」. Rolling turns the shape 90° each time.\nFocus on one shape and follow where it goes.\nYou can trace it with your finger.',
      'Gương đảo 「trái」 và 「phải」. Mỗi lần lăn hình xoay 90°.\nHãy tập trung vào một hình và theo dõi nó đi đâu.\nCó thể dùng ngón tay lần theo.',
    ],
    'fold': [
      'ひらく とき、おりめ（てんせん）を かがみに して おなじ かたちが はんたいがわに できるよ。\n1かいめは よこの てんせん、2かいめは たての てんせんを さかいに しよう。\nあなの かたちも ひっくりかえして かんがえよう。',
      'When you unfold, the same shape appears on the other side of the fold line like a mirror.\nFirst unfold: the horizontal line. Second unfold: the vertical line.\nFlip the shape of the holes too.',
      'Khi mở ra, hình xuất hiện đối xứng như trong gương ở phía bên kia nếp gấp.\nLần mở 1: đường ngang. Lần mở 2: đường dọc.\nHình lỗ cũng phải lật ngược lại.',
    ],
    'logic': [
      'もんだいを ゆっくり よんで、わかる ところから かんがえよう。\nえや ずに、じぶんで せんや きごうを かいて みよう。\n「ちがう もの」を ひとつずつ けして いくと、のこりが こたえだよ。',
      'Read slowly and start with what you know.\nDraw your own lines or marks on the picture.\nCross out what is wrong one by one; what is left is the answer.',
      'Đọc đề thật chậm và bắt đầu từ chỗ con biết.\nTự vẽ nét hoặc ký hiệu lên hình.\nLoại dần các đáp án sai, cái còn lại là đáp án.',
    ],
    'bun': [
      'ことばを ぜんぶ つかって、ぶんを つくるよ。\n「だれが」→「いつ・どこで」→「どうした」の じゅんに ならべよう。\nさいごに「。」を つけるのを わすれずに！',
      'Use all the words to make a sentence.\nOrder: 「who」→「when / where」→「what happened」.\nDo not forget 「。」 at the end!',
      'Dùng tất cả các từ để đặt câu.\nThứ tự: 「ai」→「khi nào / ở đâu」→「làm gì」.\nĐừng quên 「。」 ở cuối câu!',
    ],
    'narabe': [
      'ことばを ならべて、ぶんを つくるよ。\n「だれが」→「どうした」の じゅんに ならべよう。\nこえに だして よんで、おかしくないか たしかめよう。',
      'Put the words in order to make a sentence.\nOrder: 「who」→「what happened」.\nRead it aloud to check it sounds right.',
      'Sắp xếp các từ thành câu.\nThứ tự: 「ai」→「làm gì」.\nĐọc to lên để kiểm tra xem câu có ổn không.',
    ],
    'dokkai': [
      'もんだいの こたえが かいてある ところを、ぶんしょうの なかから さがそう。\nせんが ひいて ある ところの「まえ」と「あと」を よく よもう。\nこたえは ぶんしょうの なかに かいて あるよ！',
      'Find the place in the story where the answer is written.\nRead the parts 「before」 and 「after」 the underlined words.\nThe answer is in the story!',
      'Hãy tìm trong đoạn văn chỗ có câu trả lời.\nĐọc kỹ phần 「trước」 và 「sau」 chỗ gạch chân.\nĐáp án nằm ngay trong đoạn văn!',
    ],
    'kanji': [
      'かん字は、ぶぶん（へん・つくり）に わけて おもいだそう。\nよみは、ことばを こえに だして よんでみよう。\nおぼえている ことばの なかで つかって いなかったかな？',
      'Break each kanji into parts (radicals) to remember it.\nFor readings, say the word aloud.\nHave you seen this kanji in a word you know?',
      'Hãy tách chữ Hán thành các bộ phận để nhớ.\nVới cách đọc, hãy đọc to cả từ.\nCon có từng gặp chữ này trong từ nào đã biết không?',
    ],
    'hantai': [
      'いまの かん字と、はんたいの いみの かん字を かんがえよう。\nたとえば「上」の はんたいは「下」だよ。\nふたつ ならべて、ことばに なるか こえに だして たしかめよう。',
      'Think of the kanji with the opposite meaning.\nFor example, the opposite of 「上」 is 「下」.\nPut the two together and say it aloud to check.',
      'Hãy nghĩ chữ Hán có nghĩa trái ngược.\nVí dụ trái nghĩa của 「上」 là 「下」.\nGhép hai chữ lại và đọc to để kiểm tra.',
    ],
    'idiom': [
      'からだの ぶぶんが でてくる かんようくだよ。\nことばの いみを おもいだして、ぴったりの ぶぶんを かんがえよう。\nぶんに いれて、いみが つうじるか よみなおしてみよう。',
      'These idioms use a body part.\nRecall the meaning and think which part fits.\nPut it in the sentence and check that it makes sense.',
      'Đây là thành ngữ có bộ phận cơ thể.\nHãy nhớ nghĩa và nghĩ xem bộ phận nào hợp.\nĐặt vào câu và kiểm tra xem có nghĩa không.',
    ],
    'kakijun': [
      'かん字を かく じゅんばんの きまりを おもいだそう。\n「うえから した」「ひだりから みぎ」の じゅんだよ。\nゆびで くうちゅうに かいて たしかめてみよう。',
      'Remember the rules of stroke order.\nTop to bottom, left to right.\nTry writing it in the air with your finger.',
      'Hãy nhớ quy tắc thứ tự nét.\nTừ trên xuống dưới, từ trái sang phải.\nThử viết lên không trung bằng ngón tay.',
    ],
    'stroke': [
      'かん字を かく ときの うごきを おもいだそう。\n「うえから した」「ひだりから みぎ」の じゅんだよ。\nゆびで くうちゅうに かいて たしかめてみよう。',
      'Remember how the strokes move.\nTop to bottom, left to right.\nTry writing it in the air with your finger.',
      'Hãy nhớ cách các nét di chuyển.\nTừ trên xuống dưới, từ trái sang phải.\nThử viết lên không trung bằng ngón tay.',
    ],
    'ruigi': [
      'にた いみの ことばを 2つずつ えらぶよ。\nことばの いみを おもいうかべて、おなじ ばめんで つかえるか かんがえよう。\nわからない ことばは 📖 ボタンで いみを しらべよう！',
      'Choose two words with similar meanings.\nThink whether they can be used in the same situation.\nUse the 📖 button to check words you do not know!',
      'Chọn mỗi lần hai từ đồng nghĩa.\nHãy nghĩ xem hai từ có dùng được trong cùng tình huống không.\nDùng nút 📖 để tra nghĩa từ chưa biết!',
    ],
    'shiji': [
      '「これ・それ・あれ・どれ」は、さしている ものを あらわすよ。\nせんの ところに えらんだ ことばを いれて、ぶんを よんでみよう。\nいみが とおれば せいかい！',
      'Words like これ/それ/あれ point to something.\nPut your choice in place of the underlined word and read it.\nIf it makes sense, it is right!',
      'Các từ これ/それ/あれ chỉ vào một thứ nào đó.\nĐặt lựa chọn vào chỗ gạch chân rồi đọc lại.\nNếu câu có nghĩa là đúng!',
    ],
    'shugo': [
      'まず「じゅつご」（どうする・どんなだ・なんだ）に あたる ことばを さがそう。\nつぎに「だれが」「なにが」と きいて みよう。\nその こたえが「しゅご」だよ。',
      'First find the predicate (what someone does, what it is like, or what it is).\nThen ask 「who?」 or 「what?」.\nThat answer is the subject.',
      'Trước tiên tìm vị ngữ (làm gì / như thế nào / là cái gì).\nSau đó hỏi 「ai?」 hoặc 「cái gì?」.\nCâu trả lời chính là chủ ngữ.',
    ],
    'word': [
      'ぶんを ぜんぶ よんで、いみを かんがえよう。\nことばを あてはめて、こえに だして よんでみよう。\nいみが とおる ことばが こたえだよ。',
      'Read the whole sentence and think about its meaning.\nTry each word in the blank and read it aloud.\nThe word that makes sense is the answer.',
      'Đọc cả câu và nghĩ về ý nghĩa.\nThử từng từ vào chỗ trống và đọc to lên.\nTừ nào làm câu có nghĩa là đáp án.',
    ],
  };
}
