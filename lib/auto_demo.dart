import 'package:shared_preferences/shared_preferences.dart';

/// ═══════════════════════════════════════════════════════════════════
///  ФЛАГ ОБУЧЕНИЯ  ·  window_calc_intro_seen
///  Обучение (авто-проход мастера) показывается при первом входе.
///  Смотрел или пропустил — флаг в shared_preferences, второй раз не мешает.
///  Повторно обучение открывается кнопкой «ИНСТРУКЦИЯ» на заставке.
/// ═══════════════════════════════════════════════════════════════════
class AutoDemo {
  static const String _key = 'window_calc_intro_seen';

  /// Смотрел ли замерщик обучение.
  static Future<bool> seen() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_key) ?? false;
  }

  /// Отметить обучение просмотренным.
  static Future<void> markSeen() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_key, true);
  }
}
