import 'package:flutter/material.dart';
import 'progress_service.dart';
import 'kokugo_engine.dart';
import 'step9.dart';
import 'step10.dart';
import 'view_engine.dart';
import '../models/dice_lesson.dart';
import '../models/net_lesson.dart';
import '../models/mark_lesson.dart';
import '../models/hide_lesson.dart';
import '../models/back_lesson.dart';
import '../models/pick_lesson.dart';
import '../models/stack_lesson.dart';
import '../models/kokugo_lesson.dart';
import '../models/view_lesson.dart';
import '../screens/category_screen.dart';
import '../screens/calc_category_screen.dart';
import '../screens/calendar_category_screen.dart';
import '../screens/clock_category_screen.dart';
import '../screens/dice_category_screen.dart';
import '../screens/dotsquare_category_screen.dart';
import '../screens/flip_category_screen.dart';
import '../screens/fold_category_screen.dart';
import '../screens/half_category_screen.dart';
import '../screens/logic_category_screen.dart';
import '../screens/pyramid_category_screen.dart';
import '../screens/draw_outline_game_screen.dart';
import '../screens/calc_game_screen.dart';
import '../screens/calendar_game_screen.dart';
import '../screens/clock_game_screen.dart';
import '../screens/clock_span_screen.dart';
import '../screens/dice_game_screen.dart';
import '../screens/net_game_screen.dart';
import '../screens/mark_game_screen.dart';
import '../screens/hide_game_screen.dart';
import '../screens/back_game_screen.dart';
import '../screens/pick_game_screen.dart';
import '../screens/stack_game_screen.dart';
import '../screens/dotsquare_game_screen.dart';
import '../screens/flip_game_screen.dart';
import '../screens/fold_game_screen.dart';
import '../screens/half_game_screen.dart';
import '../screens/logic_game_screen.dart';
import '../screens/pyramid_game_screen.dart';
import '../screens/water_game_screen.dart';
import '../screens/shadow_game_screen.dart';
import '../screens/box_game_screen.dart';
import '../screens/blocks_game_screen.dart';
import '../screens/segbox_game_screen.dart';
import '../screens/kokugo_game_screen.dart';
import '../screens/kokugo_stroke_screen.dart';
import '../screens/kokugo_hantai_screen.dart';
import '../screens/kokugo_ruigi_screen.dart';
import '../screens/kokugo_idiom_screen.dart';
import '../screens/kokugo_word_screen.dart';
import '../screens/kokugo_narabe_screen.dart';
import '../screens/kokugo_bun_screen.dart';
import '../screens/kokugo_shiji_screen.dart';
import '../screens/kokugo_kakijun_screen.dart';
import '../screens/kokugo_shugo_screen.dart';
import '../screens/kokugo_dokkai_screen.dart';
import '../screens/kokugo_kanjipair_screen.dart';

// 🌙 の もんだいを、アプリを ひらきなおした あとでも「ID」から すぐ ひらく。
// (ぜんぶの もんだい = れいだい + じどう せいせい から さがす)
class LessonOpener {
  static const _diceKinds = ['dice', 'net', 'mark', 'hide', 'back', 'pick', 'stack', 'same', 'line', 'around'];

  static WidgetBuilder? builderFor(String id, ProgressService p) {
    try {
      return _find(id, p);
    } catch (_) {
      return null;
    }
  }

  static WidgetBuilder? _find(String id, ProgressService p) {
    final s9 = Step9.byId(id);
    if (s9 != null) return s9.builder;
    final s10 = Step10.byId(id);
    if (s10 != null) return s10.builder;
    for (final l in CategoryScreen.samples) {
      if (l.id == id) return (_) => DrawOutlineGameScreen(lesson: l);
    }
    for (final l in p.generated) {
      if (l.id == id) return (_) => DrawOutlineGameScreen(lesson: l);
    }
    for (final l in [...CalcCategoryScreen.samples, ...p.generatedCalcs]) {
      if (l.id == id) return (_) => CalcGameScreen(lesson: l);
    }
    for (final l in [...CalendarCategoryScreen.samples, ...p.generatedCalendars]) {
      if (l.id == id) return (_) => CalendarGameScreen(lesson: l);
    }
    for (final l in [...ClockCategoryScreen.samples, ...ClockCategoryScreen.spanSamples, ...p.generatedClocks]) {
      if (l.id == id) {
        return (_) => l.kind != 'hands' ? ClockSpanScreen(lesson: l) : ClockGameScreen(lesson: l);
      }
    }
    for (final kind in _diceKinds) {
      final List<dynamic> gen;
      switch (kind) {
        case 'net':
          gen = p.generatedNets;
          break;
        case 'mark':
          gen = p.generatedMarks;
          break;
        case 'hide':
          gen = p.generatedHides;
          break;
        case 'back':
          gen = p.generatedBacks;
          break;
        case 'pick':
          gen = p.generatedPicks;
          break;
        case 'stack':
        case 'same':
        case 'line':
        case 'around':
          gen = p.generatedStacks.where((l) => l.kind == kind).toList();
          break;
        default:
          gen = p.generatedDice;
      }
      for (final l in [...DiceCategoryScreen.samples(kind), ...gen]) {
        if ((l as dynamic).id == id) return (_) => _diceScreen(kind, l);
      }
    }
    for (final l in [...DotSquareCategoryScreen.samples, ...p.generatedDotSquares]) {
      if (l.id == id) return (_) => DotSquareGameScreen(lesson: l);
    }
    for (final l in [...FlipCategoryScreen.samples, ...p.generatedFlips]) {
      if (l.id == id) return (_) => FlipGameScreen(lesson: l);
    }
    for (final l in [...FoldCategoryScreen.samples, ...p.generatedFolds]) {
      if (l.id == id) return (_) => FoldGameScreen(lesson: l);
    }
    for (final l in [...HalfCategoryScreen.samples, ...p.generatedHalves]) {
      if (l.id == id) return (_) => HalfGameScreen(lesson: l);
    }
    for (final l in [...LogicCategoryScreen.samples, ...p.generatedLogics]) {
      if (l.id == id) return (_) => LogicGameScreen(lesson: l);
    }
    for (final l in [...PyramidCategoryScreen.samples, ...p.generatedPyramids]) {
      if (l.id == id) return (_) => PyramidGameScreen(lesson: l);
    }
    for (final kind in ViewEngine.kinds) {
      try {
        for (final l in [...ViewEngine.samples(kind), ...p.generatedViews.where((e) => e.kind == kind)]) {
          if (l.id == id) return (_) => _viewScreen(l);
        }
      } catch (_) {}
    }
    for (final kind in KokugoEngine.kinds) {
      try {
        for (final l in [...KokugoEngine.samples(kind), ...p.generatedKokugo.where((e) => e.kind == kind)]) {
          if (l.id == id) return (_) => _kokugoScreen(l);
        }
      } catch (_) {}
    }
    return null;
  }

  static Widget _diceScreen(String kind, dynamic lesson) {
    switch (kind) {
      case 'net':
        return NetGameScreen(lesson: lesson as NetLesson);
      case 'mark':
        return MarkGameScreen(lesson: lesson as MarkLesson);
      case 'hide':
        return HideGameScreen(lesson: lesson as HideLesson);
      case 'back':
        return BackGameScreen(lesson: lesson as BackLesson);
      case 'pick':
        return PickGameScreen(lesson: lesson as PickLesson);
      case 'stack':
      case 'same':
      case 'line':
      case 'around':
        return StackGameScreen(lesson: lesson as StackLesson);
      default:
        return DiceGameScreen(lesson: lesson as DiceLesson);
    }
  }

  static Widget _viewScreen(ViewLesson lesson) {
    if (lesson.kind == 'water') return WaterGameScreen(lesson: lesson);
    if (lesson.kind == 'box') return BoxGameScreen(lesson: lesson);
    if (lesson.kind == 'blocks') return BlocksGameScreen(lesson: lesson);
    if (lesson.kind == 'segbox') return SegBoxGameScreen(lesson: lesson);
    return ShadowGameScreen(lesson: lesson);
  }

  static Widget kokugoScreen(KokugoLesson lesson) => _kokugoScreen(lesson);

  static Widget _kokugoScreen(KokugoLesson lesson) {
    final k = lesson.kind;
    if (k == 'kanjipair') return KokugoKanjiPairScreen(lesson: lesson);
    if (k == 'dokkai') return KokugoDokkaiScreen(lesson: lesson);
    if (k == 'hitsujun') return KokugoStrokeScreen(lesson: lesson);
    if (k == 'hantai') return KokugoHantaiScreen(lesson: lesson);
    if (k == 'ruigi') return KokugoRuigiScreen(lesson: lesson);
    if (k == 'kanyou') return KokugoIdiomScreen(lesson: lesson);
    if (k == 'setsuzoku' || k == 'tsunagi' || k == 'doyomi' || k == 'kosoado') return KokugoWordScreen(lesson: lesson);
    if (k == 'narabe') return KokugoNarabeScreen(lesson: lesson);
    if (k == 'bunsaku') return KokugoBunScreen(lesson: lesson);
    if (k == 'shiji' || k == 'erabu') return KokugoShijiScreen(lesson: lesson);
    if (k == 'kakijun') return KokugoKakijunScreen(lesson: lesson);
    if (k == 'shugo') return KokugoShugoScreen(lesson: lesson);
    if (k == 'kotowaza') return KokugoWordScreen(lesson: lesson);
    return KokugoGameScreen(lesson: lesson);
  }
}
