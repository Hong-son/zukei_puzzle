import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/elapsed_timer.dart';
import 'challenge.dart';
import 'cheer.dart';
import 'hint_tips.dart';

class RewardService extends ChangeNotifier {
  int _totalStars = 0;
  int get totalStars => _totalStars;

  RewardService() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _totalStars = prefs.getInt('total_stars') ?? 10;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_stars', _totalStars);
  }

  Future<void> addReward(int stars) async {
    _totalStars += stars;
    await _save();
    notifyListeners();
  }

  // ⭐を へらす。もっている かずより おおくは へらさない。へらした かずを かえす。
  Future<int> penalize(int amount) async {
    final d = amount > _totalStars ? _totalStars : amount;
    _totalStars -= d;
    await _save();
    notifyListeners();
    return d;
  }

  Future<bool> spendStars(int amount) async {
    if (_totalStars < amount) return false;
    _totalStars -= amount;
    await _save();
    notifyListeners();
    return true;
  }

  // ほし: もんだいの むずかしさ (1〜3) で きまる。 はじめから ごほうびが わかるので、まちがえても へらない。
  //  ・やさしい 2  ／ ふつう 4  ／ むずかしい 6
  //  ・「あとで ちょうせん」に しておいた もんだいを とけたら ボーナス +2
  //  ・1かいで せいかい したら ボーナス +1 (さきには おしえない)
  static int calcStars(int tries) {
    Cheer.cancel();
    if (HintLadder.revealedAnswer) {
      Challenge.I.setPending(HintLadder.penaltyCharged ? 'gaveup' : 'revealed', 0, TimeRecord.elapsedSeconds, 0);
      return 0; // こたえを そのまま 見た ときは ごほうび なし
    }
    final d = TimeRecord.currentDifficulty;
    var badge = d >= 3 ? 'hard' : '';
    var bonus = 0;
    if (Challenge.I.isParked(TimeRecord.currentId)) {
      bonus = Challenge.comebackBonus;
      badge = 'comeback';
    }
    final first = tries == 1 ? Challenge.firstTryBonus : 0; // 1かいで せいかい: おどろきの ボーナス
    Challenge.I.setPending(badge, bonus, TimeRecord.elapsedSeconds, first);
    return Challenge.rewardFor(d) + bonus + first;
  }
}
