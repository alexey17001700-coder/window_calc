import 'package:flutter/material.dart';

import 'theme.dart';
import 'screen_flash.dart';

/// ═══════════════════════════════════════════════════════════════════
///  ШАГ «СМЕТА»  ·  v3.4.27
///  Прайс + автоматический расчёт стоимости замера.
///  Считаем по площади изделия (м²), погонным метрам (м.п.)
///  и площади обработки. Все цены — в одном месте, в классе PriceBook.
///  Поменять прайс можно здесь, больше нигде править не нужно.
/// ═══════════════════════════════════════════════════════════════════

/// Валюта сметы. Для тенге поставь '₸'.
const String kCurrency = '₽';

/// ПРАЙС. Единственное место, где живут цены.
class PriceBook {
  /// Базовая цена изделия за м² по типу окна.
  static const Map<String, double> windowPerM2 = {
    'ОДНОСТВОРЧАТОЕ': 13000,
    'ДВУХСТВОРЧАТОЕ': 14500,
    'ТРЁХСТВОРЧАТОЕ': 15500,
    'ФИГУРНОЕ': 13000,
    'БАЛКОННЫЙ БЛОК': 15000,
  };

  /// Если тип окна неизвестен — считаем по этой цене.
  static const double windowDefaultPerM2 = 13000;

  /// Надбавка за фигурное изделие (арка, абрис, радиус), доля от изделия.
  static const double figuredMarkup = 0.35;

  /// Надбавка за стеклопакет, ₽/м² (двухкамерный — база, надбавка 0).
  static const double glassDouble = 0;
  static const double glassEnergy = 1800;
  static const double glassMulti = 2400;
  static const double glassSun = 2200;

  /// Надбавка за ТОЛЩИНУ ПРОФИЛЯ (рамы), ₽/м².
  /// 60 мм — стандарт (надбавки нет), 70 мм — тёплый профиль.
  static const double profile60PerM2 = 0;
  static const double profile70PerM2 = 1200;

  /// Надбавка за НАЗВАНИЕ ПРОФИЛЯ (марку), ₽/м².
  /// ⚠️ ВСЕ ЦИФРЫ — ВРЕМЕННЫЕ ЗАГЛУШКИ. Реальные цены Босс задаст
  /// в меню настроек ценника. Ключ = название марки в дереве.
  static const Map<String, double> brandPerM2 = {
    'REHAU': 3000,
    'VEKA': 2800,
    'KBE': 2600,
    'SALAMANDER': 3400,
    'NOVOTEX': 2000,
    'ALUPLAST': 2200,
    'МОНБЛАН': 1800,
    'ПРОПЛЕКС': 2400,
    'ПЛАФЕН': 1600,
    'INNOVA D-LINE': 1500,
  };

  /// Шаг премиальности по ТОЛЩИНЕ СЕРИИ, ₽/м² за каждый мм свыше 70.
  /// ⚠️ ЗАГЛУШКА.
  static const double premiumPerMm = 220;

  /// Порог, с которого серия считается премиальной (мм).
  static const int premiumFromMm = 75;

  /// Комплектация.
  static const double sillPerM = 1400; // подоконник, ₽/м.п.
  static const double ebbPerM = 1200; // отлив, ₽/м.п.
  static const double nashPerM = 50; // нащельник, ₽/м.п.
  static const double jointPlankPerM = 50; // соединитель Н-образный, ₽/м.п.
  static const double jointBonePerM = 500; // кость соединительная, ₽/м.п.
  static const double slopePerM = 900; // откосы, ₽/м.п.
  static const double psuPerM = 250; // ПСУЛ, ₽/м.п. (старое поле, в смете не используется)
  static const double psuPerRoll = 1500; // ПСУЛ, ₽/рулон (6 м)
  static const double abrisPerRoll = 3000; // абрис, ₽/рулон (21 м)
  static const double strippingPerM2 = 400; // отмазка, ₽/м² (одна сторона)

  /// Монтаж и доставка.
  static const double installPerM2 = 2500;
  static const double installMin = 3500;
  static const double delivery = 1500;
}

/// ПРАЙС ОДНОГО АДРЕСАТА. Те же числа, что в PriceBook, но СВОИ
/// у замерщика, клиента и монтажника. Хранится в настройках.
class PriceBookData {
  const PriceBookData({
    this.windowPerM2 = PriceBook.windowPerM2,
    this.windowDefaultPerM2 = PriceBook.windowDefaultPerM2,
    this.figuredMarkup = PriceBook.figuredMarkup,
    this.glassEnergy = PriceBook.glassEnergy,
    this.glassMulti = PriceBook.glassMulti,
    this.glassSun = PriceBook.glassSun,
    this.profile70PerM2 = PriceBook.profile70PerM2,
    this.brandPerM2 = PriceBook.brandPerM2,
    this.premiumPerMm = PriceBook.premiumPerMm,
    this.premiumFromMm = PriceBook.premiumFromMm,
    this.sillPerM = PriceBook.sillPerM,
    this.ebbPerM = PriceBook.ebbPerM,
    this.nashPerM = PriceBook.nashPerM,
    this.slopePerM = PriceBook.slopePerM,
    this.psuPerM = PriceBook.psuPerM,
    this.psuPerRoll = PriceBook.psuPerRoll,
    this.abrisPerRoll = PriceBook.abrisPerRoll,
    this.strippingPerM2 = PriceBook.strippingPerM2,
    this.installPerM2 = PriceBook.installPerM2,
    this.installMin = PriceBook.installMin,
    this.delivery = PriceBook.delivery,
  });

  /// Стандартный прайс — числа из PriceBook.
  static const standard = PriceBookData();

  final Map<String, double> windowPerM2;
  final double windowDefaultPerM2;
  final double figuredMarkup;
  final double glassEnergy;
  final double glassMulti;
  final double glassSun;
  final double profile70PerM2;
  final Map<String, double> brandPerM2;
  final double premiumPerMm;
  final int premiumFromMm;
  final double sillPerM;
  final double ebbPerM;
  final double nashPerM;
  final double slopePerM;
  final double psuPerM;
  final double psuPerRoll;
  final double abrisPerRoll;
  final double strippingPerM2;
  final double installPerM2;
  final double installMin;
  final double delivery;

  Map<String, dynamic> toJson() => {
        'windowPerM2': windowPerM2,
        'windowDefaultPerM2': windowDefaultPerM2,
        'figuredMarkup': figuredMarkup,
        'glassEnergy': glassEnergy,
        'glassMulti': glassMulti,
        'glassSun': glassSun,
        'profile70PerM2': profile70PerM2,
        'brandPerM2': brandPerM2,
        'premiumPerMm': premiumPerMm,
        'premiumFromMm': premiumFromMm,
        'sillPerM': sillPerM,
        'ebbPerM': ebbPerM,
    'nashPerM': nashPerM,
        'slopePerM': slopePerM,
        'psuPerM': psuPerM,
        'psuPerRoll': psuPerRoll,
        'abrisPerRoll': abrisPerRoll,
        'strippingPerM2': strippingPerM2,
        'installPerM2': installPerM2,
        'installMin': installMin,
        'delivery': delivery,
      };

  static double _d(dynamic v, double fallback) =>
      v is num ? v.toDouble() : fallback;

  static int _i(dynamic v, int fallback) => v is num ? v.toInt() : fallback;

  static Map<String, double> _m(dynamic v, Map<String, double> fallback) {
    if (v is! Map) return fallback;
    final out = <String, double>{};
    v.forEach((k, val) {
      if (val is num) out['$k'] = val.toDouble();
    });
    return out.isEmpty ? fallback : out;
  }

  /// Прайс из хранилища. Битое поле → стандартное значение.
  static PriceBookData fromJson(Map<String, dynamic> j) {
    final d = PriceBookData.standard;
    return PriceBookData(
      windowPerM2: _m(j['windowPerM2'], d.windowPerM2),
      windowDefaultPerM2: _d(j['windowDefaultPerM2'], d.windowDefaultPerM2),
      figuredMarkup: _d(j['figuredMarkup'], d.figuredMarkup),
      glassEnergy: _d(j['glassEnergy'], d.glassEnergy),
      glassMulti: _d(j['glassMulti'], d.glassMulti),
      glassSun: _d(j['glassSun'], d.glassSun),
      profile70PerM2: _d(j['profile70PerM2'], d.profile70PerM2),
      brandPerM2: _m(j['brandPerM2'], d.brandPerM2),
      premiumPerMm: _d(j['premiumPerMm'], d.premiumPerMm),
      premiumFromMm: _i(j['premiumFromMm'], d.premiumFromMm),
      sillPerM: _d(j['sillPerM'], d.sillPerM),
      ebbPerM: _d(j['ebbPerM'], d.ebbPerM),
      nashPerM: _d(j['nashPerM'], d.nashPerM),
      slopePerM: _d(j['slopePerM'], d.slopePerM),
      psuPerM: _d(j['psuPerM'], d.psuPerM),
      psuPerRoll: _d(j['psuPerRoll'], d.psuPerRoll),
      abrisPerRoll: _d(j['abrisPerRoll'], d.abrisPerRoll),
      strippingPerM2: _d(j['strippingPerM2'], d.strippingPerM2),
      installPerM2: _d(j['installPerM2'], d.installPerM2),
      installMin: _d(j['installMin'], d.installMin),
      delivery: _d(j['delivery'], d.delivery),
    );
  }
}

/// Одна позиция сметы.
class EstimateLine {
  const EstimateLine(this.title, this.qty, this.unit, this.price);

  /// Название позиции.
  final String title;

  /// Количество (м², м.п., шт).
  final double qty;

  /// Единица: м², м.п., шт.
  final String unit;

  /// Цена за единицу.
  final double price;

  /// Сумма по позиции.
  double get sum => _round2(qty * price);
}

/// Готовая смета.
class Estimate {
  const Estimate({
    required this.widthMm,
    required this.heightMm,
    required this.lines,
  });

  final int widthMm;
  final int heightMm;
  final List<EstimateLine> lines;

  /// Площадь изделия в м².
  double get areaM2 => _round2(widthMm * heightMm / 1000000);

  /// Итог сметы.
  double get total => _round2(lines.fold(0.0, (a, l) => a + l.sum));

  /// Есть ли что считать.
  bool get isEmpty => widthMm <= 0 || heightMm <= 0 || lines.isEmpty;
}

double _round2(double v) => (v * 100).roundToDouble() / 100;

/// Надбавка за стеклопакет по его названию, ₽/м².
double glassPerM2(String glass, [PriceBookData? book]) {
  final bk = book ?? PriceBookData.standard;
  final g = glass.toLowerCase();
  if (g.contains('мульти')) return bk.glassMulti;
  if (g.contains('солнц') || g.contains('тонир') || g.contains('sun')) {
    return bk.glassSun;
  }
  if (g.contains('энерг') || g.contains('тепл') || g.contains('i-стек')) {
    return bk.glassEnergy;
  }
  return PriceBook.glassDouble;
}

/// Толщина серии в мм, вытащенная из её названия.
/// «GRAZIO · 70» → 70, «IDEAL 8000 · 85» → 85, «STREAM · 60-70» → 70.
/// Берём максимальное число в диапазоне 55…110 — цифры артикулов
/// (2000, 4000, 8000) отсекаются.
int seriesMm(String series) {
  var best = 0;
  for (final m in RegExp(r'\d{2,4}').allMatches(series)) {
    final v = int.tryParse(m.group(0) ?? '') ?? 0;
    if (v >= 55 && v <= 110 && v > best) best = v;
  }
  return best;
}

/// Надбавка за серию по её толщине, ₽/м².
/// 58/60/70 — база (0): толщина профиля уже учтена в profile70PerM2.
/// 75 мм и толще — премиум: premiumPerMm за каждый мм свыше 70.
/// ⚠️ ЗАГЛУШКА.
double seriesPerM2(String series, [PriceBookData? book]) {
  final bk = book ?? PriceBookData.standard;
  final mm = seriesMm(series);
  final over = mm - 70;
  if (over <= 0) return 0; // 58…70 — без надбавки
  if (mm < bk.premiumFromMm) return 0;
  return over * bk.premiumPerMm;
}

/// АРМИРОВАНИЕ (армировка) профиля — по толщине серии, мм.
/// 58–60 мм  → П-ОБРАЗНЫЙ ВКЛАДЫШ · 1,2 ММ
/// 70–74 мм  → ЗАМКНУТЫЙ КОНТУР · 1,5 ММ
/// 75 мм и ↑ → УСИЛЕННЫЙ ЗАМКНУТЫЙ · 2,0 ММ
/// Пусто — ни серия, ни толщина рамы не заданы.
String armirovkaFor(String series, int frameMm) {
  final s = seriesMm(series);
  final mm = s > 0 ? s : frameMm;
  if (mm <= 0) return '';
  if (mm <= 60) return 'П-ОБРАЗНЫЙ · 1,2 ММ';
  if (mm < 75) return 'ЗАМКНУТЫЙ КОНТУР · 1,5 ММ';
  return 'УСИЛЕННЫЙ ЗАМКНУТЫЙ · 2,0 ММ';
}

/// Цена изделия за м² по названию типа из дерева.
/// Устойчиво к формулировкам: «ДВУХСТВОРЧАТОЕ», «ДВУХСТВОРЧАТЫЙ» и т.п.
double windowPerM2For(String type, [PriceBookData? book]) {
  final bk = book ?? PriceBookData.standard;
  final m = bk.windowPerM2;
  double at(String k) => m[k] ?? bk.windowDefaultPerM2;
  final t = type.toUpperCase();
  if (t.contains('ТРЁХСТВ') || t.contains('ТРЕХСТВ')) {
    return at('ТРЁХСТВОРЧАТОЕ');
  }
  if (t.contains('ДВУХСТВ') || t.contains('ДВУСТВ')) {
    return at('ДВУХСТВОРЧАТОЕ');
  }
  if (t.contains('ОДНОСТВ')) return at('ОДНОСТВОРЧАТОЕ');
  if (t.contains('ФИГУРН')) return at('ФИГУРНОЕ');
  if (t.contains('БАЛКОННЫЙ БЛОК')) return at('БАЛКОННЫЙ БЛОК');
  if (t.contains('ДВЕРЬ')) return 16000;
  if (t.contains('ФАСАД') || t.contains('ВИТРАЖ') || t.contains('ПАНОРАМ')) {
    return 17000;
  }
  if (t.contains('ЛОДЖИЯ') || t.contains('БАЛКОН')) return 14000;
  return bk.windowDefaultPerM2;
}

/// Собрать смету из данных замера.
/// Размеры — в МИЛЛИМЕТРАХ, как их отдаёт шаг «РАЗМЕРЫ».
Estimate buildEstimate({
  required int widthMm,
  required int heightMm,
  required String windowType,
  required List<String> parts,
  required String glass,
  String profile = '',
  String brand = '',
  String series = '',
  int psuRolls = 0,
  int abrisRolls = 0,
  int psuRollM = 6,
  int abrisRollM = 21,
  int ebbQty = 1,
  int ebbDepthMm = 200,
  int sillQty = 1,
  int sillDepthMm = 500,
  int winWidthMm = 0,
  int ebbLenMm = 0,
  int sillLenMm = 0,
  int nashLenMm = 0,
  Map<String, int>? ebbSizes,
  Map<String, int>? sillSizes,
  List<int> joints = const [],
  int jointLenMm = 0,
  int sideLeftW = 0,
  int sideRightW = 0,
  int sideH = 0,
  PriceBookData? book,
}) {
  final bk = book ?? PriceBookData.standard;
  final lines = <EstimateLine>[];

  final w = widthMm / 1000.0; // м
  final h = heightMm / 1000.0; // м
  final area = _round2(w * h);

  if (area > 0) {
    // ── Изделие ───────────────────────────────────────────────
    final base = windowPerM2For(windowType, bk);
    var perM2 = base + glassPerM2(glass, bk);
    final figured =
        windowType.toUpperCase().contains('ФИГУРН') || parts.contains('АБРИС');
    if (figured) perM2 *= 1 + bk.figuredMarkup;

    lines.add(EstimateLine(
      figured ? 'Изделие · $windowType · фигурное' : 'Изделие · $windowType',
      area,
      'м²',
      _round2(perM2),
    ));

    // ── Толщина профиля (рамы): 70 мм — тёплый, надбавка ──
    if (profile.contains('70')) {
      lines.add(EstimateLine(
        'Профиль 70 мм · тёплый',
        area,
        'м²',
        bk.profile70PerM2,
      ));
    }

    // ── Название профиля (марка): пока ЗАГЛУШКА, надбавок нет ──
    final brandMarkup = bk.brandPerM2[brand.toUpperCase()] ?? 0;
    if (brandMarkup > 0) {
      lines.add(EstimateLine('Профиль $brand', area, 'м²', brandMarkup));
    }

    // ── Серия профиля: премиум-толщина (75 мм и толще) ──
    final sMarkup = seriesPerM2(series, bk);
    if (sMarkup > 0) {
      lines.add(EstimateLine(
        'Серия $series · премиум ${seriesMm(series)} мм',
        area,
        'м²',
        _round2(sMarkup),
      ));
    }

    // ── Комплектация ──────────────────────────────────────────
    for (final p in parts) {
      switch (p) {
        case 'С ОТЛИВОМ':
          // ББ: два НАРУЖНЫХ отлива — на окно и на дверь, каждый со своей
          // длиной и глубиной. Площадь = Σ(длина × своя глубина).
          final es = ebbSizes;
          if (es != null && es.containsKey('ДЛИНА ОКНО')) {
            final lw = (es['ДЛИНА ОКНО'] ?? 0) / 1000.0;
            final dw = (es['ГЛУБИНА ОКНО'] ?? 300) / 1000.0;
            final ld = (es['ДЛИНА ДВЕРЬ'] ?? 0) / 1000.0;
            final dd = (es['ГЛУБИНА ДВЕРЬ'] ?? 300) / 1000.0;
            lines.add(EstimateLine(
                'Отлив · 2 шт', _round2(lw * dw + ld * dd), 'м²', bk.ebbPerM));
            break;
          }
          // Простое окно: отлив на ОКОННУЮ часть. ДЛИНА — СУММАРНАЯ
          // из интерфейса; фолбэк: (ширина окна + 200) × кол-во.
          // ЦЕНА ЗА М²: площадь = суммарная длина × глубина.
          final ebbN = ebbQty < 1 ? 1 : ebbQty;
          final wwE = winWidthMm > 0 ? winWidthMm / 1000.0 : w;
          final ebbLen =
              ebbLenMm > 0 ? ebbLenMm / 1000.0 : (wwE + 0.2) * ebbN;
          final ebbAr = _round2(ebbLen * (ebbDepthMm / 1000.0));
          lines.add(EstimateLine(
              'Отлив · $ebbN шт', ebbAr, 'м²', bk.ebbPerM));
          break;
        case 'С ПОДОКОННИКОМ':
          // ББ: два ВНУТРЕННИХ подоконника — на окно и на дверь, каждый со
          // своей длиной и глубиной. Площадь = Σ(длина × своя глубина).
          final ss = sillSizes;
          if (ss != null && ss.containsKey('ДЛИНА ОКНО')) {
            final lw = (ss['ДЛИНА ОКНО'] ?? 0) / 1000.0;
            final dw = (ss['ГЛУБИНА ОКНО'] ?? 500) / 1000.0;
            final ld = (ss['ДЛИНА ДВЕРЬ'] ?? 0) / 1000.0;
            final dd = (ss['ГЛУБИНА ДВЕРЬ'] ?? 500) / 1000.0;
            lines.add(EstimateLine('Подоконник · 2 шт',
                _round2(lw * dw + ld * dd), 'м²', bk.sillPerM));
            break;
          }
          // Простое окно: один подоконник. ДЛИНА — СУММАРНАЯ из интерфейса.
          // Фолбэк: (ширина окна + 200) × кол-во.
          // ЦЕНА ЗА М²: площадь = суммарная длина × глубина.
          final sillN = sillQty < 1 ? 1 : sillQty;
          final wwS = winWidthMm > 0 ? winWidthMm / 1000.0 : w;
          final sillLen =
              sillLenMm > 0 ? sillLenMm / 1000.0 : (wwS + 0.2) * sillN;
          final sillAr = _round2(sillLen * (sillDepthMm / 1000.0));
          lines.add(EstimateLine(
              'Подоконник · $sillN шт', sillAr, 'м²', bk.sillPerM));
          break;
        case 'С ОТКОСАМИ':
          // Откосы: ВЕРХ (общая ширина) + 2 БОКА (выс. двери / макс. высота).
          // Низ НЕ считается. Запас по 100 мм с каждой стороны.
          final slopeLen = _round2((w + 0.2) + 2 * (h + 0.2));
          lines.add(EstimateLine('Откосы (верх + 2 бока)', slopeLen, 'м.п.',
              bk.slopePerM));
          break;
        case 'НАЩЕЛЬНИК':
          // Нащельник: общая длина (верх + 2 бока), цена за метр погонный.
          final nashLen = nashLenMm > 0 ? nashLenMm / 1000.0 : (w + 2 * h);
          lines.add(EstimateLine('Нащельник · ${_round2(nashLen)} м',
              _round2(nashLen), 'м.п.', bk.nashPerM));
          break;
        case 'ПСУЛ':
          // Цена ТОЛЬКО за рулон (бухта 6/7 м). Рулоны не заданы — считаем из
          // длины (верх + 2 бока, без низа) по ВЫБРАННОЙ бухте.
          final psuLen = (w + 0.2) + 2 * (h + 0.2);
          final psuR = psuRolls > 0 ? psuRolls : (psuLen / psuRollM).ceil();
          lines.add(EstimateLine('ПСУЛ · рулон',
              (psuR < 1 ? 1 : psuR).toDouble(), 'рул.', bk.psuPerRoll));
          break;
        case 'АБРИС':
          // Цена ТОЛЬКО за рулон (бухта 21/24 м). Рулоны не заданы — считаем из
          // длины (3 стороны, без низа) по ВЫБРАННОЙ бухте.
          final abrisLen = w + 2 * h; // 3 стороны, м
          final abrisR =
              abrisRolls > 0 ? abrisRolls : (abrisLen / abrisRollM).ceil();
          lines.add(EstimateLine('Абрис · рулон',
              (abrisR < 1 ? 1 : abrisR).toDouble(), 'рул.', bk.abrisPerRoll));
          break;
        case 'ОТМАЗКА':
          lines.add(
              EstimateLine('Отмазка, 1 сторона', area, 'м²', bk.strippingPerM2));
          break;
        case 'ОТМАЗКА С ДВУХ СТОРОН':
          lines.add(EstimateLine('Отмазка, 2 стороны', area, 'м²',
              bk.strippingPerM2 * 2));
          break;
        default:
          break;
      }
    }

    // ── Боковые части балкона (П-образная / Г-образная / эркер) ──
    // Боковая часть — стекло сэндвич: площадь = ширина × высота.
    if (sideH > 0 && (sideLeftW > 0 || sideRightW > 0)) {
      final sh = sideH / 1000.0;
      final sidePerM2 = _round2(windowPerM2For(windowType, bk));
      if (sideLeftW > 0) {
        lines.add(EstimateLine('Боковая часть · левая',
            _round2(sideLeftW / 1000.0 * sh), 'м²', sidePerM2));
      }
      if (sideRightW > 0) {
        lines.add(EstimateLine('Боковая часть · правая',
            _round2(sideRightW / 1000.0 * sh), 'м²', sidePerM2));
      }
    }

    // ── Соединители частей окна (кость / Н-образная планка) ──
    if (joints.isNotEmpty) {
      final jl = jointLenMm > 0 ? jointLenMm / 1000.0 : h;
      var plankN = 0;
      var boneN = 0;
      for (final j in joints) {
        if (j == 1) plankN++;
        if (j == 2) boneN++;
      }
      if (plankN > 0) {
        lines.add(EstimateLine('Соединитель Н-образный · $plankN шт',
            _round2(jl * plankN), 'м.п.', PriceBook.jointPlankPerM));
      }
      if (boneN > 0) {
        lines.add(EstimateLine('Кость соединительная · $boneN шт',
            _round2(jl * boneN), 'м.п.', PriceBook.jointBonePerM));
      }
    }

    // ── Монтаж и доставка ────────────────────────────────────
    final install = _round2(area * bk.installPerM2);
    lines.add(EstimateLine(
      'Монтаж',
      1,
      'шт',
      install < bk.installMin ? bk.installMin : install,
    ));
    lines.add(EstimateLine('Доставка', 1, 'шт', bk.delivery));
  }

  return Estimate(widthMm: widthMm, heightMm: heightMm, lines: lines);
}

/// Деньги: 12 500 ₽ (без копеек, с пробелами по тысячам).
String money(num v) {
  final neg = v < 0;
  final s = v.round().abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
    b.write(s[i]);
  }
  return '${neg ? '-' : ''}$b $kCurrency';
}

/// Количество: целое без дробей, иначе два знака через запятую.
String _qty(double v) {
  if (v == v.roundToDouble()) return v.round().toString();
  return v.toStringAsFixed(2).replaceAll('.', ',');
}

/// ═══════════════════════════════════════════════════════════════════
///  ЭКРАН СМЕТЫ: площадь, позиции, итог
/// ═══════════════════════════════════════════════════════════════════
class EstimateView extends StatelessWidget {
  const EstimateView({
    super.key,
    required this.estimate,
    required this.onBack,
    required this.onNext,
  });

  final Estimate estimate;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final empty = estimate.isEmpty;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _head(),
                const SizedBox(height: 12),
                _card(empty),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Row(
            children: [
              _EsGhost('НАЗАД', Icons.arrow_back_rounded, onBack),
              const SizedBox(width: 12),
              Expanded(
                child: _EsGold(
                  'ЗАМЕРНЫЙ ЛИСТ',
                  Icons.receipt_long_rounded,
                  onNext,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _head() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1220),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.gold.withOpacity(0.30)),
      ),
      child: Row(
        children: [
          const Icon(Icons.calculate_rounded, size: 16, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              estimate.isEmpty
                  ? 'НЕТ РАЗМЕРОВ'
                  : '${estimate.widthMm} × ${estimate.heightMm} ММ  ·  '
                      '${estimate.areaM2.toStringAsFixed(2).replaceAll('.', ',')} М²',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(bool empty) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF152740), Color(0xFF0B1524)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withOpacity(0.30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.45),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.request_quote_rounded,
                    size: 19, color: AppColors.navy900),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'СМЕТА',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      empty
                          ? 'РАЗМЕРЫ НЕ ЗАПОЛНЕНЫ · ЛИСТ БУДЕТ ПУСТЫМ'
                          : 'ЦЕНЫ СПРАВОЧНЫЕ',
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: empty
                            ? const Color(0xFFE06A6A)
                            : AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!empty) ...[
            const SizedBox(height: 14),
            Container(height: 1, color: const Color(0xFF1B2C44)),
            const SizedBox(height: 6),
            for (final l in estimate.lines) _line(l),
            Container(height: 1, color: const Color(0xFF1B2C44)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'ИТОГО',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  money(estimate.total),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _line(EstimateLine l) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_qty(l.qty)} ${l.unit} × ${money(l.price)}',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: Color(0xFF7E93AC),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            money(l.sum),
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Золотая кнопка шага сметы.
class _EsGold extends StatefulWidget {
  const _EsGold(this.text, this.icon, this.onTap);
  final String text;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  State<_EsGold> createState() => _EsGoldState();
}

class _EsGoldState extends State<_EsGold> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final off = widget.onTap == null;
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: () {
        flashScreen();
        widget.onTap?.call();
      },
      child: AnimatedScale(
        scale: _down ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Opacity(
          opacity: off ? 0.45 : 1.0,
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withOpacity(_down ? 0.20 : 0.38),
                  blurRadius: _down ? 12 : 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.text,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppColors.navy900,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(widget.icon, size: 18, color: AppColors.navy900),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Прозрачная кнопка «НАЗАД» шага сметы.
class _EsGhost extends StatefulWidget {
  const _EsGhost(this.text, this.icon, this.onTap);
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_EsGhost> createState() => _EsGhostState();
}

class _EsGhostState extends State<_EsGhost> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: () {
        flashScreen();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: const Color(0xFF0A1220),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppColors.gold.withOpacity(0.42)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 17, color: AppColors.gold),
              const SizedBox(width: 7),
              Text(
                widget.text,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}