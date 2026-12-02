import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/hint_tips.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/challenge.dart';
import '../services/locale_service.dart';
import '../services/progress_service.dart';

String formatSeconds(int sec) {
  final m = (sec ~/ 60).toString().padLeft(2, '0');
  final s = (sec % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

class TimeResult {
  final int seconds;
  final int? previousBest; // null neu day la lan dau
  final bool isNewBest;
  const TimeResult(this.seconds, this.previousBest, this.isNewBest);
}

// Ghi lai thoi gian tu luc mo bai den luc tra loi dung; luu thoi gian tot nhat cua tung bai.
class TimeRecord {
  static DateTime? _start;
  static String? _lessonId;
  static int _difficulty = 1;

  // いま あそんでいる もんだいの けいか びょうすう / ID
  static int get elapsedSeconds => _start == null ? 0 : DateTime.now().difference(_start!).inSeconds;
  static String? get currentId => _lessonId;
  static int get currentDifficulty => _difficulty;

  static void begin(String? lessonId, {int difficulty = 1}) {
    _start = DateTime.now();
    _lessonId = lessonId;
    _difficulty = difficulty;
  }

  // Goi mot lan khi bai xong. Tra ve null neu khong co dong ho.
  static Future<TimeResult?> finish() async {
    final st = _start;
    final id = _lessonId;
    _start = null;
    _lessonId = null;
    if (st == null) return null;
    final sec = DateTime.now().difference(st).inSeconds;
    if (id == null) return TimeResult(sec, null, false);
    int? prev;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('best_times');
      final map = raw == null ? <String, dynamic>{} : Map<String, dynamic>.from(jsonDecode(raw) as Map);
      prev = map[id] as int?;
      if (HintLadder.revealedAnswer) return TimeResult(sec, prev, false);
      final isBest = prev == null || sec < prev;
      if (isBest) {
        map[id] = sec;
        await prefs.setString('best_times', jsonEncode(map));
      }
      return TimeResult(sec, prev, isBest);
    } catch (_) {
      return TimeResult(sec, prev, false);
    }
  }
}

// Dong ho dem thoi gian tu luc mo bai. Dung lai khi roi man hinh (vd. sang man hinh thuong).
class ElapsedTimer extends StatefulWidget {
  final String? lessonId;
  final Map<String, String>? title;
  final int difficulty;
  const ElapsedTimer({super.key, this.lessonId, this.title, this.difficulty = 1});

  @override
  State<ElapsedTimer> createState() => _ElapsedTimerState();
}

class _ElapsedTimerState extends State<ElapsedTimer> {
  // 時間は うらで はかるだけ。画面には 出さない (とけた あとの ごほうび画面で おしえる)。
  @override
  void initState() {
    super.initState();
    TimeRecord.begin(widget.lessonId, difficulty: widget.difficulty);
    HintLadder.reset();
  }

  // もどる ボタン: むずかしくて にげたくなった とき、ひとこと はげます。
  Future<void> _onBack() async {
    final id = widget.lessonId;
    final nav = Navigator.of(context);
    if (id == null) {
      nav.pop();
      return;
    }
    if (context.read<ProgressService>().completions(id) > 0) {
      nav.pop(); // もう とけた もんだいは じゆうに もどれる
      return;
    }
    final route = ModalRoute.of(context);
    final lang = context.read<LocaleService>().lang;
    final park = await showDialog<bool>(
      context: context,
      builder: (ctx) => _StayDialog(
        lang: lang,
        reward: Challenge.rewardFor(widget.difficulty),
        comeback: Challenge.I.isParked(id),
      ),
    );
    if (park != true) return;
    WidgetBuilder? b;
    if (route is MaterialPageRoute) b = route.builder;
    await Challenge.I.park(id, widget.title ?? {'ja': id, 'en': id, 'vi': id}, builder: b);
    if (mounted) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onBack();
      },
      child: Center(
        child: _rewardChip(),
      ),
    );
  }

  // この もんだいを とくと もらえる ほし (はじめから 見える)
  Widget _rewardChip() {
    final r = Challenge.rewardFor(widget.difficulty);
    final back = widget.lessonId != null && Challenge.I.isParked(widget.lessonId);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(16)),
      child: Text('🎁 ⭐$r${back ? '+${Challenge.comebackBonus}' : ''}',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFFE65100))),
    );
  }

}

class _StayDialog extends StatelessWidget {
  final String lang;
  final int reward;
  final bool comeback;
  const _StayDialog({required this.lang, required this.reward, required this.comeback});

  String _t(String ja, String en, String vi) => lang == 'ja' ? ja : (lang == 'en' ? en : vi);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFFFFDE7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🐻', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 4),
          Text(_t('あと ちょっと！ やって みよう？', 'Just a little more! Want to try?', 'Thêm chút nữa nhé! Thử tiếp nào?'),
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(14)),
            child: Text(
                _t('🎁 この もんだいを とくと ⭐$reward もらえるよ！', '🎁 Solve this to get ⭐$reward!', '🎁 Giải được bài này sẽ nhận ⭐$reward!'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFE65100))),
          ),
          const SizedBox(height: 8),
          Text(
              _t('むずかしい もんだいは、とけた とき いちばん うれしいよ ✨\nヒントも つかえるから だいじょうぶ！',
                  'Hard problems feel the best when you solve them ✨\nYou can use hints, so it\'s OK!',
                  'Bài khó là bài vui nhất khi giải được ✨\nCó gợi ý nên đừng lo!'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, height: 1.6)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, false),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(_t('💪 もうすこし がんばる', '💪 Keep trying', '💪 Cố thêm chút nữa'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context, true),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                side: const BorderSide(color: Color(0xFF7E57C2), width: 2),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(_t('🌙 あとで ちょうせん する', '🌙 Try again later', '🌙 Để lát nữa thử lại'),
                    style: const TextStyle(fontSize: 16, color: Color(0xFF5E35B1), fontWeight: FontWeight.bold)),
                Text(_t('あとで とけたら ⭐ボーナス +2！', 'Solve it later for ⭐ bonus +2!', 'Giải được sau sẽ nhận thêm ⭐ +2!'),
                    style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
