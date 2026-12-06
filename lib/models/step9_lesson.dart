// 小1後期9 だけの もんだい (つみ木 / しき)。
//
// TsumikiLesson: h[y][x] = (x, y) の ばしょに つんで ある つみ木の かず。
//   x = ひだり → みぎ、 y = 0 が いちばん てまえ (正めん)、 y が ふえると おくへ。
class TsumikiLesson {
  final String id;
  final Map<String, String> title;
  final Map<String, String> question;
  final List<List<int>> h;
  final int difficulty;

  const TsumikiLesson({
    required this.id,
    required this.title,
    required this.question,
    required this.h,
    this.difficulty = 2,
  });

  int get ny => h.length;
  int get nx => h.isEmpty ? 0 : h.first.length;
  int get maxZ {
    var m = 0;
    for (final r in h) {
      for (final v in r) {
        if (v > m) m = v;
      }
    }
    return m;
  }

  int get total {
    var s = 0;
    for (final r in h) {
      for (final v in r) {
        s += v;
      }
    }
    return s;
  }

  // 正めん: [z][x] (z は うえから)。 かず = その ばしょに おくゆきで かさなる こすう。0 は ない。
  List<List<int>> get front {
    final out = <List<int>>[];
    for (var z = maxZ - 1; z >= 0; z--) {
      out.add([
        for (var x = 0; x < nx; x++) [for (var y = 0; y < ny; y++) if (h[y][x] > z) 1].length,
      ]);
    }
    return out;
  }

  // ま上: [行 (おくが うえ)][x]
  List<List<int>> get top => [
        for (var y = ny - 1; y >= 0; y--) [for (var x = 0; x < nx; x++) h[y][x]],
      ];

  // 右: [z][y] (z は うえから、 y は てまえ → おく の ならび)
  List<List<int>> get right {
    final out = <List<int>>[];
    for (var z = maxZ - 1; z >= 0; z--) {
      out.add([
        for (var y = 0; y < ny; y++) [for (var x = 0; x < nx; x++) if (h[y][x] > z) 1].length,
      ]);
    }
    return out;
  }
}

// しきを かんせい: nums の かずを 1かいずつ つかって、こたえが target に なる しき (3つの かず)。
// pats = しきの かたち ('a+b+c' / 'a+b-c' / 'a-b+c')、 counts = それぞれ なんこ つくるか。
class ShikiLesson {
  final String id;
  final Map<String, String> title;
  final Map<String, String> question;
  final List<int> nums;
  final int target;
  final List<String> pats;
  final List<int> counts;
  final List<String> example; // れいの しき
  final int difficulty;

  const ShikiLesson({
    required this.id,
    required this.title,
    required this.question,
    this.nums = const [1, 2, 3, 4],
    this.target = 5,
    this.pats = const ['a+b-c', 'a-b+c'],
    this.counts = const [4, 4],
    this.example = const ['1 ＋ 3 ＝ 4', '3 ＋ 1 ＝ 4'],
    this.difficulty = 2,
  });

  int get totalRows {
    var s = 0;
    for (final c in counts) {
      s += c;
    }
    return s;
  }

  // 'a+b-c' なら [＋, −]
  static List<String> opsOf(String pattern) =>
      pattern == 'a+b+c' ? const ['＋', '＋'] : (pattern == 'a+b-c' ? const ['＋', '−'] : const ['−', '＋']);

  // pattern で [a,b,c] が せいかいか
  bool valid(String pattern, List<int> v) {
    if (v.length != 3 || v.toSet().length != 3) return false;
    if (v.any((e) => !nums.contains(e))) return false;
    final r = pattern == 'a+b+c' ? v[0] + v[1] + v[2] : (pattern == 'a+b-c' ? v[0] + v[1] - v[2] : v[0] - v[1] + v[2]);
    return r == target;
  }

  // pattern の せいかいな しき ぜんぶ
  List<List<int>> all(String pattern) {
    final out = <List<int>>[];
    for (final a in nums) {
      for (final b in nums) {
        for (final c in nums) {
          if (valid(pattern, [a, b, c])) out.add([a, b, c]);
        }
      }
    }
    return out;
  }
}

// 【 】の かずを ぜんぶ つかって、ただしい しきを 1つ つくる。 (ふえる・へる だけ)
// sets の 1つ1つが 1もん。 ひだりから じゅんばんに けいさんして、さいごの こたえに なる。
class ShikiSol {
  final List<int> operands;
  final List<String> ops; // '＋' / '−'
  final int result;
  const ShikiSol(this.operands, this.ops, this.result);
}

class ShikiFreeLesson {
  final String id;
  final Map<String, String> title;
  final Map<String, String> question;
  final List<List<int>> sets;
  final int difficulty;

  const ShikiFreeLesson({
    required this.id,
    required this.title,
    required this.question,
    required this.sets,
    this.difficulty = 3,
  });

  // operands を ops で ひだりから けいさん
  static int calc(List<int> operands, List<String> ops) {
    var v = operands.first;
    for (var i = 1; i < operands.length; i++) {
      v = ops[i - 1] == '＋' ? v + operands[i] : v - operands[i];
    }
    return v;
  }

  // 1もんの せいかいな しき ぜんぶ
  List<ShikiSol> solutions(int q) {
    final s = sets[q];
    final out = <ShikiSol>[];
    for (var ri = 0; ri < s.length; ri++) {
      final rest = [for (var i = 0; i < s.length; i++) if (i != ri) s[i]];
      final seen = <String>{};
      void perm(List<int> cur, List<int> left) {
        if (left.isEmpty) {
          final n = cur.length - 1;
          for (var m = 0; m < (1 << n); m++) {
            final ops = [for (var k = 0; k < n; k++) ((m >> k) & 1) == 0 ? '＋' : '−'];
            if (calc(cur, ops) == s[ri]) {
              final key = '${cur.join(',')}|${ops.join()}|${s[ri]}';
              if (seen.add(key)) out.add(ShikiSol(List<int>.from(cur), ops, s[ri]));
            }
          }
          return;
        }
        for (var i = 0; i < left.length; i++) {
          final nl = List<int>.from(left)..removeAt(i);
          perm([...cur, left[i]], nl);
        }
      }

      perm(<int>[], rest);
    }
    return out;
  }

  // ユーザーの しきが せいかいか (かずを ぜんぶ 1かいずつ つかって いて、けいさんが あう)
  bool valid(int q, List<int> operands, List<String> ops, int result) {
    final all = [...operands, result]..sort();
    final want = List<int>.from(sets[q])..sort();
    if (all.length != want.length) return false;
    for (var i = 0; i < all.length; i++) {
      if (all[i] != want[i]) return false;
    }
    return calc(operands, ops) == result;
  }
}

// ---------------------------------------------------------------------------
// おなじ かずを さがそう: おなじ かたちには おなじ かずが 入る。
// 1つの もんだい (EqGroup) に しきが 2〜3こ あり、ぜんぶの かたちの かずを こたえる。
// ---------------------------------------------------------------------------

// a op b ＝ r  (a, b は かたち 1もじ。op は '＋' か '−')
class EqEq {
  final String a;
  final String op;
  final String b;
  final int r;
  const EqEq(this.a, this.op, this.b, this.r);

  String get text => '$a$op$b＝$r';

  List<String> get vars => a == b ? [a] : [a, b];

  int calc(Map<String, int> m) => op == '＋' ? m[a]! + m[b]! : m[a]! - m[b]!;
}

// ためした 1かい ぶん (アニメの 1ぎょう)
class EqRow {
  final String head; // 'ａ＝1、ｂ＝3'
  final List<String> lines;
  final bool ok;
  const EqRow(this.head, this.lines, this.ok);
}

class EqGroup {
  final List<EqEq> eqs;
  final List<String> vars; // こたえる かたち (こたえの じゅんばん)
  final List<int> answers;
  // かんがえかた ヒント (その もんだい せんよう)。ステップは \n で わける。
  final Map<String, String> think;
  const EqGroup({required this.eqs, required this.vars, required this.answers, required this.think});

  // いちばん さいしょに かんがえる しき: かたちが 2しゅるい いかの「たし算」で、こたえが いちばん ちいさい もの
  EqEq? get keyEq {
    EqEq? best;
    for (final e in eqs) {
      if (e.op != '＋' || e.vars.length > 2) continue;
      if (best == null || e.r < best.r) best = e;
    }
    return best;
  }

  // ためして みる ようす (ヒントの アニメ)
  List<EqRow> trial() {
    final key = keyEq;
    if (key == null) return const [];
    final out = <EqRow>[];
    if (key.vars.length == 1) {
      final k = key.vars.first;
      for (var x = 0; x * 2 <= key.r; x++) {
        final row = _run({k: x}, null);
        out.add(row);
        if (row.ok) break;
      }
    } else {
      for (var x = 0; x <= key.r; x++) {
        out.add(_run({key.vars[0]: x, key.vars[1]: key.r - x}, key));
      }
    }
    return out;
  }

  EqRow _run(Map<String, int> m0, EqEq? skip) {
    final m = Map<String, int>.from(m0);
    final lines = <String>[];
    var ok = true;
    final head = m0.entries.map((e) => '${e.key}＝${e.value}').join('、');
    final done = <EqEq>[];
    if (skip != null) done.add(skip);
    var progress = true;
    while (progress && ok) {
      progress = false;
      for (final e in eqs) {
        if (done.contains(e)) continue;
        final unk = e.vars.where((v) => !m.containsKey(v)).toList();
        if (unk.isEmpty) {
          final v = e.calc(m);
          final good = v == e.r;
          final sym = e.op;
          lines.add('${e.a}$sym${e.b}＝${m[e.a]}$sym${m[e.b]}＝$v ${good ? '＝ ${e.r}  ✓' : '≠ ${e.r}  ✗'}');
          if (!good) ok = false;
          done.add(e);
          progress = true;
        } else if (unk.length == 1 && e.a != e.b) {
          final u = unk.first;
          int val;
          String how;
          if (e.op == '＋') {
            final known = u == e.a ? m[e.b]! : m[e.a]!;
            val = e.r - known;
            how = '${e.r}−$known';
          } else if (u == e.a) {
            final known = m[e.b]!;
            val = e.r + known;
            how = '${e.r}＋$known';
          } else {
            final known = m[e.a]!;
            val = known - e.r;
            how = '$known−${e.r}';
          }
          if (val < 0) {
            lines.add('${e.text} → $u＝$how＝$val  ✗');
            ok = false;
          } else {
            m[u] = val;
            lines.add('${e.text} → $u＝$how＝$val');
          }
          done.add(e);
          progress = true;
        }
        if (!ok) break;
      }
    }
    return EqRow(head, lines, ok);
  }
}

class EqGroupLesson {
  final String id;
  final Map<String, String> title;
  final Map<String, String> question;
  final List<EqGroup> groups;
  final int difficulty;
  const EqGroupLesson({
    required this.id,
    required this.title,
    required this.question,
    required this.groups,
    this.difficulty = 2,
  });
}
