// 小1後期10 国語: どっかい「つりばしわたれ」(長崎源之助)
// しくみは 後期9の「こわれた1000の楽器」(book_dokkai.dart) と おなじ。
import 'book_dokkai.dart';

class BookDataTsuri {
  static const String id = 'S10K30';

  static final BookDokkai tsuribashi = BookDokkai(
    id: id,
    title: l3('どっかい「つりばしわたれ」', 'Reading: Cross the Suspension Bridge', 'Đọc hiểu: Qua cầu treo đi'),
    difficulty: 3,
    intro: l3(
      'おはなしを よんで、もんだいに こたえよう。かく かわりに、ことばを えらんだり ならべたり するよ。',
      'Read the story and answer the questions. Instead of writing, you choose and arrange words.',
      'Đọc truyện rồi trả lời câu hỏi. Thay vì viết, con sẽ chọn và sắp xếp các từ.',
    ),
    credit: '長崎源之助「つりばしわたれ」『国語教科書にでてくる物語 3年生・4年生』所収（ポプラ社）より\n※作問の都合上、一部表記を変えています。',
    paras: _paras,
    qs: _qs,
  );

  static const List<BookPara> _paras = [
    BookPara(
      [BookSeg('「やーい、もやしっ子。くやしかったら、つりばしわたって、かけてこい」山《やま》の子どもたちがはやしました。')],
      '"Hey, you weakling! If you\'re so upset, cross the suspension bridge and run back!" the mountain children jeered.',
      '"Này, đồ yếu ớt! Nếu tức thì qua cầu treo chạy về đi!" bọn trẻ miền núi chế giễu.',
    ),
    BookPara(
      [
        BookSeg('トッコは、きゅっと、くちびるをかみしめて、ゆれるつりばしをみました。ふじづるでできたはしの下には、たにがわがごうごうとしぶきをあげてながれています。はしはせまいくせに、ずいぶんながくて、ひとがあるくと、よくゆれます。おまけに、いまにもふじづるがきれそうなほど、ぎゅっ、ぎゅっと、きしむのです。',
            hl: 'lv5'),
        BookSeg('だから、さすがにまけずぎらいなトッコも、あしがすくんでしまいました。', hl: 'lv5'),
      ],
      'Tokko bit her lip tightly and looked at the swaying bridge. Under the bridge made of wisteria vines, a mountain stream flowed roaring and splashing. The bridge was narrow yet very long, and it swayed a lot when people walked. On top of that, it creaked "gyu, gyu" as if the vines might snap at any moment. So even stubborn Tokko\'s legs froze.',
      'Tokko mím chặt môi và nhìn cây cầu đung đưa. Dưới cây cầu làm bằng dây leo, dòng suối chảy ào ào bắn bọt trắng. Cầu thì hẹp mà lại rất dài, người đi lên là lắc mạnh. Hơn nữa nó kêu cọt kẹt như thể dây sắp đứt. Vì vậy, ngay cả Tokko ngang bướng cũng sợ đến líu chân.',
    ),
    BookPara(
      [BookSeg('「やーい、ゆうきがあったら、とっととわたれ」')],
      '"Hey, if you have courage, hurry up and cross!"',
      '"Này, nếu có dũng khí thì qua nhanh đi!"',
    ),
    BookPara(
      [BookSeg('トッコのいえは、東京《とうきょう》ですが、おかあさんがびょうきになったので、この山のおばあちゃんのいえにあずけられたのです。おばあちゃんは、トッコがさびしがるといけないとおもって、子どもたちを三にんもよんできました。サブと、タケシと、ミヨです。')],
      'Tokko\'s home was in Tokyo, but because her mother became ill, she was left with her grandmother in this mountain village. Grandma, worried Tokko would be lonely, brought three children: Sabu, Takeshi and Miyo.',
      'Nhà Tokko ở Tokyo, nhưng vì mẹ bị bệnh nên cô bé được gửi cho bà ở vùng núi này. Bà sợ Tokko buồn nên gọi ba đứa trẻ đến: Sabu, Takeshi và Miyo.',
    ),
    BookPara(
      [BookSeg('「トッコちゃんとあそんでやっておくれ。さあ、東京《とうきょう》のおかしをおたべ」そういって、サブたちのごきげんをとりむすんでくれたのです。', hl: 'q1')],
      '"Please play with Tokko. Now, have some Tokyo sweets." So Grandma tried to keep Sabu and the others in a good mood.',
      '"Hãy chơi với Tokko nhé. Nào, ăn bánh kẹo Tokyo đi." Bà nói vậy để làm các bạn vui lòng.',
    ),
    BookPara(
      [
        BookSeg('それなのに、トッコときたら、山の子たちによわみをみせたくないものだから、東京《とうきょう》のじまんばかりしてしまったのです。だから、', hl: 'q1,lv1'),
        BookSeg('サブたちがおこるのはあたりまえです。', mark: '①', hl: 'q1,lv1'),
        BookSeg('そのあげくが、「くやしかったら、つりばしわたれ」ということになったのです。', hl: 'lv1'),
      ],
      'And yet Tokko, not wanting to show weakness to the mountain children, did nothing but brag about Tokyo. So it was only natural that Sabu and the others got angry. In the end, it came to "If you\'re upset, cross the bridge."',
      'Vậy mà Tokko, vì không muốn tỏ ra yếu đuối trước bọn trẻ miền núi, nên chỉ toàn khoe về Tokyo. Vì thế, bọn Sabu tức giận là lẽ đương nhiên. Rốt cuộc thành ra "Nếu tức thì qua cầu đi".',
    ),
    BookPara(
      [BookSeg('「ふんだ。あんたたちなんかと、だれがあそんでやるもんか」')],
      '"Humph! Who would ever play with the likes of you!"',
      '"Hừ! Ai thèm chơi với mấy người chứ!"',
    ),
    BookPara(
      [BookSeg('トッコはべっかんこしてみせました。')],
      'Tokko stuck out her tongue at them.',
      'Tokko lè lưỡi trêu họ.',
    ),
    BookPara(
      [BookSeg('おばあちゃんは、はたけしごとをしたり、はたをおったりしなければなりません。だから、トッコとおままごとやおはじきばかりしてはいられないのです。')],
      'Grandma had to work in the fields and weave on the loom. So she could not spend all her time playing house or marbles with Tokko.',
      'Bà phải làm ruộng và dệt vải. Vì vậy bà không thể chỉ chơi đồ hàng hay bắn bi với Tokko mãi được.',
    ),
    BookPara(
      [BookSeg('くる日もくる日も、トッコはひとりであそびました。花をつんだり、ちょうちょをおいかけたり、ことりのすをのぞいたり……。はじめのうちはめずらしかったが、ひとりでは、なにをやってもおもしろくありません。', hl: 'q2')],
      'Day after day, Tokko played alone. She picked flowers, chased butterflies, peeked at birds\' nests... At first it was new and fun, but alone, nothing was interesting.',
      'Ngày này qua ngày khác, Tokko chơi một mình. Hái hoa, đuổi bướm, nhìn tổ chim... Lúc đầu thấy lạ, nhưng một mình thì làm gì cũng không vui.',
    ),
    BookPara(
      [BookSeg('(まま、いま、なにしてるかな。はやくびょうきがなおらないかな)', hl: 'q2')],
      '(Mama, what are you doing now? I wish you would get better soon.)',
      '(Mẹ ơi, bây giờ mẹ đang làm gì nhỉ. Mong mẹ mau khỏi bệnh.)',
    ),
    BookPara(
      [BookSeg('そうおもうと、きゅうにままがこいしくなりました。', hl: 'q2')],
      'Thinking that, she suddenly missed her mama.',
      'Nghĩ vậy, bỗng nhiên cô bé nhớ mẹ da diết.',
    ),
    BookPara(
      [BookSeg('「ままーっ」かさなりあったみどりの山《やま》にむかって、大きなこえでよびました。', mark: '②', hl: 'q2')],
      '"Mamaaa!" she called in a loud voice toward the overlapping green mountains.',
      '"Mẹ ơiii!" cô bé gọi thật to về phía những ngọn núi xanh chồng lên nhau.',
    ),
    BookPara(
      [BookSeg('すると、「ままーっ」「ままーっ」「ままーっ」と、大きく、小さく、こえがいくつもかえってきました。そして、また、もとのしずけさにもどりました。ただ、とおくのほうで、カッコウのなくのがきこえました。', hl: 'lv2')],
      'Then "Mamaaa!" "Mamaaa!" "Mamaaa!" — many voices came back, loud and soft. Then the quiet returned. Only, far away, a cuckoo could be heard.',
      'Rồi "Mẹ ơiii!" "Mẹ ơiii!" "Mẹ ơiii!" nhiều giọng vọng lại, lúc to lúc nhỏ. Sau đó yên tĩnh trở lại. Chỉ có tiếng chim cu gáy từ xa.',
    ),
    BookPara(
      [BookSeg('「だれかあたしのこえをまねしてる」', hl: 'lv2')],
      '"Somebody is copying my voice!"',
      '"Ai đó đang bắt chước giọng của mình!"',
    ),
    BookPara(
      [BookSeg('トッコは、おもしろくなって、なんどもなんどもよんでみました。そのたびに、じぶんそっくりのこえがかえってきました。トッコは、うれしくなって、はたをおっているおばあちゃんのところへ、とんでいきました。', hl: 'lv2')],
      'Tokko found it fun and called again and again. Each time, a voice exactly like hers came back. Happy, Tokko ran to Grandma, who was weaving.',
      'Tokko thấy thú vị nên gọi hết lần này đến lần khác. Mỗi lần, giọng y hệt mình lại vọng về. Vui quá, Tokko chạy đến chỗ bà đang dệt vải.',
    ),
    BookPara(
      [BookSeg('「あれはやまびこっていうんだよ」と、おばあちゃんが、おしえてくれました。')],
      '"That is called a yamabiko (echo)," Grandma taught her.',
      '"Cái đó gọi là yamabiko (tiếng vọng)," bà dạy cho cô bé.',
    ),
    BookPara(
      [BookSeg('そこで、トッコは、山《やま》にむかってよびかけました。')],
      'So Tokko called out toward the mountain.',
      'Thế là Tokko gọi to về phía núi.',
    ),
    BookPara(
      [BookSeg('「おーい、やまびこーっ」')],
      '"Hey, yamabikooo!"',
      '"Này, yamabikooo!"',
    ),
    BookPara(
      [BookSeg('すると「おーい、やまびこーっ」というこえが、いくつもいくつもかえってきました。それがだんだん大きくなってきたかとおもうと、とつぜん、さっと、めのまえをカッコウがよこぎりました。トッコはびっくりして、おもわずめをつむりました。')],
      'Then "Hey, yamabikooo!" came back many, many times. Just when it seemed to be growing louder, suddenly a cuckoo flashed across in front of her eyes. Tokko was startled and shut her eyes.',
      'Rồi "Này, yamabikooo!" vọng lại nhiều lần. Tưởng nó to dần thì bỗng một con chim cu vụt bay ngang trước mặt. Tokko giật mình nhắm mắt lại.',
    ),
    BookPara(
      [BookSeg('そして、こわごわめをあけると、そばに、カスリのきものをきたおとこの子がたっていたのです。', hl: 'lv3')],
      'Then, when she timidly opened her eyes, a boy in a kasuri kimono was standing beside her.',
      'Rồi khi rụt rè mở mắt ra, bên cạnh có một cậu bé mặc áo kimono vải kasuri đang đứng.',
    ),
    BookPara(
      [BookSeg('「あら、あんた、いつきたの？」と、トッコがきくと、おとこの子は、「あら、あんた、いつきたの？」といって、にっこりしました。', hl: 'q3,lv3')],
      '"Oh, when did you come?" asked Tokko. The boy said, "Oh, when did you come?" and smiled.',
      '"Ơ, cậu đến từ khi nào vậy?" Tokko hỏi. Cậu bé nói lại "Ơ, cậu đến từ khi nào vậy?" rồi mỉm cười.',
    ),
    BookPara(
      [BookSeg('「おかしな子ね」', hl: 'q3,lv3')],
      '"What a strange kid."',
      '"Đứa trẻ lạ thật."',
    ),
    BookPara(
      [BookSeg('「おかしな子ね」', hl: 'q3,lv3')],
      '"What a strange kid."',
      '"Đứa trẻ lạ thật."',
    ),
    BookPara(
      [BookSeg('「こらっ、まねするな」', hl: 'q3,lv3')],
      '"Hey, stop copying me!"',
      '"Này, đừng có bắt chước!"',
    ),
    BookPara(
      [BookSeg('トッコが手をふりあげると、おとこの子は、「こらっ、まねするな」といって、にげました。', hl: 'q3,lv3')],
      'When Tokko raised her hand, the boy said "Hey, stop copying me!" and ran away.',
      'Khi Tokko giơ tay lên, cậu bé nói "Này, đừng có bắt chước!" rồi chạy đi.',
    ),
    BookPara(
      [BookSeg('「まねすると、ぶつわよ」', hl: 'q3,lv3')],
      '"If you copy me, I\'ll hit you!"',
      '"Còn bắt chước nữa là mình đánh đấy!"',
    ),
    BookPara(
      [BookSeg('「', hl: 'q3'), BookSeg('□□□□', mark: '③', hl: 'q3'), BookSeg('」', hl: 'q3')],
      '"____" (Question 3 is about this blank.)',
      '"____" (Câu hỏi 3 hỏi về chỗ trống này.)',
    ),
    BookPara(
      [BookSeg('おとこの子は、わらいながら、つりばしをとんとんかけていきました。', hl: 'q3')],
      'Laughing, the boy ran across the suspension bridge, tap-tap-tap.',
      'Cậu bé vừa cười vừa chạy lộp cộp qua cầu treo.',
    ),
    BookPara(
      [BookSeg('トッコもしらないうちにつりばしをとんとんわたっていました。つりばしは、ゆれましたが、トッコは、もうこわいとおもいませんでした。', hl: 'lv5')],
      'Before she knew it, Tokko was crossing the bridge too, tap-tap-tap. The bridge swayed, but Tokko no longer felt scared.',
      'Không biết từ lúc nào, Tokko cũng đã chạy lộp cộp qua cầu. Cầu rung lắc nhưng Tokko không còn sợ nữa.',
    ),
    BookPara(
      [BookSeg('つりばしをわたりおえると、おとこの子は、はやしのなかへかけこんでいきました。トッコもいそいでおいかけました。でも、もう、おとこの子のすがたはみあたりませんでした。', hl: 'lv3')],
      'After crossing the bridge, the boy dashed into the woods. Tokko hurried after him. But the boy was nowhere to be seen.',
      'Qua cầu xong, cậu bé chạy vào trong rừng. Tokko vội đuổi theo. Nhưng cậu bé đã biến mất.',
    ),
    BookPara(
      [BookSeg('シラカバのこずえが、さやさやなり、ホウの木のひろいはをとおしてくるひのひかりがトッコのかおをみどりいろにそめました。')],
      'The tips of the birch trees rustled, and sunlight coming through the broad leaves of the magnolia tinted Tokko\'s face green.',
      'Ngọn cây bạch dương xào xạc, ánh nắng xuyên qua những chiếc lá to của cây hậu phác nhuộm xanh khuôn mặt Tokko.',
    ),
    BookPara(
      [BookSeg('「おーい、どこにいるのーっ」と、トッコは、よびました。', hl: 'lv3')],
      '"Heeey, where are you?" Tokko called.',
      '"Này, cậu ở đâu vậy?" Tokko gọi.',
    ),
    BookPara(
      [BookSeg('すると、はやしのおくから、「おーい、どこにいるのーっ」というこえが、きこえてきました。', hl: 'lv3')],
      'Then from deep in the woods came the voice, "Heeey, where are you?"',
      'Rồi từ sâu trong rừng vọng lại "Này, cậu ở đâu vậy?".',
    ),
    BookPara(
      [BookSeg('そして、ばたばたというとりのとびたつおとがしました。')],
      'And then came the flapping sound of a bird taking off.',
      'Rồi có tiếng chim vỗ cánh bay lên.',
    ),
    BookPara(
      [BookSeg('「なんだおめえか」山《やま》ツツジのしげみのうしろから、サブがひょっこりかおをだしました。ミヨとタケシもでてきました。')],
      '"Oh, it\'s you." Sabu popped his face out from behind the mountain azalea bushes. Miyo and Takeshi came out too.',
      '"Ồ, hóa ra là cậu." Sabu thò mặt ra từ sau bụi hoa đỗ quyên núi. Miyo và Takeshi cũng bước ra.',
    ),
    BookPara(
      [BookSeg('「いま、おとこの子をみなかった？」')],
      '"Did you just see a boy?"',
      '"Các cậu có thấy một cậu bé không?"',
    ),
    BookPara(
      [BookSeg('「いんや、どんな子だい」')],
      '"Nope. What kind of boy?"',
      '"Không. Cậu bé thế nào?"',
    ),
    BookPara(
      [BookSeg('「きものをきた子」')],
      '"A boy in a kimono."',
      '"Cậu bé mặc kimono."',
    ),
    BookPara(
      [BookSeg('「いまどききものをきてるやつなんかいるもんか。ゆめみてたんとちがうか」と、サブがいいました。', hl: 'lv3')],
      '"Who wears a kimono these days? Weren\'t you dreaming?" said Sabu.',
      '"Thời nay ai mà mặc kimono chứ. Cậu nằm mơ thì có?" Sabu nói.',
    ),
    BookPara(
      [BookSeg('「おめえ、つりばしわたれたから、いっしょにあそんでやるよ」あはははと、山の子たちは、わらいました。', hl: 'q4,lv5')],
      '"Since you crossed the bridge, we\'ll play with you." Ha ha ha, the mountain children laughed.',
      '"Cậu qua được cầu rồi nên bọn tớ sẽ chơi với cậu." Ha ha ha, bọn trẻ miền núi cười.',
    ),
    BookPara(
      [
        BookSeg('それからです、', hl: 'q4,lv5'),
        BookSeg('トッコが山《やま》のくらしがたのしくなったのは。', mark: '④', hl: 'q4,lv5'),
        BookSeg('でも、トッコは、もう一ど、きものをきたおとこの子とあそびたいとおもいました。ところが、いくらよんでもとおくのほうでまねをするだけで', hl: 'q5,lv3'),
        BookSeg('あの子はもう、すがたをみせませんでした。', mark: '⑤', hl: 'q5,lv3'),
      ],
      'It was from then on that Tokko began to enjoy life in the mountains. But Tokko wanted to play with the boy in the kimono once more. However, no matter how much she called, he only copied her from far away, and that boy never showed himself again.',
      'Từ đó, Tokko bắt đầu thấy cuộc sống ở vùng núi thật vui. Nhưng Tokko muốn chơi với cậu bé mặc kimono thêm một lần nữa. Thế nhưng dù gọi bao nhiêu lần, chỉ có tiếng bắt chước từ xa vọng lại, cậu bé ấy không bao giờ hiện ra nữa.',
    ),
  ];

  static final List<BookQ> _qs = [
    // ---------- 問1 ----------
    BookQ(
      id: 'q1',
      label: '問1',
      kind: 'arrange',
      prompt: l3(
        '――せん①「サブたちがおこるのはあたりまえです」とありますが、なぜトッコは サブたちを おこらせて しまったのですか。ことばの かけらを ならべて こたえましょう。',
        'Line ① says "It was only natural that Sabu and the others got angry." Why did Tokko make Sabu and the others angry? Arrange the word pieces to answer.',
        'Gạch chân ① nói "bọn Sabu tức giận là lẽ đương nhiên". Vì sao Tokko lại làm họ tức giận? Hãy sắp xếp các mảnh câu để trả lời.',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。トッコは 山の子たちに「よわみ」を みせたく なかったね。\nそれで、なにを して しまったのかな？ 「東京の…ばかり」と かいて あるよ。\nかけらは、①「どんな きもちで」→ ②「なにを したか」の じゅんに ならべよう。\nおはなしに かいて ない かけらは つかわないよ。',
        'Look at the highlighted part. Tokko did not want to show "weakness" to the mountain children.\nSo what did she end up doing? It says "only Tokyo..."\nArrange: ① with what feeling → ② what she did.\nDo not use pieces that are not in the story.',
        'Hãy xem phần được tô sáng. Tokko không muốn tỏ ra "yếu đuối" trước bọn trẻ miền núi.\nVì thế cô bé đã làm gì? Truyện viết "toàn khoe về Tokyo".\nSắp theo thứ tự: ① với tâm trạng nào → ② đã làm gì.\nĐừng dùng mảnh không có trong truyện.',
      ),
      hl: 'q1',
      opts: const [
        BookOpt('a', '山の子たちに よわみを みせたく なくて', 'not wanting to show weakness to the mountain children',
            'vì không muốn tỏ ra yếu đuối trước bọn trẻ miền núi'),
        BookOpt('b', '東京の じまんばかり して しまったから。', 'because she kept bragging about Tokyo.',
            'vì cô bé chỉ toàn khoe về Tokyo.'),
        BookOpt('c', 'おかしを ひとりじめ したから。', 'because she kept all the sweets for herself.', 'vì giữ hết bánh kẹo cho mình.'),
        BookOpt('d', 'つりばしを わたれなかったから。', 'because she could not cross the bridge.', 'vì không qua được cầu.'),
        BookOpt('e', 'サブたちを たたいて しまったから。', 'because she hit Sabu and the others.', 'vì đã đánh bọn Sabu.'),
      ],
      order: const ['a', 'b'],
      alsoOk: const [
        ['b'],
      ],
    ),
    // ---------- (問1) ----------
    BookQ(
      id: 'lv1',
      label: 'レベルアップ(問1)',
      kind: 'build',
      optional: true,
      prompt: l3(
        '――せん①「サブたちがおこるのはあたりまえです」とありますが、なぜトッコは サブたちを おこらせて しまったのですか。（レベルアップ: 3つの わくを つないで、もっと くわしく こたえよう）',
        'Line ① says "It was only natural that Sabu and the others got angry." Why did Tokko make them angry? (Level up: connect the three frames and answer in more detail)',
        'Gạch chân ① nói "bọn Sabu tức giận là lẽ đương nhiên". Vì sao Tokko làm họ tức giận? (Level up: nối 3 khung lại và trả lời chi tiết hơn)',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。ながい こたえは、できごとを じゅんばんに つなぐと つくれるよ。\n① トッコは どんな きもちだったかな？\n② その きもちから、なにを して しまったかな？\n③ その けっか、サブたちは どう なったかな？\n1つずつ えらんで、つなげよう。',
        'Look at the highlighted part. A long answer links events in order.\n① How did Tokko feel?\n② Because of that, what did she do?\n③ As a result, what happened with Sabu and the others?\nChoose one from each frame and connect them.',
        'Hãy xem phần được tô sáng. Câu trả lời dài là nối các sự việc theo thứ tự.\n① Tokko có tâm trạng thế nào?\n② Từ tâm trạng đó, cô bé đã làm gì?\n③ Kết quả, bọn Sabu ra sao?\nChọn mỗi khung một cụm rồi nối lại.',
      ),
      hl: 'q1',
      maxPick: 1,
      frames: [
        BookFrame(l3('① トッコの きもち', '① Tokko\'s feelings', '① Tâm trạng của Tokko'), const [
          BookOpt('lv111', 'トッコは、山の子たちに よわみを みせたく なくて、', 'Tokko did not want to show weakness to the mountain children,', 'Tokko không muốn tỏ ra yếu đuối trước bọn trẻ miền núi,', ok: true),
          BookOpt('lv112', 'まけずぎらいな トッコは、さびしい きもちを かくそうと して、', 'stubborn Tokko tried to hide her loneliness,', 'Tokko ngang bướng cố giấu nỗi cô đơn,', ok: true),
          BookOpt('lv113', 'トッコは、山の子たちに まけたく なくて、', 'Tokko did not want to lose to the mountain children,', 'Tokko không muốn thua bọn trẻ miền núi,', ok: true),
          BookOpt('lv114', 'トッコは、サブたちに おこって ほしくて、', 'Tokko wanted Sabu and the others to get angry,', 'Tokko muốn bọn Sabu tức giận,'),
          BookOpt('lv115', 'トッコは、東京が きらいで、', 'Tokko disliked Tokyo,', 'Tokko ghét Tokyo,'),
          BookOpt('lv116', 'トッコは、おかしを ひとりじめ したくて、', 'Tokko wanted all the sweets for herself,', 'Tokko muốn giữ hết bánh kẹo,'),
        ]),
        BookFrame(l3('② して しまった こと', '② What she ended up doing', '② Điều cô bé đã làm'), const [
          BookOpt('lv121', '東京の じまんばかり して しまい、', 'ended up only bragging about Tokyo,', 'rốt cuộc chỉ toàn khoe về Tokyo,', ok: true),
          BookOpt('lv122', 'ずっと 東京の ことばかり じまんして、', 'kept bragging about nothing but Tokyo,', 'cứ mãi chỉ khoe về Tokyo,', ok: true),
          BookOpt('lv123', 'おばあちゃんが くれた おかしの ことより、東京の じまんを つづけ、', 'kept bragging about Tokyo again and again,', 'cứ tiếp tục khoe về Tokyo,', ok: true),
          BookOpt('lv124', 'つりばしの ことを わらって しまい、', 'ended up laughing at the bridge,', 'lại đi cười cây cầu treo,'),
          BookOpt('lv125', 'サブたちの おかしを たべて しまい、', 'ended up eating Sabu\'s sweets,', 'lại đi ăn bánh của bọn Sabu,'),
          BookOpt('lv126', 'おばあちゃんの いう ことを きかず、', 'did not listen to Grandma,', 'không nghe lời bà,'),
        ]),
        BookFrame(l3('③ その けっか', '③ The result', '③ Kết quả'), const [
          BookOpt('lv131', 'サブたちが おこって しまったから。', 'so Sabu and the others got angry.', 'nên bọn Sabu đã tức giận.', ok: true),
          BookOpt('lv132', 'サブたちが おこり、「つりばしわたれ」と いう ことに なったから。', 'so Sabu and the others got angry and it came to "cross the bridge".', 'nên bọn Sabu tức giận và thành ra "qua cầu đi".', ok: true),
          BookOpt('lv133', 'サブたちと なかよく なれなかったから。', 'so she could not become friends with Sabu and the others.', 'nên không thể thân với bọn Sabu.', ok: true),
          BookOpt('lv134', 'サブたちが とても よろこんだから。', 'so Sabu and the others were delighted.', 'nên bọn Sabu rất vui.'),
          BookOpt('lv135', 'おばあちゃんが おこったから。', 'so Grandma got angry.', 'nên bà tức giận.'),
          BookOpt('lv136', 'つりばしが こわれて しまったから。', 'so the bridge broke.', 'nên cây cầu bị đứt.'),
        ]),
      ],
    ),
    // ---------- 問2 ----------
    BookQ(
      id: 'q2',
      label: '問2',
      kind: 'feel',
      prompt: l3(
        '――せん②「『ままーっ』かさなりあったみどりの山《やま》にむかって、大きなこえでよびました」とありますが、このときのトッコは どんな 気《き》もちですか。',
        'Line ② says "\'Mamaaa!\' she called in a loud voice toward the overlapping green mountains." How does Tokko feel at this time?',
        'Gạch chân ② nói "\'Mẹ ơiii!\' cô bé gọi thật to về phía những ngọn núi xanh chồng lên nhau". Lúc này Tokko có cảm xúc thế nào?',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。トッコは ひとりで あそんで いたね。「ひとりでは、なにを やっても おもしろく ありません」と かいて あるよ。\nそう おもうと、「きゅうに ままが どうなった」のかな？\nきもちの ことばと、その りゆうを えらぼう。',
        'Look at the highlighted part. Tokko was playing alone. It says "alone, nothing she did was interesting."\nThinking that, how did she suddenly feel about her mama?\nChoose the feeling word and the reason.',
        'Hãy xem phần được tô sáng. Tokko chơi một mình. Truyện viết "một mình thì làm gì cũng không vui".\nNghĩ vậy, bỗng nhiên cô bé thấy mẹ thế nào?\nHãy chọn từ chỉ cảm xúc và lý do.',
      ),
      hl: 'q2',
      labelA: l3('① どんな 気もち？', '① What feeling?', '① Cảm xúc gì?'),
      labelB: l3('② どうして？ (りゆう)', '② Why? (reason)', '② Vì sao? (lý do)'),
      opts: const [
        BookOpt('a', 'さびしい', 'lonely', 'cô đơn', ok: true),
        BookOpt('b', 'ままが こいしい', 'missing mama', 'nhớ mẹ', ok: true),
        BookOpt('c', 'うれしい', 'happy', 'vui'),
        BookOpt('d', 'おこっている', 'angry', 'tức giận'),
        BookOpt('e', 'たのしい', 'having fun', 'vui chơi'),
      ],
      opts2: const [
        BookOpt('r1', 'ままに 会いたく なって', 'because she wanted to see mama', 'vì muốn gặp mẹ', ok: true),
        BookOpt('r2', 'ひとりでは なにを やっても おもしろく なくて', 'because nothing was fun alone', 'vì một mình làm gì cũng không vui', ok: true),
        BookOpt('r3', 'サブたちに おかしを もらって', 'because Sabu and the others gave her sweets', 'vì được bọn Sabu cho bánh kẹo'),
        BookOpt('r4', 'つりばしが こわくて', 'because she was scared of the bridge', 'vì sợ cây cầu treo'),
        BookOpt('r5', 'カッコウの なくのを きいて', 'because she heard a cuckoo', 'vì nghe chim cu gáy'),
      ],
    ),
    // ---------- (問2) ----------
    BookQ(
      id: 'lv2',
      label: 'レベルアップ(問2)',
      kind: 'build',
      optional: true,
      prompt: l3(
        '――せん②「『ままーっ』かさなりあったみどりの山《やま》にむかって、大きなこえでよびました」とありますが、このときのトッコは どんな 気《き》もちですか。（レベルアップ: 3つの わくを つないで、もっと くわしく こたえよう）',
        'Line ② says "\'Mamaaa!\' she called in a loud voice toward the overlapping green mountains." How does Tokko feel at this time? (Level up: connect the three frames and answer in more detail)',
        'Gạch chân ② nói "\'Mẹ ơiii!\' cô bé gọi thật to về phía những ngọn núi xanh chồng lên nhau". Lúc này Tokko có cảm xúc thế nào? (Level up: nối 3 khung lại và trả lời chi tiết hơn)',
      ),
      hint: l3(
        'ひかって いる ところの すこし 前から 読もう。\n① トッコは どんな ようすだったかな？\n② そう おもうと、ままが どうなったかな？\n③ それで どんな きもちで よんだのかな？\n1つずつ えらんで、つなげよう。',
        'Read from a little before the highlighted part.\n① What was Tokko\'s situation?\n② Thinking that, how did she feel about mama?\n③ So with what feeling did she call?\nChoose one from each frame and connect them.',
        'Hãy đọc từ trước phần được tô sáng một chút.\n① Tokko ở trong hoàn cảnh nào?\n② Nghĩ vậy, cô bé thấy mẹ thế nào?\n③ Vì thế cô bé gọi với cảm xúc gì?\nChọn mỗi khung một cụm rồi nối lại.',
      ),
      hl: 'q2',
      maxPick: 1,
      frames: [
        BookFrame(l3('① ようす', '① Her situation', '① Hoàn cảnh'), const [
          BookOpt('lv211', 'ひとりで あそんで いても、なにを やっても おもしろく なくて、', 'playing alone, nothing she did was fun,', 'chơi một mình, làm gì cũng không vui,', ok: true),
          BookOpt('lv212', 'おかあさんが びょうきで、東京に かえれなくて、', 'her mother was ill and she could not go back to Tokyo,', 'mẹ bị bệnh nên không thể về Tokyo,', ok: true),
          BookOpt('lv213', 'おばあちゃんが はたけしごとで いそがしく、あそんで もらえなくて、', 'Grandma was busy with farm work and could not play with her,', 'bà bận làm ruộng nên không chơi cùng được,', ok: true),
          BookOpt('lv214', 'サブたちと たのしく あそんで いて、', 'she was having fun playing with Sabu and the others,', 'đang chơi vui với bọn Sabu,'),
          BookOpt('lv215', 'おかあさんと いっしょに くらして いて、', 'she was living together with her mother,', 'đang sống cùng mẹ,'),
          BookOpt('lv216', 'つりばしを わたれて うれしくて、', 'she had crossed the bridge and was happy,', 'đã qua được cầu và rất vui,'),
        ]),
        BookFrame(l3('② ままの ことを', '② About mama', '② Về mẹ'), const [
          BookOpt('lv221', 'ままの ことを おもいだして、きゅうに ままが こいしく なり、', 'she thought of mama and suddenly missed her,', 'nghĩ đến mẹ và bỗng nhớ mẹ,', ok: true),
          BookOpt('lv222', 'はやく びょうきが なおって ほしいと おもい、', 'she wished mama would get well soon,', 'mong mẹ mau khỏi bệnh,', ok: true),
          BookOpt('lv223', 'ままに 会いたい きもちが つよく なり、', 'her wish to see mama grew strong,', 'ước muốn gặp mẹ ngày càng mạnh,', ok: true),
          BookOpt('lv224', 'ままに おこられると おもい、', 'she thought mama would scold her,', 'nghĩ rằng mẹ sẽ mắng,'),
          BookOpt('lv225', 'ままの ことを わすれて しまい、', 'she forgot about mama,', 'quên mất mẹ,'),
          BookOpt('lv226', 'ままが もうすぐ むかえに くると しって、', 'she knew mama was coming to pick her up soon,', 'biết mẹ sắp đến đón,'),
        ]),
        BookFrame(l3('③ きもちと こうどう', '③ Feeling and action', '③ Cảm xúc và hành động'), const [
          BookOpt('lv231', 'さびしい 気もちで、大きな こえで「ままーっ」と よんだ。', 'and with a lonely feeling she called "Mamaaa!" in a loud voice.', 'và với tâm trạng cô đơn, cô bé gọi to "Mẹ ơiii!".', ok: true),
          BookOpt('lv232', 'ままに 会いたくて、山に むかって 大きな こえで よんだ。', 'and wanting to see mama, she called out toward the mountains.', 'và vì muốn gặp mẹ, cô bé gọi to về phía núi.', ok: true),
          BookOpt('lv233', 'さびしくて ままが こいしくて、こえを あげて よんだ。', 'and, lonely and missing mama, she raised her voice and called.', 'và vì cô đơn, nhớ mẹ, cô bé cất tiếng gọi.', ok: true),
          BookOpt('lv234', 'うれしくて、ままを よんだ。', 'and happily she called mama.', 'và vì vui, cô bé gọi mẹ.'),
          BookOpt('lv235', 'こわくて、にげだした。', 'and in fear she ran away.', 'và vì sợ, cô bé bỏ chạy.'),
          BookOpt('lv236', 'おこって、山に いしを なげた。', 'and angrily she threw a stone at the mountain.', 'và vì giận, cô bé ném đá vào núi.'),
        ]),
      ],
    ),
    // ---------- 問3 ----------
    BookQ(
      id: 'q3',
      label: '問3',
      kind: 'choice',
      prompt: l3(
        '□③に 入る 文を、文しょうの 中から かきぬきましょう。(ならんで いる 文から えらぼう)',
        'Find the sentence that fits in the blank ③ from the story. (Choose from the sentences listed.)',
        'Hãy tìm trong bài câu điền vào chỗ trống ③. (Chọn trong các câu được liệt kê.)',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。おとこの子は、トッコの いった ことを そのまま まねして いたね。\n「あら、あんた、いつきたの？」にも「おかしな子ね」にも「こらっ、まねするな」にも まねして いたよ。\n□③の すぐ まえで、トッコは なんと いったかな？ おとこの子は それを まねするよ。',
        'Look at the highlighted part. The boy copied exactly what Tokko said.\nHe copied "Oh, when did you come?", "What a strange kid" and "Hey, stop copying me!"\nWhat did Tokko say right before the blank ③? The boy copies that.',
        'Hãy xem phần được tô sáng. Cậu bé bắt chước y nguyên lời Tokko nói.\nCậu bắt chước cả "Ơ, cậu đến từ khi nào vậy?", "Đứa trẻ lạ thật" và "Này, đừng có bắt chước!".\nNgay trước chỗ trống ③, Tokko đã nói gì? Cậu bé sẽ lặp lại câu đó.',
      ),
      hl: 'q3',
      opts: const [
        BookOpt('a', '「まねすると、ぶつわよ」', '"If you copy me, I\'ll hit you!"', '"Còn bắt chước nữa là mình đánh đấy!"', ok: true),
        BookOpt('b', '「おかしな子ね」', '"What a strange kid."', '"Đứa trẻ lạ thật."'),
        BookOpt('c', '「こらっ、まねするな」', '"Hey, stop copying me!"', '"Này, đừng có bắt chước!"'),
        BookOpt('d', '「あら、あんた、いつきたの？」', '"Oh, when did you come?"', '"Ơ, cậu đến từ khi nào vậy?"'),
        BookOpt('e', '「おーい、やまびこーっ」', '"Hey, yamabikooo!"', '"Này, yamabikooo!"'),
      ],
    ),
    // ---------- (問3) ----------
    BookQ(
      id: 'lv3',
      label: 'レベルアップ(問3)',
      kind: 'build',
      optional: true,
      prompt: l3(
        'おとこの子の 正《しょう》たいは なんだろう……？ 3つの わくを つないで、もっと くわしく こたえよう。',
        'Who (or what) was the boy really...? Connect the three frames and answer in more detail.',
        'Cậu bé thật ra là ai (là gì)...? Hãy nối 3 khung lại và trả lời chi tiết hơn.',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。おとこの子は トッコの ことばを まねして いたね。\n① 正たいは なに？ おばあちゃんが おしえて くれた ことばが ヒントだよ。\n② どんな ようすから そう おもう？\n③ ほかに どんな ことから そう おもう？\n1つずつ えらんで、つなげよう。',
        'Look at the highlighted part. The boy copied Tokko\'s words.\n① What was he? Grandma\'s lesson is a hint.\n② From what behavior do you think so?\n③ From what else do you think so?\nChoose one from each frame and connect them.',
        'Hãy xem phần được tô sáng. Cậu bé đã bắt chước lời Tokko.\n① Thật ra là gì? Điều bà dạy là gợi ý.\n② Con nghĩ vậy từ hành động nào?\n③ Còn từ điều gì nữa?\nChọn mỗi khung một cụm rồi nối lại.',
      ),
      hl: 'q3,lv3',
      maxPick: 1,
      frames: [
        BookFrame(l3('① 正たいは？', '① What was he?', '① Thật ra là gì?'), const [
          BookOpt('lv311', 'おとこの子の 正たいは、やまびこで、', 'The boy was really the yamabiko (echo),', 'Cậu bé thật ra là yamabiko (tiếng vọng),', ok: true),
          BookOpt('lv312', 'おとこの子は、やまびこが すがたを かえた ものだと おもう。そう おもうのは、', 'I think the boy was the echo taking human form. I think so because', 'Con nghĩ cậu bé là tiếng vọng hóa thành hình người. Vì', ok: true),
          BookOpt('lv313', 'おとこの子は、山に すむ やまびこの ふしぎな 子で、', 'the boy was a mysterious child, the echo of the mountain,', 'cậu bé là đứa trẻ kỳ lạ, là tiếng vọng của núi,', ok: true),
          BookOpt('lv314', 'おとこの子は、サブの おとうとで、', 'the boy was Sabu\'s little brother,', 'cậu bé là em trai của Sabu,'),
          BookOpt('lv315', 'おとこの子は、となりの むらの 子で、', 'the boy was a child from the next village,', 'cậu bé là đứa trẻ ở làng bên,'),
          BookOpt('lv316', 'おとこの子は、おばあちゃんの ともだちで、', 'the boy was a friend of Grandma,', 'cậu bé là bạn của bà,'),
        ]),
        BookFrame(l3('② ようすから', '② From his behavior', '② Từ hành động'), const [
          BookOpt('lv321', 'トッコの いった ことを、そのまま まねして いたし、', 'he copied exactly what Tokko said,', 'cậu bé bắt chước y nguyên lời Tokko,', ok: true),
          BookOpt('lv322', 'トッコが よぶと、おなじ ことばが かえって きて、', 'when Tokko called, the same words came back,', 'khi Tokko gọi thì chính những lời đó vọng lại,', ok: true),
          BookOpt('lv323', '「あら、あんた、いつきたの？」まで おなじ ことを いい、', 'he even said the same "Oh, when did you come?",', 'cậu còn nói y chang "Ơ, cậu đến từ khi nào vậy?",', ok: true),
          BookOpt('lv324', 'トッコと いっしょに つりばしを わたれなかったし、', 'he could not cross the bridge together with Tokko,', 'cậu không thể cùng Tokko qua cầu,'),
          BookOpt('lv325', 'トッコに おかしを くれたし、', 'he gave Tokko sweets,', 'cậu cho Tokko bánh kẹo,'),
          BookOpt('lv326', 'トッコと おなじ 学校に かよって いたし、', 'he went to the same school as Tokko,', 'cậu học cùng trường với Tokko,'),
        ]),
        BookFrame(l3('③ ほかの ことから', '③ From other things', '③ Từ những điều khác'), const [
          BookOpt('lv331', 'いくら よんでも、とおくの ほうで まねを するだけで、すがたを みせなかったから。', 'and however much she called, he only copied from far away and never showed himself.', 'và dù gọi thế nào cũng chỉ có tiếng bắt chước từ xa, cậu không hiện ra nữa.', ok: true),
          BookOpt('lv332', 'いまどき きものを きた 子は いないと、サブたちに いわれたから。', 'and Sabu said no one wears a kimono these days.', 'và Sabu nói thời nay không ai mặc kimono.', ok: true),
          BookOpt('lv333', 'サブたちは、おとこの子を 見て いないと いったから。', 'and Sabu and the others said they had not seen any boy.', 'và bọn Sabu nói không thấy cậu bé nào cả.', ok: true),
          BookOpt('lv334', 'いつも トッコの そばに いて、いっしょに あそんで いたから。', 'and he was always beside Tokko, playing with her.', 'và cậu luôn ở bên Tokko, chơi cùng cô bé.'),
          BookOpt('lv335', 'サブたちと よく あそんで いたから。', 'and he often played with Sabu and the others.', 'và cậu hay chơi với bọn Sabu.'),
          BookOpt('lv336', 'ひるまだけ あらわれて、よるは いえに かえって いたから。', 'and he appeared only in the daytime and went home at night.', 'và cậu chỉ xuất hiện ban ngày, ban đêm về nhà.'),
        ]),
      ],
    ),
    // ---------- 問4 ----------
    BookQ(
      id: 'q4',
      label: '問4',
      kind: 'choice',
      prompt: l3(
        '――せん④「トッコが山《やま》のくらしがたのしくなったのは」とありますが、なぜ たのしく なったのですか。もっとも ふさわしい ものを つぎから えらび、きごうで こたえましょう。',
        'Line ④ says "Tokko began to enjoy life in the mountains." Why did it become fun? Choose the best answer and reply with its letter.',
        'Gạch chân ④ nói "Tokko thấy cuộc sống ở vùng núi vui". Vì sao lại vui? Hãy chọn câu phù hợp nhất và trả lời bằng ký hiệu.',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。サブが「つりばしわたれたから、いっしょに あそんで やるよ」と いったね。\n「それからです、トッコが 山の くらしが たのしくなったのは」と つづくよ。\nきものの おとこの子は、そのあと すがたを みせなく なったね。ともだちに なった わけでは ないよ。',
        'Look at the highlighted part. Sabu said "Since you crossed the bridge, we\'ll play with you."\nThen it continues: "It was from then on that Tokko began to enjoy life in the mountains."\nThe boy in the kimono never showed himself again, so they did not become friends.',
        'Hãy xem phần được tô sáng. Sabu nói "Cậu qua được cầu rồi nên bọn tớ sẽ chơi với cậu".\nSau đó truyện viết "Từ đó, Tokko thấy cuộc sống ở vùng núi vui".\nCậu bé mặc kimono sau đó không hiện ra nữa nên không phải là bạn.',
      ),
      hl: 'q4',
      opts: const [
        BookOpt('ア', 'きものを きた おとこの子と、ともだちに なったから。', 'Because she became friends with the boy in the kimono.',
            'Vì đã kết bạn với cậu bé mặc kimono.'),
        BookOpt('イ', '山の子たちと いっしょに あそべるように なったから。', 'Because she could play together with the mountain children.',
            'Vì đã có thể chơi cùng bọn trẻ miền núi.', ok: true),
        BookOpt('ウ', 'ともだちが いなくても たのしい ことが わかったから。', 'Because she realized that it is fun even without friends.',
            'Vì đã hiểu rằng không có bạn cũng vui.'),
      ],
    ),
    // ---------- 問5 ----------
    BookQ(
      id: 'q5',
      label: '問5',
      kind: 'arrange',
      prompt: l3(
        '――せん⑤「あの子はもう、すがたをみせませんでした」とありますが、なぜだと おもいますか。ことばの かけらを ならべて こたえましょう。',
        'Line ⑤ says "that boy never showed himself again." Why do you think so? Arrange the word pieces to answer.',
        'Gạch chân ⑤ nói "cậu bé ấy không hiện ra nữa". Con nghĩ vì sao? Hãy sắp xếp các mảnh câu để trả lời.',
      ),
      hint: l3(
        'ひかって いる ところを 見よう。「いくら よんでも とおくの ほうで まねを するだけ」と かいて あるね。\nあの子は、トッコの こえを そのまま かえして いたよ。トッコが 山に むかって よぶと、おばあちゃんは なんと いって いたかな？\n「あの子」の 正たいを かんがえて、かけらを ならべよう。',
        'Look at the highlighted part. It says "no matter how much she called, he only copied from far away."\nThat boy returned Tokko\'s voice exactly. What did Grandma say when Tokko called toward the mountain?\nThink about who "that boy" really was, and arrange the pieces.',
        'Hãy xem phần được tô sáng. Truyện viết "dù gọi thế nào cũng chỉ có tiếng bắt chước từ xa".\nCậu bé ấy lặp lại y nguyên giọng Tokko. Khi Tokko gọi về phía núi, bà đã nói gì?\nHãy nghĩ "cậu bé ấy" thật ra là gì rồi sắp xếp các mảnh.',
      ),
      hl: 'q5',
      opts: const [
        BookOpt('a', 'あの子は やまびこ だったから。', 'because that boy was the yamabiko (echo).', 'vì cậu bé ấy là yamabiko (tiếng vọng).'),
        BookOpt('b', 'トッコの こえを まねして かえして いた だけだから。', 'because he was only copying and returning Tokko\'s voice.',
            'vì cậu chỉ bắt chước và lặp lại giọng của Tokko.'),
        BookOpt('c', 'おばあちゃんの いえに かえって しまったから。', 'because he went back to Grandma\'s house.', 'vì cậu đã về nhà bà.'),
        BookOpt('d', 'トッコの ことが きらいに なったから。', 'because he came to dislike Tokko.', 'vì cậu đã ghét Tokko.'),
        BookOpt('e', 'サブたちに おいはらわれたから。', 'because Sabu and the others chased him away.', 'vì bị bọn Sabu đuổi đi.'),
      ],
      order: const ['a', 'b'],
      alsoOk: const [
        ['a'],
        ['b'],
        ['b', 'a'],
      ],
    ),
    // ---------- (問5) ----------
    BookQ(
      id: 'lv5',
      label: 'レベルアップ(問5)',
      kind: 'build',
      optional: true,
      prompt: l3(
        '――せん⑤「あの子はもう、すがたをみせませんでした」とありますが、なぜだと おもいますか。（レベルアップ: 3つの わくを つないで、もっと くわしく こたえよう）',
        'Line ⑤ says "that boy never showed himself again." Why do you think so? (Level up: connect the three frames and answer in more detail)',
        'Gạch chân ⑤ nói "cậu bé ấy không hiện ra nữa". Con nghĩ vì sao? (Level up: nối 3 khung lại và trả lời chi tiết hơn)',
      ),
      hint: l3(
        'ひかって いる ところと、おばあちゃんの ことばを 思いだそう。\n① あの子は、トッコに どんな ことを して いたかな？\n② あの子の 正たいは なんだったかな？\n③ だから、どう なったのかな？\n1つずつ えらんで、つなげよう。',
        'Look at the highlighted part and remember Grandma\'s words.\n① What was that boy doing with Tokko?\n② What was that boy really?\n③ So what happened?\nChoose one from each frame and connect them.',
        'Hãy xem phần được tô sáng và nhớ lại lời của bà.\n① Cậu bé ấy đã làm gì với Tokko?\n② Thật ra cậu bé ấy là gì?\n③ Vì thế chuyện gì xảy ra?\nChọn mỗi khung một cụm rồi nối lại.',
      ),
      hl: 'q5',
      maxPick: 1,
      frames: [
        BookFrame(l3('① あの 子の ようす', '① What the boy did', '① Cậu bé đã làm gì'), const [
          BookOpt('lv511', 'あの 子は、トッコの いう ことを まねして、', 'that boy copied what Tokko said,', 'cậu bé ấy bắt chước lời Tokko,', ok: true),
          BookOpt('lv512', 'あの 子は、わらいながら つりばしを わたって、トッコを さそい、', 'that boy crossed the bridge laughing and led Tokko on,', 'cậu bé ấy vừa cười vừa qua cầu và dẫn dụ Tokko,', ok: true),
          BookOpt('lv513', 'あの 子は、トッコが つりばしを わたる きっかけに なって、', 'that boy became the reason Tokko crossed the bridge,', 'cậu bé ấy trở thành lý do để Tokko qua cầu,', ok: true),
          BookOpt('lv514', 'あの 子は、サブたちと いっしょに あそんで、', 'that boy played together with Sabu and the others,', 'cậu bé ấy chơi cùng bọn Sabu,'),
          BookOpt('lv515', 'あの 子は、トッコを こわがらせて、', 'that boy scared Tokko,', 'cậu bé ấy làm Tokko sợ,'),
          BookOpt('lv516', 'あの 子は、トッコの おかしを たべて、', 'that boy ate Tokko\'s sweets,', 'cậu bé ấy ăn bánh của Tokko,'),
        ]),
        BookFrame(l3('② あの 子の 正たい', '② What he really was', '② Cậu bé thật ra là gì'), const [
          BookOpt('lv521', 'ほんとうは やまびこで、', 'he was really the yamabiko (echo),', 'thật ra là yamabiko (tiếng vọng),', ok: true),
          BookOpt('lv522', 'こえが かえって くる、山の ふしぎな ものだったので、', 'he was a mysterious thing of the mountain that returns voices,', 'là điều kỳ lạ của núi vọng lại tiếng,', ok: true),
          BookOpt('lv523', 'やまびこが すがたを かえた ものだったので、', 'he was the echo in human form,', 'là tiếng vọng hóa thành hình người,', ok: true),
          BookOpt('lv524', 'となりの むらの 子で、', 'he was a child from the next village,', 'là đứa trẻ ở làng bên,'),
          BookOpt('lv525', 'サブの ともだちで、', 'he was Sabu\'s friend,', 'là bạn của Sabu,'),
          BookOpt('lv526', 'おばあちゃんの まごで、', 'he was Grandma\'s grandchild,', 'là cháu của bà,'),
        ]),
        BookFrame(l3('③ そして', '③ And so', '③ Và vì thế'), const [
          BookOpt('lv531', 'トッコが いくら よんでも、とおくの ほうで まねを するだけで、すがたを みせなかったのだと おもう。', 'however much Tokko called, he only copied from far away and did not show himself, I think.', 'dù Tokko gọi thế nào cũng chỉ có tiếng bắt chước từ xa, nên cậu không hiện ra nữa, con nghĩ vậy.', ok: true),
          BookOpt('lv532', 'ほんとうの 子どもでは なかったから、もう すがたを みせなかったのだと おもう。', 'he was not a real child, so he did not show himself again, I think.', 'vì không phải trẻ thật nên không hiện ra nữa, con nghĩ vậy.', ok: true),
          BookOpt('lv533', 'トッコに ゆうきを あげたので、もう すがたを みせなかったのだと おもう。', 'he had given Tokko courage, so he did not show himself again, I think.', 'cậu đã cho Tokko dũng khí nên không hiện ra nữa, con nghĩ vậy.', ok: true),
          BookOpt('lv534', 'トッコが きらいに なって、もう あいたく なかったのだと おもう。', 'he came to dislike Tokko and did not want to meet her again, I think.', 'cậu ghét Tokko và không muốn gặp nữa, con nghĩ vậy.'),
          BookOpt('lv535', 'サブたちに おいはらわれて、にげて しまったのだと おもう。', 'he was chased away by Sabu and fled, I think.', 'cậu bị bọn Sabu đuổi đi, con nghĩ vậy.'),
          BookOpt('lv536', 'おばあちゃんの いえに かえって しまったのだと おもう。', 'he went back to Grandma\'s house, I think.', 'cậu đã về nhà bà, con nghĩ vậy.'),
        ]),
      ],
    ),
  ];
}
