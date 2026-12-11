// 小1後期10 算数「かさを くらべよう」(さんすうじっけんしつ)。
// tanks: 水の かたち。[よこの ます かず, たての ます かず] (あ・い・う・え・お の じゅん)
// cups:  ①〜⑤の コップで 水そうを いっぱいに するのに かかった「はい」の かず
// ratioPair: (1) えは いの なんこぶん [たしかめる たんく, もとに する たんく] (0から)
// sumPair:   (2) 水を あわせる 2つの たんく
// cupRank:   ② 「小さい ほうから なんばんめ」 (2 = 2ばんめ)
class KasaLesson {
  final String id;
  final Map<String, String> title;
  final Map<String, String> question;
  final List<List<int>> tanks;
  final List<int> cups;
  final List<int> ratioPair;
  final List<int> sumPair;
  final int cupRank;
  final int difficulty;

  const KasaLesson({
    required this.id,
    required this.title,
    required this.question,
    required this.tanks,
    required this.cups,
    required this.ratioPair,
    required this.sumPair,
    this.cupRank = 2,
    this.difficulty = 2,
  });

  int units(int i) => tanks[i][0] * tanks[i][1];

  // (1) の こたえ: なんこぶん
  int get ratioAnswer => units(ratioPair[0]) ~/ units(ratioPair[1]);

  // (2) の こたえ: あわせた かさと おなじ たんく (なければ -1)
  int get sumAnswer {
    final s = units(sumPair[0]) + units(sumPair[1]);
    for (var i = 0; i < tanks.length; i++) {
      if (units(i) == s) return i;
    }
    return -1;
  }

  // ② の こたえ: 「はい」の かずが おおい (= コップが 小さい) じゅんに cupRank ばんめ (0から)
  int get cupAnswer {
    final idx = List<int>.generate(cups.length, (i) => i);
    idx.sort((a, b) => cups[b].compareTo(cups[a]));
    return idx[cupRank - 1];
  }
}
