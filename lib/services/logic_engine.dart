import 'dart:math';
import '../models/logic_lesson.dart';

// かんがえる パズル: ますの みち / ならべて 4×4 / つみ木 / おって きる
class LogicEngine {
  // ---------- helpers ----------
  static List<List<int>> _cells2(dynamic v) =>
      [for (final c in (v as List)) [for (final n in (c as List)) (n as num).toInt()]];
  static List<List<List<int>>> pieces2(dynamic v) => [for (final p in (v as List)) _cells2(p)];
  static List<List<int>> cells3(dynamic v) => _cells2(v);
  static List<List<List<int>>> pieces3(dynamic v) => pieces2(v);
  static List<List<int>> grid(dynamic v) => _cells2(v);

  // ======================= 1. tile (4つ ならべて 4×4) =======================
  static List<List<int>> _norm2(List<List<int>> c) {
    final mx = c.map((e) => e[0]).reduce(min), my = c.map((e) => e[1]).reduce(min);
    final r = [for (final e in c) [e[0] - mx, e[1] - my]];
    r.sort((a, b) => a[1] != b[1] ? a[1].compareTo(b[1]) : a[0].compareTo(b[0]));
    return r;
  }

  static List<List<int>> rot2(List<List<int>> c, int times) {
    var r = c;
    for (var i = 0; i < times % 4; i++) {
      r = _norm2([for (final e in r) [e[1], -e[0]]]);
    }
    return _norm2(r);
  }

  // 4つの おなじ ピースを (かいてんだけ して) ならべて 4×4 に できるか
  static bool canTile4x4(List<List<int>> piece) {
    final rs = [for (var k = 0; k < 4; k++) rot2(piece, k)];
    final filled = <int>{};
    bool solve() {
      for (var y = 0; y < 4; y++) {
        for (var x = 0; x < 4; x++) {
          if (filled.contains(y * 4 + x)) continue;
          for (final r in rs) {
            for (final a in r) {
              final pl = [for (final b in r) [x + b[0] - a[0], y + b[1] - a[1]]];
              if (pl.every((p) => p[0] >= 0 && p[0] < 4 && p[1] >= 0 && p[1] < 4 && !filled.contains(p[1] * 4 + p[0]))) {
                for (final p in pl) {
                  filled.add(p[1] * 4 + p[0]);
                }
                if (solve()) return true;
                for (final p in pl) {
                  filled.remove(p[1] * 4 + p[0]);
                }
              }
            }
          }
          return false;
        }
      }
      return true;
    }

    return solve();
  }

  static int tileAnswer(LogicQuestion q) {
    final ps = pieces2(q.data['pieces']);
    for (var i = 0; i < ps.length; i++) {
      if (!canTile4x4(ps[i])) return i;
    }
    return 0;
  }

  static const Map<String, List<List<int>>> _tetro = {
    'I': [[0, 0], [0, 1], [0, 2], [0, 3]],
    'O': [[0, 0], [1, 0], [0, 1], [1, 1]],
    'T': [[0, 0], [0, 1], [0, 2], [1, 1]],
    'L': [[0, 0], [0, 1], [0, 2], [1, 2]],
    'J': [[1, 0], [1, 1], [1, 2], [0, 2]],
    'S': [[1, 0], [2, 0], [0, 1], [1, 1]],
    'Z': [[0, 0], [1, 0], [1, 1], [2, 1]],
  };

  static LogicQuestion tileQuestion(Random r) {
    final good = ['I', 'O', 'T', 'L', 'J']..shuffle(r);
    final bad = r.nextBool() ? 'S' : 'Z';
    final names = [good[0], good[1], bad]..shuffle(r);
    final ps = [for (final n in names) rot2(_tetro[n]!, r.nextInt(4))];
    return LogicQuestion('tile', {'pieces': ps});
  }

  // ======================= 2. cubes =======================
  // x=みぎ  y=おく  z=うえ
  static List<List<int>> _hm(Map<List<int>, int> h) =>
      [for (final e in h.entries) for (var z = 0; z < e.value; z++) [e.key[0], e.key[1], z]];

  static List<List<List<int>>> bookCubes() => [
        _hm({[0, 0]: 1, [1, 0]: 2, [0, 1]: 2, [1, 1]: 2}), // ア
        [[0, 0, 0], [0, 1, 0], [1, 1, 0]], // イ
        [[0, 0, 0], [-1, 0, 0], [1, 0, 0], [0, -1, 0], [0, 1, 0]], // ウ
        _hm({[0, 0]: 1, [1, 0]: 2, [0, 1]: 2, [1, 1]: 1}), // エ
        [[0, 0, 0], [-1, 0, 0], [1, 0, 0], [0, -1, 0], [0, 1, 0], [0, 0, 1]], // オ
      ];

  static List<List<int>> bookTarget() => [
        [0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1], [1, 0, 1], [0, 1, 1], [1, 1, 1], [-1, 0, 0], [0, -1, 0],
      ];

  static String _k3(List<int> c) => '${c[0]},${c[1]},${c[2]}';

  static List<List<int>> _norm3(List<List<int>> c) {
    final mx = c.map((e) => e[0]).reduce(min), my = c.map((e) => e[1]).reduce(min), mz = c.map((e) => e[2]).reduce(min);
    final r = [for (final e in c) [e[0] - mx, e[1] - my, e[2] - mz]];
    r.sort((a, b) {
      for (var i = 0; i < 3; i++) {
        if (a[i] != b[i]) return a[i].compareTo(b[i]);
      }
      return 0;
    });
    return r;
  }

  static String _sig3(List<List<int>> c) => _norm3(c).map(_k3).join(';');

  // 24 こ の かいてん (うらがえしは しない)
  static List<List<List<int>>> rotations3(List<List<int>> p) {
    final seen = <String>{};
    final out = <List<List<int>>>[];
    final stack = <List<List<int>>>[p];
    while (stack.isNotEmpty) {
      final c = stack.removeLast();
      final n = _norm3(c);
      final s = _sig3(n);
      if (!seen.add(s)) continue;
      out.add(n);
      stack.add([for (final e in c) [e[0], -e[2], e[1]]]); // x軸まわり
      stack.add([for (final e in c) [e[2], e[1], -e[0]]]); // y軸まわり
      stack.add([for (final e in c) [-e[1], e[0], e[2]]]); // z軸まわり
    }
    return out;
  }

  static Set<String> _sil(List<List<int>> p, int drop) {
    final s = <String>{};
    final pts = <List<int>>[];
    for (final c in p) {
      final v = [for (var i = 0; i < 3; i++) if (i != drop) c[i]];
      if (!s.add('${v[0]},${v[1]}')) continue;
      pts.add(v);
    }
    final mx = pts.map((e) => e[0]).reduce(min), my = pts.map((e) => e[1]).reduce(min);
    return {for (final e in pts) '${e[0] - mx},${e[1] - my}'};
  }

  static Set<String> _mirror(Set<String> s) {
    final pts = [for (final e in s) e.split(',').map(int.parse).toList()];
    final mx = pts.map((e) => e[0]).reduce(max);
    return {for (final e in pts) '${mx - e[0]},${e[1]}'};
  }

  static bool _eq(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

  // まえ・うしろ・ひだり・みぎ・うえ の どこから みても おなじ かたちか
  static bool sameFromAll(List<List<int>> p) {
    final front = _sil(p, 1), right = _sil(p, 0), top = _sil(p, 2);
    final sides = [front, _mirror(front), right, _mirror(right)];
    return sides.every((s) => _eq(s, front)) && _eq(top, front);
  }

  // P と Q を はりあわせて T に なるか (どちらも 24 こ の むき)
  static bool pairForms(List<List<int>> p, List<List<int>> q, List<List<int>> t) {
    final tset = {for (final c in t) _k3(c)};
    final qsigs = {for (final r in rotations3(q)) _sig3(r)};
    for (final r in rotations3(p)) {
      for (final tc in t) {
        final a = r.first;
        final off = [tc[0] - a[0], tc[1] - a[1], tc[2] - a[2]];
        final pl = [for (final e in r) [e[0] + off[0], e[1] + off[1], e[2] + off[2]]];
        if (!pl.every((e) => tset.contains(_k3(e)))) continue;
        final placed = {for (final e in pl) _k3(e)};
        final rem = [for (final c in t) if (!placed.contains(_k3(c))) c];
        if (rem.length == q.length && qsigs.contains(_sig3(rem))) return true;
      }
    }
    return false;
  }

  static List<int> cubes1Answer(LogicQuestion q) {
    final ps = pieces3(q.data['pieces']);
    return [for (var i = 0; i < ps.length; i++) if (sameFromAll(ps[i])) i];
  }

  // given いがいで target に なる くみあわせ
  static List<List<int>> cubes2Answers(LogicQuestion q) {
    final ps = pieces3(q.data['pieces']);
    final t = cells3(q.data['target']);
    final given = [for (final e in (q.data['given'] as List)) (e as num).toInt()]..sort();
    final out = <List<int>>[];
    for (var i = 0; i < ps.length; i++) {
      for (var j = i + 1; j < ps.length; j++) {
        if (ps[i].length + ps[j].length != t.length) continue;
        if (i == given[0] && j == given[1]) continue;
        if (pairForms(ps[i], ps[j], t)) out.add([i, j]);
      }
    }
    return out;
  }

  static bool cubes2Selected(LogicQuestion q, Set<int> sel) {
    if (sel.length != 2) return false;
    final s = sel.toList()..sort();
    return cubes2Answers(q).any((a) => a[0] == s[0] && a[1] == s[1]);
  }

  // ほんの ア〜オ を ならびかえて あたらしい もんだいに する
  static LogicLesson generateCubes({Random? rng}) {
    final r = rng ?? Random();
    final order = [0, 1, 2, 3, 4]..shuffle(r);
    final book = bookCubes();
    final ps = [for (final i in order) book[i]];
    final posOf = {for (var k = 0; k < 5; k++) order[k]: k};
    final given = [posOf[1]!, posOf[4]!]..sort();
    return LogicLesson(
      id: 'lg_${DateTime.now().microsecondsSinceEpoch}',
      title: {'ja': 'つみ木の もんだい ✨', 'en': 'Cube Puzzle ✨', 'vi': 'Bài khối lập phương ✨'},
      questions: [
        LogicQuestion('cubes1', {'pieces': ps}),
        LogicQuestion('cubes2', {'pieces': ps, 'target': bookTarget(), 'given': given}),
      ],
      difficulty: 3,
      isAutoGenerated: true,
      kind: 'cubes',
    );
  }

  static LogicLesson generateTile({Random? rng}) {
    final r = rng ?? Random();
    return LogicLesson(
      id: 'lg_${DateTime.now().microsecondsSinceEpoch}',
      title: {'ja': '4つ ならべよう ✨', 'en': 'Make a 4×4 Square ✨', 'vi': 'Ghép hình vuông 4×4 ✨'},
      questions: [tileQuestion(r), tileQuestion(r)],
      difficulty: 2,
      isAutoGenerated: true,
      kind: 'tile',
    );
  }

  // ======================= 3. path =======================
  // たて・よこに 1ますずつ すすみ、おなじ かずを 2どと とおらない みち (ぜんぶで k ます)
  static List<List<List<int>>> findPaths(List<List<int>> g, int k, {int limit = 5}) {
    final rows = g.length, cols = g[0].length;
    final res = <List<List<int>>>[];
    final path = <List<int>>[[0, 0]];
    final seen = <int>{g[0][0]};
    final used = <int>{0};
    void dfs(int r, int c) {
      if (res.length >= limit) return;
      if (path.length == k) {
        if (r == rows - 1 && c == cols - 1) res.add([for (final p in path) [p[0], p[1]]]);
        return;
      }
      for (final d in const [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        final nr = r + d[0], nc = c + d[1];
        if (nr < 0 || nr >= rows || nc < 0 || nc >= cols) continue;
        if (used.contains(nr * cols + nc) || seen.contains(g[nr][nc])) continue;
        // いきどまり ぼうし: のこりの ステップで ゴールに とどくか
        final left = k - path.length - 1;
        if ((rows - 1 - nr) + (cols - 1 - nc) > left) continue;
        used.add(nr * cols + nc);
        seen.add(g[nr][nc]);
        path.add([nr, nc]);
        dfs(nr, nc);
        path.removeLast();
        seen.remove(g[nr][nc]);
        used.remove(nr * cols + nc);
      }
    }

    dfs(0, 0);
    return res;
  }

  // みちの ばんごう (1ばんめ から)
  static List<int> pathNumbers(LogicQuestion q) {
    final g = grid(q.data['grid']);
    final ps = findPaths(g, (q.data['cells'] as num).toInt(), limit: 1);
    if (ps.isEmpty) return const [];
    return [for (final p in ps.first) g[p[0]][p[1]]];
  }

  // こたえ: 'fill' -> まんなかの かず ぜんぶ / 'order' -> [なんます目か]
  static List<int> pathAnswers(LogicQuestion q) {
    final nums = pathNumbers(q);
    if (nums.isEmpty) return const [];
    if (q.data['ask'] == 'order') {
      return [nums.indexOf((q.data['target'] as num).toInt()) + 1];
    }
    return nums.sublist(1, nums.length - 1);
  }

  static List<List<int>>? _randomPath(Random r, int rows, int cols, int k) {
    final path = <List<int>>[[0, 0]];
    final used = <int>{0};
    var guard = 0;
    bool dfs(int rr, int cc) {
      if (++guard > 20000) return false;
      if (path.length == k) return rr == rows - 1 && cc == cols - 1;
      final dirs = [[1, 0], [-1, 0], [0, 1], [0, -1]]..shuffle(r);
      for (final d in dirs) {
        final nr = rr + d[0], nc = cc + d[1];
        if (nr < 0 || nr >= rows || nc < 0 || nc >= cols || used.contains(nr * cols + nc)) continue;
        final left = k - path.length - 1;
        if ((rows - 1 - nr) + (cols - 1 - nc) > left) continue;
        if ((left - ((rows - 1 - nr) + (cols - 1 - nc))) % 2 != 0) continue;
        if (nr == rows - 1 && nc == cols - 1 && left != 0) continue;
        used.add(nr * cols + nc);
        path.add([nr, nc]);
        if (dfs(nr, nc)) return true;
        path.removeLast();
        used.remove(nr * cols + nc);
      }
      return false;
    }

    return dfs(0, 0) ? path : null;
  }

  static LogicQuestion? pathQuestion(Random r, int rows, int cols, int k, String ask) {
    for (var attempt = 0; attempt < 300; attempt++) {
      final p = _randomPath(r, rows, cols, k);
      if (p == null) continue;
      final mid = [for (var n = 2; n < k; n++) n]..shuffle(r);
      final g = List.generate(rows, (_) => List<int>.filled(cols, 0));
      for (var i = 0; i < k; i++) {
        final v = i == 0 ? 1 : (i == k - 1 ? k : mid[i - 1]);
        g[p[i][0]][p[i][1]] = v;
      }
      final onPath = {for (final e in p) e[0] * cols + e[1]};
      for (var y = 0; y < rows; y++) {
        for (var x = 0; x < cols; x++) {
          if (!onPath.contains(y * cols + x)) g[y][x] = 1 + r.nextInt(k);
        }
      }
      if (findPaths(g, k, limit: 2).length != 1) continue;
      final target = ask == 'order' ? 2 + r.nextInt(k - 2) : 0;
      return LogicQuestion('path', {'grid': g, 'cells': k, 'ask': ask, 'target': target});
    }
    return null;
  }

  static LogicLesson generatePath({int level = 1, Random? rng}) {
    final r = rng ?? Random();
    final lv = level < 1 ? 1 : (level > 3 ? 3 : level);
    LogicQuestion? a, b;
    while (a == null) {
      a = pathQuestion(r, 3, 3, 5, 'fill');
    }
    final cfg = lv == 1 ? [4, 4, 7] : (lv == 2 ? [4, 4, 9] : [4, 5, 10]);
    var tries = 0;
    while (b == null && tries++ < 20) {
      b = pathQuestion(r, cfg[0], cfg[1], cfg[2], 'order');
    }
    b ??= pathQuestion(r, 4, 4, 7, 'order');
    while (b == null) {
      b = pathQuestion(r, 4, 4, 7, 'order');
    }
    return LogicLesson(
      id: 'lg_${DateTime.now().microsecondsSinceEpoch}',
      title: {'ja': 'ますの みち ✨', 'en': 'Number Path ✨', 'vi': 'Đường đi trong bảng số ✨'},
      questions: [a!, b!],
      difficulty: lv,
      isAutoGenerated: true,
      kind: 'path',
    );
  }

  static LogicLesson generate({int level = 1, Random? rng}) {
    final r = rng ?? Random();
    final k = r.nextInt(3);
    return k == 0 ? generateTile(rng: r) : (k == 1 ? generateCubes(rng: r) : generatePath(level: level, rng: r));
  }
}
