import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/elapsed_timer.dart';
import 'package:provider/provider.dart';
import '../services/challenge.dart';
import '../services/reward_service.dart';

class RewardScreen extends StatefulWidget {
  final int tries;
  final int starsEarned;
  final VoidCallback? onNext;
  const RewardScreen({
    super.key,
    required this.tries,
    required this.starsEarned,
    this.onNext,
  });

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  late final Future<TimeResult?> _time;
  late final ChallengePending _ch;

  @override
  void initState() {
    super.initState();
    _ch = Challenge.I.takePending();
    _time = TimeRecord.finish();
    // 2かい まちがえても あきらめずに とけたら「ねばりスタンプ」
    if (widget.tries >= 3 && _ch.badge != 'revealed' && _ch.badge != 'gaveup') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _grantStamp());
    }
  }

  int _stampNo = 0;
  bool _stampBonus = false;

  Future<void> _grantStamp() async {
    final rs = context.read<RewardService>();
    final n = await Challenge.I.addNebari();
    final bonus = n % Challenge.nebariEvery == 0;
    if (bonus) await rs.addReward(Challenge.nebariBonus);
    if (!mounted) return;
    setState(() {
      _stampNo = n;
      _stampBonus = bonus;
    });
  }

  int get tries => widget.tries;
  int get starsEarned => widget.starsEarned;

  Map<String, dynamic> get rewardData {
    if (_ch.badge == 'gaveup') {
      return {'stamp': '📕', 'title': 'こたえを みて しまったね', 'sub': 'ためす まえに みたので ⭐が へったよ。\nこの レッスンは まだ「できた」に ならないよ。\nもういちど ちょうせん しよう！',
          'color': const Color(0xFF8D6E63)};
    } else if (_ch.badge == 'revealed') {
      return {'stamp': '📘', 'title': 'さいごまで やりとげたね！', 'sub': 'こたえを みたので ほしは ないよ。\nこの レッスンは まだ「できた」に ならないよ。\nもういちど ちょうせん しよう！',
          'color': const Color(0xFF607D8B)};
    } else if (_ch.badge == 'comeback') {
      return {'stamp': '🏆', 'title': 'さいちょうせん せいこう！', 'sub': 'ねかせて おいた もんだいを とけたよ！',
          'color': const Color(0xFF7E57C2)};
    } else if (_ch.badge == 'hard') {
      return {'stamp': '🏅', 'title': 'むずかしい もんだいを とけた！', 'sub': 'あきらめずに かんがえた きみの かちだよ！',
          'color': const Color(0xFFFB8C00)};
    }
    if (tries == 1) {
      return {'stamp': '🌟', 'title': 'かんぺき！', 'sub': 'いっかいで できたよ！',
          'color': const Color(0xFFFFD700)};
    } else if (tries == 2) {
      return {'stamp': '⭐', 'title': 'すごい！', 'sub': 'まちがえても もういちど ちょうせん できたね！',
          'color': const Color(0xFF4CAF50)};
    } else {
      return {'stamp': '💪', 'title': 'ねばりづよい！', 'sub': '$tries かい ちょうせんして とけたよ！ あきらめない ちからが すごい！',
          'color': const Color(0xFFEF6C00)};
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = rewardData;
    final color = r['color'] as Color;
    return Scaffold(
      backgroundColor: color,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(r['stamp'] as String, style: const TextStyle(fontSize: 110))
                  .animate()
                  .scale(
                      begin: const Offset(0, 0),
                      end: const Offset(1, 1),
                      duration: 600.ms,
                      curve: Curves.elasticOut),
              const SizedBox(height: 16),
              Text(r['title'] as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: Colors.white))
                  .animate()
                  .fadeIn(delay: 400.ms),
              const SizedBox(height: 6),
              Text(r['sub'] as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 17, color: Colors.white70))
                  .animate()
                  .fadeIn(delay: 600.ms),
              const SizedBox(height: 14),
              if (starsEarned > 0)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  starsEarned > 8 ? 8 : starsEarned,
                  (i) => const Icon(Icons.star, color: Colors.amber, size: 36)
                      .animate(delay: Duration(milliseconds: 700 + i * 200))
                      .scale(curve: Curves.elasticOut),
                ),
              ),
              const SizedBox(height: 6),
              if (starsEarned > 0)
              Text('+$starsEarned ⭐ もらったよ！',
                      style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold))
                  .animate()
                  .fadeIn(delay: 800.ms),
              if (_ch.firstBonus > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('✨ 1かいで せいかい ボーナス ⭐+${_ch.firstBonus} も ふくむよ！',
                          style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold))
                      .animate()
                      .fadeIn(delay: 900.ms),
                ),
              if (_ch.bonus > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('🌙 さいちょうせん ボーナス ⭐+${_ch.bonus} も ふくむよ！',
                          style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold))
                      .animate()
                      .fadeIn(delay: 900.ms),
                ),
              if (_stampNo > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      _stampBonus
                          ? '🎉 ねばりスタンプが ${Challenge.nebariEvery}こ たまった！ ⭐+${Challenge.nebariBonus} ボーナス！'
                          : '💪 ねばりスタンプ ${_stampNo}こめ！ あと ${Challenge.nebariEvery - _stampNo % Challenge.nebariEvery}こで ⭐+${Challenge.nebariBonus}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ).animate().fadeIn(delay: 300.ms).scale(curve: Curves.elasticOut),
                ),
              const SizedBox(height: 14),
              FutureBuilder<TimeResult?>(
                future: _time,
                builder: (context, snap) {
                  final t = snap.data;
                  if (t == null) return const SizedBox(height: 0);
                  final String bestLine;
                  if (t.isNewBest && t.previousBest != null) {
                    bestLine = '🏆 ベストタイム こうしん！（まえ ${formatSeconds(t.previousBest!)}）';
                  } else if (t.isNewBest) {
                    bestLine = '🏆 はじめての きろく！';
                  } else if (t.previousBest != null) {
                    bestLine = '🏆 ベスト ${formatSeconds(t.previousBest!)}';
                  } else {
                    bestLine = '';
                  }
                  return Column(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.timer, color: Colors.white, size: 26),
                        const SizedBox(width: 6),
                        Text('かかった じかん  ${formatSeconds(t.seconds)}',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                      ]),
                    ),
                    if (bestLine.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(bestLine,
                          style: const TextStyle(
                              fontSize: 15, color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ]);
                },
              ).animate().fadeIn(delay: 900.ms),
              const SizedBox(height: 28),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.list),
                    label: const Text('もんだいの いちらんへ',
                        style: TextStyle(fontSize: 16)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: color,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.popUntil(context, (route) => route.isFirst),
                    icon: const Icon(Icons.home),
                    label: const Text('ホームへもどる',
                        style: TextStyle(fontSize: 16)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 2),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 1000.ms),
            ],
          ),
        ),
      ),
    );
  }
}
