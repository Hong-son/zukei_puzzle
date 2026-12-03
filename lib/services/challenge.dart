import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'locale_service.dart';

// 「ねかせて ある もんだい」と「がんばりボーナス」。
// むずかしい もんだいを とちゅうで やめたとき、にげずに「あとで ちょうせん」に しておく。
// あとで とけたら ボーナスの ほしが もらえる。
class ChallengePending {
  final String badge; // '' | 'effort' | 'comeback'
  final int bonus; // さいちょうせん ボーナス
  final int seconds;
  final int firstBonus; // 1かいで せいかい ボーナス (はじめは おしえない)
  const ChallengePending(this.badge, this.bonus, this.seconds, [this.firstBonus = 0]);
}

class Challenge extends ChangeNotifier {
  Challenge._();
  static final Challenge I = Challenge._();

  static const int comebackBonus = 2;
  static const int firstTryBonus = 1;
  // ねばりスタンプ: 2かい まちがえても あきらめずに とけたら 1こ。5こ ごとに ボーナス。
  static const int nebariEvery = 5;
  static const int nebariBonus = 3;
  int _nebari = 0;
  int get nebari => _nebari;

  // もんだいの むずかしさ (1〜3) で きまる ごほうび。はじめに わかるので「やりとげよう」と おもえる。
  static int rewardFor(int difficulty) => difficulty <= 1 ? 2 : (difficulty == 2 ? 4 : 6);

  // id -> {title: {ja,en,vi}, at: ms}
  final Map<String, Map<String, String>> _titles = {};
  final Map<String, int> _at = {};
  final Map<String, WidgetBuilder> _builders = {}; // アプリを ひらいている あいだだけ、すぐ ひらける
  ChallengePending _pending = const ChallengePending('', 0, 0);

  bool isParked(String? id) => id != null && _titles.containsKey(id);
  int get count => _titles.length;

  List<MapEntry<String, Map<String, String>>> get entries {
    final l = _titles.entries.toList();
    l.sort((a, b) => (_at[b.key] ?? 0).compareTo(_at[a.key] ?? 0));
    return l;
  }

  WidgetBuilder? builderOf(String id) => _builders[id];

  // アプリ ぜんたいの おしらせ用 (コンテキストが なくても SnackBar を だせる)
  static final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

  // 🌙 の もんだいが のこって いる とき、あたらしい もんだいは つくれない。
  void notifyBlocked(String id) {
    final lang = LocaleService.currentLang;
    final t = _titles[id];
    final name = t == null ? '' : (t[lang] ?? t['ja'] ?? '');
    final msg = lang == 'ja'
        ? '🌙「$name」が まだ とけて いないよ。さきに その もんだいを さいごまで とこう！'
        : (lang == 'en'
            ? '🌙 Finish "$name" first, then you can get a new problem!'
            : '🌙 Hãy giải xong bài "$name" trước rồi mới tạo bài mới nhé!');
    final m = messengerKey.currentState;
    if (m == null) return;
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: const Color(0xFF7E57C2),
      duration: const Duration(seconds: 5),
    ));
  }

  Future<int> addNebari() async {
    _nebari++;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('nebari_stamps', _nebari);
    } catch (_) {}
    return _nebari;
  }

  bool loaded = false;

  // もう ない もんだい (あたらしい もんだいに かわって きえた もの) を 🌙 から はずす。
  Future<void> pruneMissing(bool Function(String id) exists) async {
    final gone = [for (final id in _titles.keys) if (!exists(id)) id];
    if (gone.isEmpty) return;
    for (final id in gone) {
      _titles.remove(id);
      _at.remove(id);
      _builders.remove(id);
    }
    notifyListeners();
    await _save();
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _nebari = prefs.getInt('nebari_stamps') ?? 0;
      notifyListeners();
      final raw = prefs.getString('parked_lessons');
      if (raw == null) {
        loaded = true;
        return;
      }
      final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final now = DateTime.now().millisecondsSinceEpoch;
      map.forEach((id, v) {
        final m = Map<String, dynamic>.from(v as Map);
        final at = (m['at'] as num?)?.toInt() ?? now;
        _titles[id] = Map<String, String>.from(m['t'] as Map);
        _at[id] = at;
      });
      loaded = true;
      notifyListeners();
    } catch (_) {
      loaded = true;
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'parked_lessons',
        jsonEncode({
          for (final e in _titles.entries) e.key: {'t': e.value, 'at': _at[e.key] ?? 0},
        }),
      );
    } catch (_) {}
  }

  Future<void> park(String id, Map<String, String> title, {WidgetBuilder? builder}) async {
    _titles[id] = title;
    _at[id] = DateTime.now().millisecondsSinceEpoch;
    if (builder != null) _builders[id] = builder;
    notifyListeners();
    await _save();
  }

  Future<void> unpark(String id) async {
    if (!_titles.containsKey(id)) return;
    _titles.remove(id);
    _at.remove(id);
    _builders.remove(id);
    notifyListeners();
    await _save();
  }

  void setPending(String badge, int bonus, int seconds, [int firstBonus = 0]) {
    _pending = ChallengePending(badge, bonus, seconds, firstBonus);
  }

  ChallengePending takePending() {
    final p = _pending;
    _pending = const ChallengePending('', 0, 0, 0);
    return p;
  }
}
