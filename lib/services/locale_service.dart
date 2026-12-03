import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleService extends ChangeNotifier {
  static String currentLang = 'ja'; // コンテキストが ない ところ (おしらせ) から つかう
  String _lang = 'ja';
  String get lang => _lang;

  LocaleService() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _lang = prefs.getString('language') ?? 'ja';
    currentLang = _lang;
    notifyListeners();
  }

  Future<void> setLang(String lang) async {
    _lang = lang;
    currentLang = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    notifyListeners();
  }

  String t(Map<String, String> map) {
    return map[_lang] ?? map['ja'] ?? '';
  }
}
