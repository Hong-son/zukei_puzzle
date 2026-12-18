import 'package:flutter/material.dart';
import '../models/kokugo_lesson.dart';
import '../widgets/hint_dialog.dart';
import 'hint_tips.dart';
import 'kokugo_engine.dart';
import 'kokugo_hints_dict.dart';
import 'stroke_data.dart';

// 国語の「むりょうヒント」を、もんだい 1つ1つの なかみから つくる。
// こたえは いわない。「かんがえかた」と「その もんだい だけの てがかり」を みせる。
class KokugoHintGen {
  static String _s(String lang, String ja, String en, String vi) => lang == 'en' ? en : (lang == 'vi' ? vi : ja);

  // 'ja|en|vi' の じしょの 1ぎょうから、ことばを えらぶ
  static String _pick(String lang, String packed) {
    final v = packed.split('|');
    if (lang == 'en' && v.length > 1) return v[1];
    if (lang == 'vi' && v.length > 2) return v[2];
    return v[0];
  }

  static bool _isKanji(String c) {
    if (c.isEmpty) return false;
    final u = c.codeUnitAt(0);
    return u >= 0x4E00 && u <= 0x9FFF;
  }

  static bool _isHira(String c) {
    if (c.isEmpty) return false;
    final u = c.codeUnitAt(0);
    return u >= 0x3041 && u <= 0x309F;
  }

  static String _plain(String s) => s.replaceAll(RegExp(r'《[^》]*》'), '').replaceAll('\n', ' ').trim();

  static String _hira(String s) {
    final b = StringBuffer();
    for (final u in s.codeUnits) {
      if (u >= 0x30A1 && u <= 0x30F6) {
        b.writeCharCode(u - 0x60);
      } else {
        b.writeCharCode(u);
      }
    }
    return b.toString();
  }

  static int _blankIndex(KokugoItem it) {
    for (var i = 0; i < it.parts.length; i++) {
      if (it.parts[i].blank) return i;
    }
    return -1;
  }

  static String _before(KokugoItem it) {
    final bi = _blankIndex(it);
    final b = StringBuffer();
    for (var i = 0; i < (bi < 0 ? it.parts.length : bi); i++) {
      b.write(_plain(it.parts[i].text));
    }
    return b.toString();
  }

  static String _after(KokugoItem it) {
    final bi = _blankIndex(it);
    final b = StringBuffer();
    for (var i = bi + 1; i < it.parts.length; i++) {
      if (bi >= 0) b.write(_plain(it.parts[i].text));
    }
    return b.toString();
  }

  static String _trimComma(String s) => s.startsWith('、') ? s.substring(1) : s;

  // ---------- いりぐち ----------
  static String? itemHint(String lang, KokugoLesson l, KokugoItem it) {
    try {
      switch (l.kind) {
        case 'kaki':
        case 'doon':
          return _kaki(lang, it);
        case 'yomi':
          return _yomi(lang, it);
        case 'hantai':
          return _hantai(lang, it);
        case 'ruigi':
          return _ruigi(lang, it);
        case 'kanyou':
          return _kanyou(lang, it);
        case 'setsuzoku':
          return _setsu(lang, it);
        case 'tsunagi':
          return _tsunagi(lang, it);
        case 'kosoado':
          return _kosoado(lang, it);
        case 'doyomi':
          return _doyomi(lang, it);
        case 'kotowaza':
          return _koto(lang, it);
        case 'shugo':
          return _shugo(lang, it);
        case 'narabe':
          return _narabe(lang, it);
        case 'bunsaku':
          return _bun(lang, it);
        case 'shiji':
        case 'erabu':
          return _shiji(lang, it);
        case 'kakijun':
          return _kakijun(lang, it);
        case 'hitsujun':
          return _stroke(lang, it);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  // ヒントダイアログを ひらく。ヒントが つくれた ときだけ true。
  // skip = もう できている もんだいの ばんごう (0から)
  static bool show(BuildContext context, String lang, KokugoLesson l, {Set<int> skip = const <int>{}, int max = 3}) {
    final lines = <String>[];
    final seen = <String>{};
    var shown = 0;
    for (var i = 0; i < l.items.length && shown < max; i++) {
      if (skip.contains(i)) continue;
      final h = itemHint(lang, l, l.items[i]);
      if (h == null || h.trim().isEmpty) continue;
      if (!seen.add(h)) continue;
      final ls = h.split('\n').where((e) => e.trim().isNotEmpty).toList();
      var first = '${l.items[i].label} ${ls.first}';
      if (first.startsWith('（') && first.endsWith('）')) first = '$first。';
      lines.add(first);
      lines.addAll(ls.skip(1));
      shown++;
    }
    if (lines.isEmpty) return false;
    HintLadder.tipSeen = true;
    showDialog(context: context, builder: (_) => KidHintDialog(lang: lang, text: lines.join('\n')));
    return true;
  }

  // ---------- かん字を かこう / おなじ おとの かん字 ----------
  static String _shapeLines(String lang, String kanjiText) {
    final out = <String>[];
    final chars = kanjiText.split('');
    final ks = [for (final c in chars) if (_isKanji(c)) c];
    for (var i = 0; i < ks.length; i++) {
      final sh = KokugoHintDict.shape[ks[i]];
      if (sh == null) continue;
      final n = KokugoHintDict.strokes[ks[i]];
      final head = ks.length > 1
          ? _s(lang, '${i + 1}つめの かん字', 'Kanji ${i + 1}', 'Chữ Hán thứ ${i + 1}')
          : _s(lang, 'かたちの ヒント', 'Shape clue', 'Gợi ý hình dạng');
      final cnt = n == null ? '' : _s(lang, '（${n}かく）', ' ($n strokes)', ' ($n nét)');
      out.add('$head: ${_pick(lang, sh)}$cnt');
    }
    return out.join('\n');
  }

  static String? _kaki(String lang, KokugoItem it) {
    final bi = _blankIndex(it);
    if (bi < 0) return null;
    final b = it.parts[bi];
    final before = _before(it);
    final after = _after(it);
    final ul = it.parts.where((p) => p.underline).toList();
    final lines = <String>[];
    if (ul.isNotEmpty && b.text.isNotEmpty && b.text.split('').every(_isHira)) {
      return _feel(lang, it, bi);
    }
    if (ul.isNotEmpty) {
      // おなじ おとの かん字 (doon)
      final h = _plain(ul.first.text);
      // ぶんの じゅんばんで かん字の ばしょを しめす
      var sent = '';
      for (final p in it.parts) {
        if (p.blank) {
          sent += '【　】';
        } else if (p.underline) {
          sent += '【${_plain(p.text)}】';
        } else {
          sent += _plain(p.text);
        }
      }
      lines.add(_s(
          lang,
          '「${sent.replaceAll('【　】', '')}」の「$h」は、おなじ よみの かん字が いくつも あるよ。ぶんの いみを よく かんがえて えらぼう。',
          'Several kanji are read "$h". Think about the meaning of the sentence "${sent.replaceAll('【　】', '')}".',
          'Có nhiều chữ Hán đọc là "$h". Hãy nghĩ đến ý nghĩa của câu "${sent.replaceAll('【　】', '')}".'));
      final sl = _shapeLines(lang, b.text);
      if (sl.isNotEmpty) lines.add(sl);
      return lines.join('\n');
    }
    final hira = _hira(b.reads.join());
    lines.add(_s(
        lang,
        '「$before【$hira】$after」の 【　】を かん字で かこう。',
        'Write the kanji for 【$hira】 in 「$before【$hira】$after」.',
        'Viết chữ Hán cho 【$hira】 trong câu 「$before【$hira】$after」.'));
    final sl = _shapeLines(lang, b.text);
    if (sl.isNotEmpty) lines.add(sl);
    final hasHira = b.text.split('').any(_isHira);
    if (hasHira) {
      lines.add(_s(lang, 'ひらがなの「おくりがな」も わすれずに かこう。', 'Do not forget the hiragana okurigana.',
          'Đừng quên viết cả phần okurigana bằng hiragana.'));
    }
    return lines.join('\n');
  }

  // ---------- ことばを ふやそう (──せんの ときの 気もち) ----------
  static String? _feel(String lang, KokugoItem it, int bi) {
    final b = it.parts[bi];
    final first = bi > 0 ? _plain(it.parts[bi - 1].text) : '';
    final u = [for (final p in it.parts) if (p.underline) _plain(p.text)].join();
    var who = '';
    for (final p in it.parts) {
      final m = RegExp(r'（(.+?)の').firstMatch(p.text);
      if (m != null) who = m.group(1) ?? '';
    }
    final key = '$first${b.text}';
    final cue = KokugoHintDict.feel[key];
    final n = first.length + b.text.length;
    final lines = <String>[];
    final w = who.isEmpty ? '' : who;
    lines.add(_s(
        lang,
        '「$u」の とき、${w.isEmpty ? '' : '$wは '}どんな 気もちだったかな？ じぶんが おなじ ことを したと おもって かんがえよう。',
        'Think about how ${w.isEmpty ? 'the person' : w} felt at 「$u」. Imagine you did the same thing.',
        'Hãy nghĩ ${w.isEmpty ? 'nhân vật' : w} cảm thấy thế nào ở 「$u」. Hãy tưởng tượng mình cũng làm việc đó.'));
    if (cue != null) {
      lines.add(_s(lang, '「${_pick(lang, cue)}」気もちを あらわす ことばだよ。', 'The word means 「${_pick(lang, cue)}」.',
          'Từ này diễn tả cảm xúc: 「${_pick(lang, cue)}」.'));
    }
    lines.add(_s(lang, 'ひらがなで ぜんぶで ${n}もじ。さいしょの 1もじは「$first」だよ。', 'It has $n hiragana in total. The first letter is 「$first」.',
        'Từ có tất cả $n chữ hiragana. Chữ đầu là 「$first」.'));
    return lines.join('\n');
  }

  // ---------- かん字の よみ ----------
  static String? _yomi(String lang, KokugoItem it) {
    final bi = _blankIndex(it);
    if (bi < 0) return null;
    final b = it.parts[bi];
    final k = _plain(b.text);
    final before = _before(it);
    final after = _after(it);
    final lines = <String>[];
    lines.add(_s(lang, '「$before【$k】$after」の 【$k】は どう よむ？', 'How do you read 【$k】 in 「$before【$k】$after」?',
        'Chữ 【$k】 trong 「$before【$k】$after」 đọc thế nào?'));
    final prev = before.isEmpty ? '' : before.substring(before.length - 1);
    final next = after.isEmpty ? '' : after.substring(0, 1);
    const particles = ['の', 'に', 'を', 'は', 'が', 'で', 'と', 'も', 'へ', 'や'];
    if (_isKanji(prev) || _isKanji(next)) {
      lines.add(_s(
          lang,
          'となりに かん字が ある(じゅくご)ね。じゅくごは「おんよみ」(こえの よみ)の ことが おおいよ。(れいがいも ある)',
          'Another kanji is next to it (a compound). Compounds are often read with the on-reading. (There are exceptions.)',
          'Bên cạnh có chữ Hán khác (từ ghép). Từ ghép thường đọc theo âm on. (Có ngoại lệ.)'));
    } else if (_isHira(next) && !particles.contains(next)) {
      lines.add(_s(
          lang,
          'かん字の あとに ひらがなが つづくね。ひらがなが つく ときは「くんよみ」(ことばの よみ)が おおいよ。',
          'Hiragana follows the kanji. That often means the kun-reading.',
          'Sau chữ Hán có hiragana. Thường là âm kun.'));
    } else {
      lines.add(_s(
          lang,
          'ことばの いみを かんがえて、「くんよみ」(ことばの よみ)か「おんよみ」(こえの よみ)かを きめよう。',
          'Think about the word and decide between the kun-reading and the on-reading.',
          'Hãy nghĩ về nghĩa của từ rồi chọn âm kun hoặc âm on.'));
    }
    var cands = KokugoEngine.yomiCandidates(k);
    if (cands.isEmpty) cands = KokugoHintDict.yomiExtra[k] ?? const <String>[];
    if (cands.length >= 2) {
      lines.add(_s(lang, '「$k」の よみかたの なかま:「${cands.join('・')}」', 'Readings of $k: 「${cands.join('・')}」',
          'Các cách đọc của $k: 「${cands.join('・')}」'));
    }
    return lines.join('\n');
  }

  // ---------- はんたいの いみの かん字 ----------
  static String? _hantai(String lang, KokugoItem it) {
    final bi = _blankIndex(it);
    if (bi < 0) return null;
    final b = it.parts[bi];
    final reading = b.reads.isEmpty ? '' : b.reads.first;
    final m = KokugoHintDict.hantai[b.text];
    final lines = <String>[];
    if (m != null) {
      lines.add(_s(
          lang,
          'ふたつの かん字の いみは「${_pick(lang, m)}」。ワクの なかから この いみの かん字を さがそう。',
          'The two kanji mean 「${_pick(lang, m)}」. Look for them in the box.',
          'Hai chữ Hán có nghĩa 「${_pick(lang, m)}」. Hãy tìm chúng trong khung.'));
    } else {
      lines.add(_s(lang, 'はんたいの いみの かん字を 2つ、ワクの なかから さがそう。', 'Find two kanji with opposite meanings in the box.',
          'Tìm hai chữ Hán trái nghĩa trong khung.'));
    }
    if (reading.isNotEmpty) {
      lines.add(_s(
          lang,
          'よみは「$reading」。はじめの おとが ひとつめの かん字の よみだよ。',
          'The reading is 「$reading」. The first sound belongs to the first kanji.',
          'Cách đọc là 「$reading」. Âm đầu là cách đọc của chữ Hán thứ nhất.'));
    }
    return lines.join('\n');
  }

  // ---------- にた いみの ことば ----------
  static String _pos(String lang, String w) {
    if (w.endsWith('する') || (w.isNotEmpty && 'うくぐすつぬぶむる'.contains(w.substring(w.length - 1)) && !w.endsWith('い'))) {
      return _s(lang, 'うごきを あらわす ことば', 'a word for an action', 'từ chỉ hành động');
    }
    if (w.endsWith('い')) return _s(lang, 'ようすを あらわす ことば(〜い)', 'a describing word (-i)', 'từ chỉ trạng thái (〜い)');
    if (w.endsWith('な')) return _s(lang, 'ようすを あらわす ことば(〜な)', 'a describing word (-na)', 'từ chỉ trạng thái (〜な)');
    return '';
  }

  static String? _ruigi(String lang, KokugoItem it) {
    final bl = it.parts.where((p) => p.blank).toList();
    if (bl.length < 2) return null;
    final a = bl[0].text;
    final c = bl[1].text;
    String? mean;
    for (final e in KokugoHintDict.ruigi) {
      if ((e[0] == a && e[1] == c) || (e[0] == c && e[1] == a)) {
        mean = _s(lang, e[2], e[3], e[4]);
        break;
      }
    }
    final lines = <String>[];
    if (mean != null) {
      lines.add(_s(lang, 'この ふたつは「$mean」という いみの ことばだよ。', 'These two words mean 「$mean」.',
          'Hai từ này có nghĩa 「$mean」.'));
    } else {
      lines.add(_s(lang, 'おなじ いみの ことばを 2つ ワクの なかから さがそう。', 'Find two words with the same meaning in the box.',
          'Tìm hai từ cùng nghĩa trong khung.'));
    }
    final pos = _pos(lang, a);
    if (pos.isNotEmpty) {
      lines.add(_s(lang, 'ふたつとも「$pos」の なかま。おなじ なかまの ことばを さがそう。',
          'Both are $pos. Look for words of the same kind.', 'Cả hai đều là $pos. Hãy tìm từ cùng loại.'));
    }
    return lines.join('\n');
  }

  // ---------- かんようく ----------
  static String? _kanyou(String lang, KokugoItem it) {
    final bi = _blankIndex(it);
    if (bi < 0) return null;
    final b = it.parts[bi];
    final before = _before(it);
    final after = _after(it);
    final hira = b.reads.isEmpty ? '' : b.reads.first;
    final lines = <String>[];
    lines.add(_s(lang, '「$before（　）$after」の（　）には、からだの ぶぶんの ことばが はいるよ。',
        'A body part goes in 「$before(　)$after」.', 'Một bộ phận cơ thể điền vào 「$before(　)$after」.'));
    final m = it.extra['m'];
    if (m is String && m.isNotEmpty && lang == 'ja') {
      lines.add('いみ:「$m」');
    }
    final cue = KokugoHintDict.body[hira];
    if (cue != null) {
      lines.add(_s(lang, 'ヒント:「${_pick(lang, cue)}」は からだの どこ？', 'Clue: which body part is 「${_pick(lang, cue)}」?',
          'Gợi ý: bộ phận nào là 「${_pick(lang, cue)}」?'));
    }
    if (hira.isNotEmpty) {
      lines.add(_s(lang, 'ひらがなで ${hira.length}もじだよ。', '${hira.length} hiragana letters.', '${hira.length} chữ hiragana.'));
    }
    return lines.join('\n');
  }

  // ---------- あてはまる ことば ----------
  static String _relation(String lang, String ans, String s1, String s2) {
    final a = s1.isEmpty ? '' : '「$s1」';
    final c = s2.isEmpty ? '' : '「$s2」';
    switch (ans) {
      case 'なぜなら':
        return _s(lang, '$a の あとの $c は、まえの ことの「りゆう」を いっているね。', 'The second part gives the reason for the first.',
            'Vế sau nêu "lý do" của vế trước.');
      case 'それとも':
      case 'または':
        return _s(lang, '$a と $c の どちらかを「えらぶ」ぶんだね。', 'It is a choice between the two.', 'Đây là câu "chọn một trong hai".');
      case 'だから':
      case 'それで':
        return _s(lang, 'まえの ことが「げんいん」で、あとの ことが「けっか」に なっているね。',
            'The first part is the cause and the second is the result.', 'Vế trước là "nguyên nhân", vế sau là "kết quả".');
      case 'けれども':
      case 'しかし':
      case 'でも':
      case 'ところが':
        return _s(lang, 'まえと あとで はなしが「ぎゃく」(おもった ことと はんたい)に なっているね。',
            'The second part goes against what you would expect from the first.', 'Vế sau "ngược" với điều mong đợi từ vế trước.');
      case 'そして':
      case 'それから':
      case 'そのうえ':
        return _s(lang, 'まえの ことに つづけて、つぎの ことを「つけくわえて」いるね。',
            'The second part adds to or follows the first.', 'Vế sau "bổ sung" hoặc nối tiếp vế trước.');
    }
    return '';
  }

  static String? _setsu(String lang, KokugoItem it) {
    final bi = _blankIndex(it);
    if (bi < 0) return null;
    final ans = it.parts[bi].reads.isEmpty ? '' : it.parts[bi].reads.first;
    final before = _before(it).trim();
    final after = _trimComma(_after(it).trim());
    final lines = <String>[];
    if (ans == 'まだ' || ans == 'もう') {
      lines.add(_s(lang, '「$before（　）$after」を よんでみよう。', 'Read 「$before(　)$after」 aloud.', 'Hãy đọc to 「$before(　)$after」.'));
      final neg = after.contains('ない') || after.contains('ません');
      if (neg) {
        lines.add(_s(lang, 'ぶんの おわりに「ない・ません」が あるね。「〜ない」と セットで つかう ことばは どっち？',
            'The sentence ends with a negative. Which word goes together with a negative?', 'Cuối câu có dạng phủ định. Từ nào đi cùng phủ định?'));
      } else {
        lines.add(_s(lang, 'ぶんの おわりは「〜た」(おわった ことば)だね。もう おわった ことを いう ことばは どっち？',
            'The sentence ends in the past form. Which word says it is already done?', 'Câu kết thúc ở thì quá khứ. Từ nào nói việc đã xong rồi?'));
      }
      return lines.join('\n');
    }
    final adv = KokugoHintDict.adverb[ans];
    if (adv != null) {
      lines.add(_s(lang, '「$before（　）$after」の（　）に はいる ことばを さがそう。',
          'Find the word for 「$before(　)$after」.', 'Tìm từ điền vào 「$before(　)$after」.'));
      lines.add(_s(lang, 'ここは「${_pick(lang, adv)}」を あらわす ことばが はいるよ。', 'It should mean 「${_pick(lang, adv)}」.',
          'Từ cần điền mang nghĩa 「${_pick(lang, adv)}」.'));
      return lines.join('\n');
    }
    final rel = _relation(lang, ans, before, after);
    if (rel.isEmpty) return null;
    lines.add(_s(lang, '「$before」と「$after」を くらべよう。', 'Compare 「$before」 and 「$after」.', 'So sánh 「$before」 và 「$after」.'));
    lines.add(rel);
    return lines.join('\n');
  }

  static String? _tsunagi(String lang, KokugoItem it) {
    final bi = _blankIndex(it);
    if (bi < 0) return null;
    final ans = it.parts[bi].reads.isEmpty ? '' : it.parts[bi].reads.first;
    final s1 = _before(it).trim();
    final s2 = _trimComma(_after(it).trim());
    final rel = _relation(lang, ans, s1, s2);
    if (rel.isEmpty) return null;
    return '${_s(lang, '①「$s1」 ②「$s2」 を くらべよう。', 'Compare (1) 「$s1」 and (2) 「$s2」.', 'So sánh (1) 「$s1」 và (2) 「$s2」.')}\n$rel';
  }

  static String? _kosoado(String lang, KokugoItem it) {
    final bi = _blankIndex(it);
    if (bi < 0) return null;
    final ans = it.parts[bi].reads.isEmpty ? '' : it.parts[bi].reads.first;
    final before = _before(it);
    final after = _after(it);
    final lines = <String>[];
    lines.add(_s(lang, '「$before（　）$after」の（　）に はいる ことばは?', 'What goes in 「$before(　)$after」?', 'Điền từ nào vào 「$before(　)$after」?'));
    switch (ans) {
      case 'この':
        lines.add(_s(lang, 'この ぶんは「じぶんの ちかく」に ある ものを いっているよ。', 'The thing is near the speaker.', 'Vật này ở gần người nói.'));
        break;
      case 'その':
        lines.add(_s(lang, 'この ぶんは「あいて(あなた・きみ)の ちかく」に ある ものを いっているよ。',
            'The thing is near the listener.', 'Vật này ở gần người nghe.'));
        break;
      case 'あの':
        lines.add(_s(lang, 'この ぶんは「とおく」に ある ものを いっているよ。', 'The thing is far from both people.', 'Vật này ở xa cả hai người.'));
        break;
      case 'どの':
        lines.add(_s(lang, 'この ぶんは「どれか わからない」ので たずねているよ。', 'The speaker is asking which one it is.',
            'Người nói đang hỏi "cái nào".'));
        break;
      default:
        return null;
    }
    lines.add(_s(lang, 'きまり: こ＝じぶんの ちかく、そ＝あいての ちかく、あ＝とおく、ど＝しつもん', 'Rule: ko = near me, so = near you, a = far, do = question',
        'Quy tắc: ko = gần tôi, so = gần bạn, a = xa, do = câu hỏi'));
    return lines.join('\n');
  }

  static String? _doyomi(String lang, KokugoItem it) {
    if (it.parts.isEmpty) return null;
    final reading = _plain(it.parts.first.text);
    final any = it.extra['any'];
    final ks = <String>[];
    if (any is List) {
      for (final e in any) {
        ks.add(e.toString());
      }
    }
    if (ks.isEmpty) return null;
    final meanings = <String>[];
    for (final k in ks) {
      final m = KokugoHintDict.doyomi[k];
      if (m != null) meanings.add('「${_pick(lang, m)}」');
    }
    final lines = <String>[];
    lines.add(_s(lang, '「$reading」と よむ かん字は ${ks.length}つ あるよ。(どちらの じゅんばんでも OK)',
        'There are ${ks.length} kanji read "$reading" (any order).', 'Có ${ks.length} chữ Hán đọc là "$reading" (thứ tự nào cũng được).'));
    if (meanings.length == ks.length) {
      lines.add(_s(lang, 'いみは ${meanings.join('、')} だよ。', 'Their meanings: ${meanings.join(', ')}.', 'Nghĩa của chúng: ${meanings.join(', ')}.'));
    }
    return lines.join('\n');
  }

  static String? _koto(String lang, KokugoItem it) {
    final bi = _blankIndex(it);
    if (bi < 0) return null;
    final name = _plain(it.parts[bi].text);
    final lines = <String>[];
    final e = it.extra['e'];
    if (e is String && e.isNotEmpty) {
      lines.add(_s(lang, 'えを 見よう $e。この えに かかれている ものが ことわざの なかに でてくるよ。',
          'Look at the picture $e. The things drawn appear in the proverb.', 'Hãy nhìn hình $e. Những thứ trong hình xuất hiện trong câu tục ngữ.'));
    }
    lines.add(_s(lang, 'ことわざは ぜんぶで ${name.length}もじ。いみに あう ものを ワクの なかから ひとつずつ くらべよう。',
        'The proverb has ${name.length} characters. Compare each proverb in the box with the meaning.',
        'Câu tục ngữ có ${name.length} chữ. So sánh từng câu trong khung với ý nghĩa.'));
    return lines.join('\n');
  }

  // ---------- しゅごと じゅつご ----------
  static String? _shugo(String lang, KokugoItem it) {
    final segs = [for (final p in it.parts) _plain(p.text)].where((e) => e.isNotEmpty).toList();
    if (segs.length < 2) return null;
    final n = segs.length;
    var ha = 0;
    for (final s in segs) {
      if (s.endsWith('は') || s.endsWith('が') || s.endsWith('も')) ha++;
    }
    final q = segs.map((e) => '「$e」').join('');
    final lines = <String>[];
    lines.add(_s(lang, '${n}つの ぶんせつ: $q', '$n phrases: $q', '$n cụm: $q'));
    lines.add(_s(lang, '「じゅつご」は「どうする・どんなだ・なんだ」を いう ことば。ぶんの いちばん あとに あることが おおいよ。',
        'The predicate says what someone does, what it is like, or what it is. It is often at the end.',
        'Vị ngữ nói "làm gì / như thế nào / là gì", thường ở cuối câu.'));
    lines.add(_s(lang, '「しゅご」は じゅつごに「だれが・なにが」と きいて さがそう。「は・が・も」が ついた ぶんせつは ${ha}こ あるよ。',
        'Find the subject by asking "who or what?" about the predicate. $ha phrase(s) end with は, が or も.',
        'Tìm chủ ngữ bằng cách hỏi "ai / cái gì" với vị ngữ. Có $ha cụm kết thúc bằng は, が hoặc も.'));
    return lines.join('\n');
  }

  // ---------- ぶんを つくろう ----------
  static const List<String> _timeWords = ['きのう', 'あした', 'けさ', 'きょう', 'ゆうがた', 'よる', 'あさ', 'ひる', 'いま', 'ことし', 'らいしゅう', 'せんしゅう'];
  static const List<String> _howWords = ['いっしょに', 'ていねいに', 'ゆっくり', 'まいにち', 'はやく'];

  static String _narabeRole(String t) {
    if (_timeWords.contains(t)) return 'when';
    if (RegExp(r'(ました|ます|ません|です|でした|ている|ください|ましょう)$').hasMatch(t)) return 'do';
    if (_howWords.contains(t) || t.endsWith('く')) return 'how';
    if (t.endsWith('は') || t.endsWith('が') || t.endsWith('も')) return 'who';
    if (t.endsWith('と')) return 'with';
    if (t.endsWith('を')) return 'what';
    if (t.endsWith('で')) return 'where';
    if (t.endsWith('へ')) return 'goto';
    if (t.endsWith('に')) return 'to';
    return 'mod';
  }

  static String? _narabe(String lang, KokugoItem it) {
    final tiles = [for (var i = 1; i < it.parts.length; i++) _plain(it.parts[i].text)].where((e) => e.isNotEmpty).toList();
    if (tiles.length < 2) return null;
    final lines = <String>[];
    final seen = <String>{};
    for (final t in tiles) {
      final r = _narabeRole(t);
      if (r == 'do' && seen.add('do')) {
        lines.add(_s(lang, 'ぶんの おわりは「どうした」を いう ことば(〜ました・〜ます)で おわるよ。',
            'The sentence ends with the word that says what happened.', 'Câu kết thúc bằng từ nói "đã làm gì".'));
      }
    }
    for (final t in tiles) {
      final r = _narabeRole(t);
      switch (r) {
        case 'when':
          lines.add(_s(lang, '「$t」は「いつ」を いう ことば。ぶんの はじめに おくと よいよ。', '"$t" says when. It fits at the start.',
              '"$t" nói "khi nào". Đặt ở đầu câu là hợp.'));
          break;
        case 'who':
          lines.add(_s(lang, '「$t」は「だれが(なにが)」を いう ことば。', '"$t" says who. It comes near the start.',
              '"$t" nói "ai". Thường đứng gần đầu câu.'));
          break;
        case 'with':
          lines.add(_s(lang, '「$t」は「だれと」を いう ことば。', '"$t" says with whom.', '"$t" nói "với ai".'));
          break;
        case 'where':
          lines.add(_s(lang, '「$t」は「どこで(なにで)」を いう ことば。', '"$t" says where or by what means.', '"$t" nói "ở đâu / bằng gì".'));
          break;
        case 'goto':
          lines.add(_s(lang, '「$t」は「どこへ」を いう ことば。', '"$t" says where to.', '"$t" nói "đến đâu".'));
          break;
        case 'to':
          lines.add(_s(lang, '「$t」は「だれに」を いう ことば。', '"$t" says to whom.', '"$t" nói "cho ai".'));
          break;
        case 'what':
          lines.add(_s(lang, '「$t」は「なにを」を いう ことば。うごきの ことばの まえに おくよ。', '"$t" says what. It goes before the action.',
              '"$t" nói "cái gì". Đặt trước từ chỉ hành động.'));
          break;
        case 'how':
          lines.add(_s(lang, '「$t」は「どのように」を いう ことば。', '"$t" says how.', '"$t" nói "như thế nào".'));
          break;
        case 'mod':
          lines.add(_s(lang, '「$t」は ことばを くわしく する ことば。くわしく したい ことばの すぐ まえに おこう。',
              '"$t" describes another word. Put it right before the word it describes.',
              '"$t" bổ nghĩa cho một từ. Đặt ngay trước từ mà nó bổ nghĩa.'));
          break;
      }
      if (lines.length >= 5) break;
    }
    lines.add(_s(lang, '「だれが → だれと → どこで → なにを → どうした」の じゅんだと ならべやすいよ。',
        'The order "who → with whom → where → what → did" is easy to follow.', 'Thứ tự "ai → với ai → ở đâu → cái gì → làm gì" dễ sắp xếp.'));
    return lines.join('\n');
  }

  // ---------- ことばを つかって ぶんを つくろう ----------
  static String? _bun(String lang, KokugoItem it) {
    if (it.parts.length < 3) return null;
    final a = _plain(it.parts[1].text);
    final b = _plain(it.parts[2].text);
    final ma = KokugoEngine.bunMeaning(a, lang);
    final mb = KokugoEngine.bunMeaning(b, lang);
    final lines = <String>[];
    if (ma.isNotEmpty && mb.isNotEmpty) {
      lines.add(_s(lang, '「$a」は「$ma」、「$b」は「$mb」の いみだよ。', '"$a" means 「$ma」 and "$b" means 「$mb」.',
          '"$a" nghĩa là 「$ma」, "$b" nghĩa là 「$mb」.'));
    } else {
      lines.add(_s(lang, '「$a」と「$b」の ふたつを つかって、ひとつの ぶんを つくろう。', 'Use both "$a" and "$b" in one sentence.',
          'Dùng cả "$a" và "$b" trong một câu.'));
    }
    lines.add(_s(lang, 'まず「いつ・だれが・どうした」を かんがえて、そこに ふたつの ことばを いれよう。',
        'First think "when, who, did what", then fit both words in.', 'Trước hết nghĩ "khi nào, ai, làm gì" rồi đưa hai từ vào.'));
    lines.add(_s(lang, 'ことばの カードの なかに、ぶんに ならない カードが 2まい まざって いるよ。「$a」と「$b」に つながる カードを えらぼう。',
        'Two of the cards do not belong in the sentence. Choose the cards that connect with 「$a」 and 「$b」.',
        'Có 2 thẻ không thuộc câu này. Hãy chọn các thẻ liên quan đến 「$a」 và 「$b」.'));
    lines.add(_s(lang, 'さいごは「。」の ついた カード。ならべおわったら、こえに だして よんで みよう。',
        'The last card is the one with 「。」. When done, read the sentence aloud.',
        'Thẻ cuối là thẻ có 「。」. Ghép xong hãy đọc to lên.'));
    return lines.join('\n');
  }

  // ---------- こそあど / あう ことばを えらぼう ----------
  static String? _shiji(String lang, KokugoItem it) {
    final bi = _blankIndex(it);
    if (bi < 0) return null;
    var pi = -1;
    for (var i = 0; i < it.parts.length; i++) {
      if (it.parts[i].underline) pi = i;
    }
    if (pi < 0) return null;
    final pron = _plain(it.parts[pi].text);
    final pre = StringBuffer();
    for (var i = 0; i < pi; i++) {
      pre.write(_plain(it.parts[i].text));
    }
    final post = StringBuffer();
    for (var i = pi + 1; i < bi; i++) {
      post.write(_plain(it.parts[i].text));
    }
    final opts = <String>[];
    final o = it.extra['opts'];
    if (o is List) {
      for (final e in o) {
        opts.add(e.toString());
      }
    }
    final lines = <String>[];
    if (pron.contains('（')) {
      lines.add(_s(lang, '「$pre（　）$post」に あう ことばを えらぼう。', 'Choose the word that fits 「$pre(　)$post」.',
          'Chọn từ phù hợp với 「$pre(　)$post」.'));
      final gl = <String>[];
      for (final w in opts) {
        final g = KokugoHintDict.adj[w];
        if (g != null) gl.add('$w＝${_pick(lang, g)}');
      }
      if (gl.isNotEmpty) {
        lines.add(_s(lang, 'えらぶ ことばの いみ: ${gl.join('、')}', 'Meanings: ${gl.join(', ')}', 'Nghĩa các từ: ${gl.join(', ')}'));
      }
      lines.add(_s(lang, 'ひとつずつ いれて、ぶんの いみが ぴったり あうか よんでみよう。', 'Try each word and read the sentence aloud.',
          'Thử từng từ rồi đọc to cả câu.'));
      return lines.join('\n');
    }
    final isPlace = pron.endsWith('こ');
    final kind = isPlace
        ? _s(lang, '「ばしょ」', 'a place', 'một địa điểm')
        : _s(lang, '「もの」(や 人)', 'a thing (or person)', 'một vật (hoặc người)');
    lines.add(_s(lang, '「$pron」は、まえの ぶんに でてきた ものを さしているよ。', '"$pron" points back to something in the earlier sentence.',
        '"$pron" chỉ vào thứ đã xuất hiện ở câu trước.'));
    lines.add(_s(lang, '「$pron」は $kind を さす ことば。', '"$pron" points to $kind.', '"$pron" chỉ $kind.'));
    final ptxt = post.toString().trim();
    lines.add(_s(lang, 'こうほを 1つずつ「$pron」に いれかえて、「${ptxt.isEmpty ? 'つづく ぶん' : ptxt}」と つながるか ためそう。',
        'Swap each candidate in for "$pron" and check that it fits the rest of the sentence.',
        'Thay lần lượt từng ứng viên vào "$pron" và kiểm tra xem có nối được với phần sau không.'));
    return lines.join('\n');
  }

  // ---------- ただしい かきじゅん ----------
  static List<int> _orderOf(List stages) {
    final out = <int>[];
    for (final st in stages) {
      for (final s in (st as List)) {
        final v = (s as num).toInt();
        if (!out.contains(v)) out.add(v);
      }
    }
    return out;
  }

  static String _strokeDesc(String lang, String k, int idx) {
    final data = kStrokeData[k];
    if (data == null || idx < 0 || idx >= data.length) return '';
    final p = data[idx];
    if (p.length < 4) return '';
    final x1 = p[0], y1 = p[1], x2 = p[p.length - 2], y2 = p[p.length - 1];
    final dx = x2 - x1, dy = y2 - y1;
    final mx = (x1 + x2) / 2, my = (y1 + y2) / 2;
    final adx = dx.abs(), ady = dy.abs();
    if (adx < 8 && ady < 8) return _s(lang, 'ちいさな てん', 'a small dot', 'một chấm nhỏ');
    if (adx > ady * 2) {
      final pos = my < 35 ? 'うえ' : (my > 65 ? 'した' : 'まんなか');
      final posE = my < 35 ? 'upper' : (my > 65 ? 'lower' : 'middle');
      final posV = my < 35 ? 'phía trên' : (my > 65 ? 'phía dưới' : 'ở giữa');
      return _s(lang, '$posの よこぼう', 'a $posE horizontal line', 'nét ngang $posV');
    }
    if (ady > adx * 2) {
      final pos = mx < 35 ? 'ひだり' : (mx > 65 ? 'みぎ' : 'まんなか');
      final posE = mx < 35 ? 'left' : (mx > 65 ? 'right' : 'center');
      final posV = mx < 35 ? 'bên trái' : (mx > 65 ? 'bên phải' : 'ở giữa');
      return _s(lang, '$posの たてぼう', 'a $posE vertical line', 'nét sổ $posV');
    }
    if (dx < 0) return _s(lang, 'ひだりしたへ はらう ななめの せん', 'a diagonal stroke going down-left', 'nét xiên đi xuống bên trái');
    return _s(lang, 'みぎしたへ むかう ななめの せん', 'a diagonal stroke going down-right', 'nét xiên đi xuống bên phải');
  }

  static String _ruleLine(String lang) => _s(
      lang,
      'きまり: ①うえから した ②ひだりから みぎ ③よこぼうと たてぼうが まじわる ときは よこが さき(れいがいも ある) ④まんなか → ひだり → みぎ(小・水 など)',
      'Rules: 1) top to bottom 2) left to right 3) when a horizontal and vertical cross, usually horizontal first (with exceptions) 4) center, then left, then right.',
      'Quy tắc: 1) từ trên xuống 2) từ trái sang phải 3) khi nét ngang và nét sổ cắt nhau thường viết nét ngang trước (có ngoại lệ) 4) giữa → trái → phải.');

  static String? _kakijun(String lang, KokugoItem it) {
    final k = it.extra['k'];
    final c = it.extra['c'];
    if (k is! String || c is! List || c.length < 2) return null;
    final a = _orderOf(c[0] as List);
    final b = _orderOf(c[1] as List);
    final lines = <String>[];
    var d = -1;
    for (var i = 0; i < a.length && i < b.length; i++) {
      if (a[i] != b[i]) {
        d = i;
        break;
      }
    }
    final total = KokugoHintDict.strokes[k] ?? (kStrokeData[k]?.length ?? 0);
    if (d >= 0) {
      lines.add(_s(lang, '「$k」は ぜんぶで ${total == 0 ? a.length : total}かく。ア と イは ${d + 1}かくめが ちがうよ。くらべてみよう。',
          '"$k" has ${total == 0 ? a.length : total} strokes. A and B differ at stroke ${d + 1}.',
          '"$k" có ${total == 0 ? a.length : total} nét. A và B khác nhau ở nét thứ ${d + 1}.'));
      final da = _strokeDesc(lang, k, a[d]);
      final db = _strokeDesc(lang, k, b[d]);
      if (da.isNotEmpty && db.isNotEmpty) {
        lines.add(_s(lang, '${d + 1}かくめ → ア:「$da」 イ:「$db」', 'Stroke ${d + 1} → A: 「$da」 B: 「$db」',
            'Nét ${d + 1} → A: 「$da」 B: 「$db」'));
      }
    } else {
      lines.add(_s(lang, '「$k」の かくすうは ${total == 0 ? a.length : total}かく。ア と イの ステップの かずを かぞえて、1ステップに 1かくずつ ふえているか 見よう。',
          '"$k" has ${total == 0 ? a.length : total} strokes. Count the steps in A and B; each step should add exactly one stroke.',
          '"$k" có ${total == 0 ? a.length : total} nét. Đếm số bước ở A và B; mỗi bước phải thêm đúng một nét.'));
    }
    lines.add(_ruleLine(lang));
    return lines.join('\n');
  }

  // ---------- かん字の ひつじゅん ----------
  static const Map<String, List<String>> _strokeNote = {
    '右': ['「右」と「左」は、ノ(ひだりばらい)と 一(よこ)の どちらを さきに かくかが ちがうよ。', 'In 右 and 左, the order of the slanting stroke and the horizontal stroke is different.', 'Ở 右 và 左, thứ tự nét phẩy và nét ngang khác nhau.'],
    '左': ['「左」と「右」は、ノ(ひだりばらい)と 一(よこ)の どちらを さきに かくかが ちがうよ。', 'In 左 and 右, the order of the slanting stroke and the horizontal stroke is different.', 'Ở 左 và 右, thứ tự nét phẩy và nét ngang khác nhau.'],
    '女': ['「女」は「く」に にた せんから はじまるよ。ノ と 一(よこ)は どちらが さきかな？', '女 starts with a stroke like the hiragana く. Which comes first: the slanting stroke or the horizontal one?', '女 bắt đầu bằng nét giống chữ く. Nét phẩy và nét ngang nét nào trước?'],
    '上': ['「上」は たてぼうと 2ほんの よこぼうが あるよ。みじかい よこ・ながい よこ・たてぼうの じゅんばんを かんがえよう。', '上 has one vertical and two horizontal lines. Think about the order of short line, long line and vertical.', '上 có một nét sổ và hai nét ngang. Hãy nghĩ thứ tự nét ngang ngắn, nét ngang dài và nét sổ.'],
    '下': ['「下」は よこぼう・たてぼう・ちょんの 3つ。うえから したへ かこう。', '下 has a horizontal, a vertical and a dot. Write from top to bottom.', '下 có nét ngang, nét sổ và chấm. Viết từ trên xuống.'],
    '先': ['「先」は うえの ぶぶんを かいてから、したの ひとあし(儿)を かくよ。ひだりの ノは どの ぶぶんの 1かくかな？', 'In 先, write the upper part first, then the legs (儿) at the bottom.', 'Ở 先, viết phần trên trước rồi đến phần chân người (儿) ở dưới.'],
  };

  static String? _stroke(String lang, KokugoItem it) {
    final k = it.extra['k'];
    if (k is! String) return null;
    final total = KokugoHintDict.strokes[k] ?? (kStrokeData[k]?.length ?? 0);
    final lines = <String>[];
    if (total > 0) {
      lines.add(_s(lang, '「$k」は ぜんぶで ${total}かく。', '"$k" has $total strokes in total.', '"$k" có tất cả $total nét.'));
    }
    final note = _strokeNote[k];
    if (note != null) {
      lines.add(lang == 'en' ? note[1] : (lang == 'vi' ? note[2] : note[0]));
    }
    lines.add(_ruleLine(lang));
    lines.add(_s(lang, 'いちばん はじめの せんから ゆびで じゅんに なぞって、あかい せんが なんばんめか かぞえよう。',
        'Trace each stroke in order with your finger and count which number the red stroke is.',
        'Dùng ngón tay tô từng nét theo thứ tự và đếm xem nét màu đỏ là nét thứ mấy.'));
    return lines.join('\n');
  }
}
