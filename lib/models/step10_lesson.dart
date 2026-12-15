// 小1後期10 だけの もんだい (かずのへんしん / まほうじん / ひっさん)。
//
// FillPuzzle = ますに かずを うめる もんだい 1つ。
//   given[i] = さいしょから かいて ある かず (null = じぶんで かく ところ)
//   solution = せいかい (1つ)
// kind: 'henshin' (やじるしで かずが かわる) / 'magic' (まほうじん) / 'hissan' (ひっさんの □ に かずを 入れる)

// まほうじんの うごく ヒントの 1ステップ。
//   cmp: 2つの せん (a, b) を くらべ、どちらにも ある ます common を とりのぞいて target の かずを みつける
//   total: line の 3つを 足して ごうけいを みせる
// ますの ばんごうは 0〜8 (うえから したへ、ひだりから みぎへ)。la/lb = [ja, en, vi] の せんの なまえ
class MagicStep {
  final List<int> a;
  final List<int> b;
  final int common;
  final int target;
  final List<String> la;
  final List<String> lb;
  final bool total;
  const MagicStep.cmp({
    required this.a,
    required this.b,
    required this.common,
    required this.target,
    required this.la,
    required this.lb,
  }) : total = false;
  const MagicStep.total({required List<int> line, required this.la})
      : a = line,
        b = const [],
        common = -1,
        target = -1,
        lb = const [],
        total = true;
}

class FillPuzzle {
  final String kind;
  final List<int?> given;
  final List<int> solution;
  final Map<String, String>? hint; // てがきの ヒント (henshin いがい)
  final List<MagicStep>? steps; // まほうじんの うごく ヒント
  // henshin
  final List<List<String>> arrows; // ぎょうごとの やじるし ('A' ＋3 / 'B' −2 / 'C' −3)
  final List<int> rowLen; // ぎょうごとの かずの こすう
  final String? ruleArrow; // きまりを みつける カード
  // hissan
  final String op; // '+' / '-'
  final List<int> digits; // 【 】の かず

  const FillPuzzle._({
    required this.kind,
    required this.given,
    required this.solution,
    this.hint,
    this.steps,
    this.arrows = const [],
    this.rowLen = const [],
    this.ruleArrow,
    this.op = '+',
    this.digits = const [],
  });

  static const Map<String, int> delta = {'A': 3, 'B': -2, 'C': -3};

  // ---------- かずのへんしん ----------
  factory FillPuzzle.henshin({
    required List<List<int?>> nodes,
    required List<List<String>> arrows,
    String? ruleArrow,
  }) {
    final given = <int?>[];
    final sol = <int>[];
    final lens = <int>[];
    for (var r = 0; r < nodes.length; r++) {
      final row = nodes[r];
      final ar = arrows[r];
      final v = List<int?>.from(row);
      var k = -1;
      for (var i = 0; i < v.length; i++) {
        if (v[i] != null) {
          k = i;
          break;
        }
      }
      for (var i = k; i < v.length - 1; i++) {
        v[i + 1] = v[i]! + delta[ar[i]]!;
      }
      for (var i = k - 1; i >= 0; i--) {
        v[i] = v[i + 1]! - delta[ar[i]]!;
      }
      given.addAll(row);
      sol.addAll([for (final x in v) x!]);
      lens.add(row.length);
    }
    return FillPuzzle._(
      kind: 'henshin',
      given: given,
      solution: sol,
      arrows: arrows,
      rowLen: lens,
      ruleArrow: ruleArrow,
    );
  }

  // ---------- まほうじん ----------
  factory FillPuzzle.magic({
    required List<int> grid,
    required List<int> solution,
    required Map<String, String> hint,
    List<MagicStep>? steps,
  }) {
    return FillPuzzle._(
      kind: 'magic',
      given: [for (final g in grid) g == 0 ? null : g],
      solution: solution,
      hint: hint,
      steps: steps,
    );
  }

  // ---------- ひっさん ----------
  // cells = [うえ 十, うえ 一, した 十, した 一, こたえ 十, こたえ 一]
  factory FillPuzzle.hissan({
    required String op,
    required List<int?> cells,
    required List<int> digits,
    required Map<String, String> hint,
  }) {
    final p = FillPuzzle._(kind: 'hissan', given: cells, solution: const [], hint: hint, op: op, digits: digits);
    final s = p._solveHissan();
    return FillPuzzle._(kind: 'hissan', given: cells, solution: s, hint: hint, op: op, digits: digits);
  }

  List<int> _solveHissan() {
    final rem = List<int>.from(digits);
    for (final g in given) {
      if (g != null) rem.remove(g);
    }
    final blanks = [for (var i = 0; i < given.length; i++) if (given[i] == null) i];
    List<int>? found;
    void rec(List<int> left, List<int> cur) {
      if (found != null) return;
      if (cur.length == blanks.length) {
        final v = List<int?>.from(given);
        for (var k = 0; k < blanks.length; k++) {
          v[blanks[k]] = cur[k];
        }
        if (_hissanOk(v)) found = [for (final x in v) x!];
        return;
      }
      for (var i = 0; i < left.length; i++) {
        final nl = List<int>.from(left)..removeAt(i);
        rec(nl, [...cur, left[i]]);
      }
    }

    rec(rem, <int>[]);
    return found ?? [for (final g in given) g ?? 0];
  }

  bool _hissanOk(List<int?> v) {
    if (v.any((x) => x == null)) return false;
    final all = [for (final x in v) x!]..sort();
    final want = List<int>.from(digits)..sort();
    if (all.length != want.length) return false;
    for (var i = 0; i < all.length; i++) {
      if (all[i] != want[i]) return false;
    }
    for (var i = 0; i < given.length; i++) {
      if (given[i] != null && v[i] != given[i]) return false;
    }
    if (v[0] == 0 || v[2] == 0 || v[4] == 0) return false;
    final t = v[0]! * 10 + v[1]!;
    final b = v[2]! * 10 + v[3]!;
    final r = v[4]! * 10 + v[5]!;
    return op == '+' ? t + b == r : t - b == r;
  }

  int get blankCount => given.where((g) => g == null).length;

  // ユーザーの こたえが ただしいか
  bool valid(List<int?> v) {
    if (v.any((x) => x == null)) return false;
    switch (kind) {
      case 'henshin':
        for (var i = 0; i < solution.length; i++) {
          if (v[i] != solution[i]) return false;
        }
        return true;
      case 'magic':
        for (var i = 0; i < given.length; i++) {
          if (given[i] != null && v[i] != given[i]) return false;
        }
        final x = [for (final e in v) e!];
        final lines = [
          [0, 1, 2], [3, 4, 5], [6, 7, 8],
          [0, 3, 6], [1, 4, 7], [2, 5, 8],
          [0, 4, 8], [2, 4, 6],
        ];
        final s = x[0] + x[1] + x[2];
        for (final l in lines) {
          if (x[l[0]] + x[l[1]] + x[l[2]] != s) return false;
        }
        return true;
      default:
        return _hissanOk(v);
    }
  }

  // ---------- やじるしの かず ----------
  static String arrowSign(String a) => delta[a]! > 0 ? '＋${delta[a]}' : '−${delta[a]!.abs()}';

  // henshin の ヒント (ぎょうの かたちから じどうで つくる。こたえの かずは かかない)
  Map<String, String> henshinHint() {
    // きまりを みつける カード
    if (ruleArrow != null) {
      // 2つ とも わかっている さいしょの ぎょう
      var a = 0;
      var b = 0;
      var x = 0;
      var found = false;
      var idx = 0;
      for (var r = 0; r < rowLen.length; r++) {
        final g0 = given[idx];
        final g1 = given[idx + 1];
        if (!found && g0 != null && g1 != null) {
          a = g0;
          b = g1;
          found = true;
        }
        if (g0 != null && g1 == null) x = g0;
        idx += rowLen[r];
      }
      final d = b - a;
      final n = d.abs();
      final up = d > 0;
      final sgn = up ? '＋' : '−';
      return {
        'ja': 'へんしんする まえと あとの かずを くらべて みよう。\n'
            '「${a}」が「${b}」に なって いるね。${a}から ${b}まで、かずは ${n} ${up ? 'ふえて' : 'へって'} いるよ。\n'
            'つぎの れいも、おなじ だけ ${up ? 'ふえて' : 'へって'} いるか たしかめよう。\n'
            'だから この やじるしは「${sgn}${n}」の やじるし。\n'
            'のこりの □ は「${x} ${sgn} ${n}」を けいさん しよう。',
        'en': 'Compare the numbers before and after the change.\n'
            '${a} became ${b}: the number ${up ? 'went up' : 'went down'} by ${n}.\n'
            'Check that the next example also ${up ? 'goes up' : 'goes down'} by the same amount.\n'
            'So this arrow means 「${sgn}${n}」.\n'
            'For the last □, calculate 「${x} ${sgn} ${n}」.',
        'vi': 'Hãy so sánh số trước và sau khi biến đổi.\n'
            '${a} thành ${b}: số ${up ? 'tăng' : 'giảm'} ${n}.\n'
            'Hãy kiểm tra ví dụ tiếp theo cũng ${up ? 'tăng' : 'giảm'} đúng bấy nhiêu.\n'
            'Vậy mũi tên này nghĩa là 「${sgn}${n}」.\n'
            'Với ô □ còn lại, hãy tính 「${x} ${sgn} ${n}」.',
      };
    }
    // くさりの もんだい (1 ぎょう)
    final ar = arrows.first;
    var k = 0;
    while (given[k] == null) {
      k++;
    }
    final ja = StringBuffer('3つの ひょうで わかった やじるしの きまりを つかうよ。（下の ずを 見よう）\n');
    final en = StringBuffer('Use the arrow rules you found in the three tables. (See the picture below.)\n');
    final vi = StringBuffer('Dùng quy tắc mũi tên đã tìm ra ở 3 bảng. (Xem hình bên dưới.)\n');
    const ord = ['1つめ', '2つめ', '3つめ'];
    const ordEn = ['first', 'second', 'third'];
    const ordVi = ['thứ 1', 'thứ 2', 'thứ 3'];
    // ひだりから みぎへ (k より みぎ)
    for (var i = k; i < ar.length; i++) {
      final s = arrowSign(ar[i]);
      final from = (i == k) ? '${given[k]}' : null;
      ja.writeln('${ord[i]}の やじるし「$s」: ${from == null ? 'さっき もとめた かず' : from} $s を けいさん して、□ に かこう。');
      en.writeln('${ordEn[i]} arrow 「$s」: calculate ${from == null ? 'the number you just found' : from} $s and write it in the □.');
      vi.writeln('Mũi tên ${ordVi[i]} 「$s」: tính ${from == null ? 'số vừa tìm được' : from} $s rồi viết vào □.');
    }
    // みぎから ひだりへ (k より ひだり)
    for (var i = k - 1; i >= 0; i--) {
      final d = delta[ar[i]]!;
      final inv = d > 0 ? '−' : '＋';
      final s = arrowSign(ar[i]);
      final to = (i == k - 1) ? '${given[k]}' : null;
      ja.writeln('${ord[i]}の やじるし「$s」の あとの かずが ${to ?? 'さっき もとめた かず'}。まえの かずは ぎゃくに「$inv ${d.abs()}」で もとめよう。');
      en.writeln('${ordEn[i]} arrow 「$s」: the number after it is ${to ?? 'the one you just found'}. Work backwards with 「$inv ${d.abs()}」.');
      vi.writeln('Mũi tên ${ordVi[i]} 「$s」: số sau nó là ${to ?? 'số vừa tìm được'}. Hãy tính ngược bằng 「$inv ${d.abs()}」.');
    }
    return {'ja': ja.toString().trim(), 'en': en.toString().trim(), 'vi': vi.toString().trim()};
  }
}

class FillLesson {
  final String id;
  final Map<String, String> title;
  final Map<String, String> question;
  final List<FillPuzzle> puzzles;
  final int difficulty;

  const FillLesson({
    required this.id,
    required this.title,
    required this.question,
    required this.puzzles,
    this.difficulty = 2,
  });
}
