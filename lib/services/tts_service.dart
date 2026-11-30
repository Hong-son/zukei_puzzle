import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ヒントを こえで よんで くれる。スマホに はいっている おんせい (Text-to-Speech) を つかう。
// にほんご・えいご・ベトナムご。じどうで よむ か どうかは ほぞん される。
class Tts extends ChangeNotifier {
  Tts._();
  static final Tts I = Tts._();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  bool autoRead = true;
  bool speaking = false;
  bool noVoice = false; // その ことばの こえが スマホに ない

  static String locale(String lang) => lang == 'ja' ? 'ja-JP' : (lang == 'en' ? 'en-US' : 'vi-VN');

  Future<void> init() async {
    if (_ready) return;
    _ready = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      autoRead = prefs.getBool('tts_auto') ?? true;
    } catch (_) {}
    try {
      _tts.setStartHandler(() {
        speaking = true;
        notifyListeners();
      });
      _tts.setCompletionHandler(() {
        speaking = false;
        notifyListeners();
      });
      _tts.setCancelHandler(() {
        speaking = false;
        notifyListeners();
      });
      _tts.setErrorHandler((_) {
        speaking = false;
        notifyListeners();
      });
      await _tts.setSpeechRate(kIsWeb ? 0.9 : 0.42); // こどもに あわせて ゆっくり
      await _tts.setPitch(1.1);
      await _tts.setVolume(1.0);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> setAuto(bool v) async {
    autoRead = v;
    notifyListeners();
    if (!v) await stop();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('tts_auto', v);
    } catch (_) {}
  }

  // 「こえに だす ための」 ぶんしょうに なおす。えもじ・きごう・ふりがな の かっこを とる。
  static String clean(String s, String lang) {
    var t = s;
    // 漢字《よみ》 -> よみ
    t = t.replaceAllMapped(RegExp(r'[一-鿿々]+《([^》]*)》'), (m) => m.group(1) ?? '');
    t = t.replaceAll(RegExp(r'[《》「」『』]'), '');
    // えもじ
    t = t.replaceAll(
        RegExp(r'[\u{1F000}-\u{1FFFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]', unicode: true), '');
    if (lang == 'ja') {
      t = t
          .replaceAll('−', 'ひく')
          .replaceAll('+', 'たす')
          .replaceAll('×', 'かける')
          .replaceAll('÷', 'わる')
          .replaceAll('＝', 'は')
          .replaceAll('=', 'は');
    }
    t = t.replaceAll(RegExp(r'[→←↑↓▲▼◀▶○●□■◇◆★☆※＊*]'), ' ');
    t = t.replaceAll('（', '、').replaceAll('）', '、').replaceAll('(', ', ').replaceAll(')', ', ');
    t = t.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    return t;
  }

  // よむ。こえが ない ときは false。
  Future<bool> speak(String text, String lang) async {
    await init();
    final t = clean(text, lang);
    if (t.isEmpty) return true;
    try {
      await _tts.stop();
      final loc = locale(lang);
      if (!kIsWeb) {
        final avail = await _tts.isLanguageAvailable(loc);
        if (!(avail == true || avail == 1)) {
          noVoice = true;
          notifyListeners();
          return false;
        }
      }
      noVoice = false;
      await _tts.setLanguage(loc);
      await _tts.speak(t);
      return true;
    } catch (_) {
      return true; // しずかに あきらめる
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    speaking = false;
    notifyListeners();
  }
}
