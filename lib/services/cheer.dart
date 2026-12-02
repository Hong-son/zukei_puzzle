import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'locale_service.dart';
import 'hint_tips.dart';

// まちがえた とき に でる「おうえん ふきだし」。
// じかんは ださない。「なんども ちょうせんして いる こと」を ほめる。
class Cheer {
  static OverlayEntry? _entry;
  static Timer? _show;
  static Timer? _hide;

  static const _ja = [
    ['🐻', 'おしい！ もういちど やってみよう！'],
    ['🔥', 'また ちょうせん してる！ それが いちばん すごいよ！'],
    ['🦉', '3かい ちょうせん！ ヒントを つかうのも かしこい やりかただよ'],
    ['💪', 'あきらめない きみは かっこいい！ もうすこしで とけるよ！'],
    ['🌟', 'まちがえた ぶんだけ あたまが つよくなって いるよ！'],
    ['🚀', 'ここまで がんばった きみなら きっと できる！'],
  ];
  static const _en = [
    ['🐻', 'So close! Try once more!'],
    ['🔥', 'You tried again! That is the best part!'],
    ['🦉', 'Third try! Using a hint is a smart way too!'],
    ['💪', 'Never giving up – so cool! Almost there!'],
    ['🌟', 'Every mistake makes your brain stronger!'],
    ['🚀', 'You got this – you have come so far!'],
  ];
  static const _vi = [
    ['🐻', 'Gần đúng rồi! Thử lại nào!'],
    ['🔥', 'Con lại thử tiếp rồi! Như vậy là tuyệt nhất!'],
    ['🦉', 'Thử lần 3 rồi! Dùng gợi ý cũng là cách làm thông minh đó!'],
    ['💪', 'Không bỏ cuộc, giỏi quá! Sắp được rồi!'],
    ['🌟', 'Mỗi lần sai là đầu óc con mạnh thêm một chút!'],
    ['🚀', 'Con đã cố gắng đến đây, chắc chắn làm được!'],
  ];

  static List<String> pick(String lang, int tries) {
    final l = lang == 'ja' ? _ja : (lang == 'en' ? _en : _vi);
    final i = tries <= 1 ? 0 : (tries <= 6 ? tries - 1 : 3 + tries % 3);
    return l[i];
  }

  // まちがえた とき。tries は これまでの こたえた かず。
  static void onWrong(BuildContext context, int tries) {
    HintLadder.onSubmit(tries);
    cancel();
    if (HintLadder.revealedAnswer) return; // こたえを 見た あとは おうえん しない
    final lang = context.read<LocaleService>().lang;
    final msg = pick(lang, tries);
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final top = MediaQuery.of(context).padding.top + kToolbarHeight + 6;
    // すこし まって から だす。せいかい した ときは cancel() で けす。
    _show = Timer(const Duration(milliseconds: 350), () {
      final e = OverlayEntry(
        builder: (_) => Positioned(
          top: top,
          left: 12,
          right: 12,
          child: IgnorePointer(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) => Opacity(
                    opacity: v.clamp(0.0, 1.0).toDouble(),
                    child: Transform.translate(offset: Offset(0, (1 - v) * -20), child: child),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFFFB300), width: 2.5),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3))],
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(msg[0], style: const TextStyle(fontSize: 34)),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(msg[1],
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF5D4037), height: 1.3)),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      _entry = e;
      overlay.insert(e);
      _hide = Timer(const Duration(milliseconds: 3200), cancel);
    });
  }

  static void cancel() {
    _show?.cancel();
    _hide?.cancel();
    _show = null;
    _hide = null;
    try {
      _entry?.remove();
    } catch (_) {}
    _entry = null;
  }
}
