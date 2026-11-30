import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/elapsed_timer.dart';
import 'challenge.dart';
import 'cheer.dart';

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
