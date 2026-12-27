import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';
import 'screen_flash.dart';

/// ═══════════════════════════════════════════════════════════════════
///  ДЕРЕВО ВИДОВ РАБОТ  ·  v3.4.31
///  Дерево собрано из ОДИНАКОВЫХ КАРТОЧЕК — одна карточка = один пункт.
///  • 1-й уровень: 4 ОТДЕЛЬНЫЕ карточки (ЗАМЕР, МОНТАЖ, РЕМОНТ, РЕКЛАМАЦИИ).
///  • Нажал карточку → справа вырастает столбик её подпунктов.
///  • НИКАКОЙ общей карточки-обёртки с меню внутри.
///  • Автоскролл вправо + ручной скролл вперёд/назад.
///  • Финальный уровень (комплектация) — МУЛЬТИВЫБОР: можно отметить
///    один пункт, несколько или все. Есть хоть одна отметка — мастер
///    показывает кнопку «ПОДТВЕРДИТЬ».
/// ═══════════════════════════════════════════════════════════════════

/// Ветка дерева: иконка + название + подпункты.
class WorkNode {
  const WorkNode(this.icon, this.title,
      [this.children = const [], this.mm = 0]);
  final IconData icon;
  final String title;
  final List<WorkNode> children;

  /// Толщина профиля серии в ММ (0 — не серия / универсальная).
  /// По ней серии фильтруются кнопкой ПРОФИЛЬ 60/70:
  /// 60 → серии до 60 мм, 70 → серии от 70 мм.
  final int mm;
}

/// Стеклопакет — выбор СВАЙПОМ по стеклу на чертеже (в дерево не входит).
/// Плашки под чертежом убраны приказом Босса: камерность меняется
/// СВАЙПОМ ВВЕРХ, толщина — СВАЙПОМ ВНИЗ. Пока только два варианта
/// камерности: однокамерный и двухкамерный (стандарт).
const List<WorkNode> glassTypes = [
  WorkNode(Icons.crop_square_rounded, 'ОДНОКАМЕРНЫЙ'),
  WorkNode(Icons.layers_rounded, 'ДВУХКАМЕРНЫЙ'),
];

/// Финальный уровень дерева — КОМПЛЕКТАЦИЯ. Мультивыбор.
/// Это ПОСЛЕДНИЕ пункты: дальше дерево не растёт.
const List<WorkNode> finishingTypes = [
  WorkNode(Icons.water_drop_rounded, 'С ОТЛИВОМ'),
  WorkNode(Icons.shelves, 'С ПОДОКОННИКОМ'),
  WorkNode(Icons.architecture_rounded, 'С ОТКОСАМИ'),
  WorkNode(Icons.change_history_rounded, 'АБРИС'),
  WorkNode(Icons.linear_scale_rounded, 'ПСУЛ'),
  WorkNode(Icons.cleaning_services_rounded, 'ОТМАЗКА'),
  WorkNode(Icons.compare_arrows_rounded, 'ОТМАЗКА С ДВУХ СТОРОН'),
  WorkNode(Icons.view_week_rounded, 'НАЩЕЛЬНИК'),
  WorkNode(Icons.roofing_rounded, 'С КРЫШЕЙ'),
];

/// Тип дома — 4-й уровень дерева (после выбора линейки фурнитуры).
/// Дальше идёт финальный уровень — комплектация (мультивыбор).
const List<WorkNode> houseTypes = [
  WorkNode(Icons.grid_on_rounded, 'КИРПИЧКА', finishingTypes),
  WorkNode(Icons.view_module_rounded, 'ПАНЕЛЬКА', finishingTypes),
  WorkNode(Icons.holiday_village_rounded, 'ХРУЩЁВКА', finishingTypes),
  WorkNode(Icons.account_balance_rounded, 'СТАЛИНКА', finishingTypes),
  WorkNode(Icons.cottage_rounded, 'ДЕРЕВЯННЫЙ ДОМ', finishingTypes),
  WorkNode(Icons.widgets_rounded, 'ИЗ БЛОКА', finishingTypes),
];

/// ─── КЛАСС ФУРНИТУРЫ — 4-й уровень дерева ───
/// Идёт ПОСЛЕ названия фурнитуры и ПЕРЕД типом дома. Кнопки столбиком.
/// На цену в смете НЕ влияет — это только выбор (ЗАДАЧА 2).
const List<WorkNode> hardwareClasses = [
  WorkNode(Icons.filter_9_rounded, 'ДЕВЯТКА', houseTypes),
  WorkNode(Icons.looks_one_rounded, 'ТРИНАШКА', houseTypes),
];

/// ─── ФУРНИТУРА (линейка) — 3-й уровень дерева ───
/// Идёт ПОСЛЕ серии профиля и ПЕРЕД классом фурнитуры.
const List<WorkNode> hardwareTypes = [
  WorkNode(Icons.build_circle_rounded, 'FUTURUSS', hardwareClasses),
  WorkNode(Icons.precision_manufacturing_rounded, 'SIEGENIA', hardwareClasses),
  WorkNode(Icons.settings_suggest_rounded, 'ROTO', hardwareClasses),
  WorkNode(Icons.lock_rounded, 'WINKHAUS', hardwareClasses),
  WorkNode(Icons.construction_rounded, 'MACO', hardwareClasses),
];

/// ─── МАРКИ ПВХ-ПРОФИЛЯ (заглушки) ───
/// Часто используемые марки. Один список на дерево и на смету.
const List<String> brandNames = [
  'REHAU',
  'VEKA',
  'KBE',
  'SALAMANDER',
  'NOVOTEX',
  'ALUPLAST',
  'МОНБЛАН',
  'ПРОПЛЕКС',
  'ПЛАФЕН',
  'INNOVA D-LINE',
];

/// ─── СЕРИИ ПРОФИЛЯ (по маркам) — уровень ПОСЛЕ марки ───
/// У каждой марки свои серии. Цифра в названии — толщина, мм.
/// По ней серии фильтруются кнопкой ПРОФИЛЬ 60/70:
/// 60 → серии до 60 мм, 70 → серии от 70 мм.
/// Дальше идёт ФУРНИТУРА (hardwareTypes), потом тип дома, потом комплектация.
/// Цены по сериям пока ЗАГЛУШКИ (lib/price_estimate.dart).
const List<WorkNode> rehauSeries = [
  WorkNode(Icons.window_rounded, 'BLITZ NEW · 60', hardwareTypes, 60),
  WorkNode(Icons.window_rounded, 'GRAZIO · 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'DELIGHT · 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'INTELIO 80', hardwareTypes, 80),
];

const List<WorkNode> vekaSeries = [
  WorkNode(Icons.window_rounded, 'EUROLINE · 58', hardwareTypes, 58),
  WorkNode(Icons.window_rounded, 'PROLINE · 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'SOFTLINE 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'SWINGLINE · 70', hardwareTypes, 70),
];

const List<WorkNode> kbeSeries = [
  WorkNode(Icons.window_rounded, 'ETALON · 58', hardwareTypes, 58),
  WorkNode(Icons.window_rounded, 'ENGINE · 60', hardwareTypes, 60),
  WorkNode(Icons.window_rounded, 'EXPERT · 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'KBE 76', hardwareTypes, 76),
];

const List<WorkNode> salamanderSeries = [
  WorkNode(Icons.window_rounded, '2D · 60', hardwareTypes, 60),
  WorkNode(Icons.window_rounded, 'STREAM · 60-70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'STREAMLINE 76', hardwareTypes, 76),
  WorkNode(Icons.window_rounded, 'BLUEVOLUTION 92', hardwareTypes, 92),
];

const List<WorkNode> novotexSeries = [
  WorkNode(Icons.window_rounded, 'CLASSIC · 58', hardwareTypes, 58),
  WorkNode(Icons.window_rounded, 'TECHNO 58', hardwareTypes, 58),
  WorkNode(Icons.window_rounded, 'TECHNO 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'TERMO · 70', hardwareTypes, 70),
];

const List<WorkNode> aluplastSeries = [
  WorkNode(Icons.window_rounded, 'IDEAL 2000 · 60', hardwareTypes, 60),
  WorkNode(Icons.window_rounded, 'IDEAL 4000 · 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'IDEAL 8000 · 85', hardwareTypes, 85),
];

const List<WorkNode> monblanSeries = [
  WorkNode(Icons.window_rounded, 'ECO · 60', hardwareTypes, 60),
  WorkNode(Icons.window_rounded, 'TERMO 60', hardwareTypes, 60),
  WorkNode(Icons.window_rounded, 'NORD · 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'GRAND 80', hardwareTypes, 80),
];

const List<WorkNode> proplexSeries = [
  WorkNode(Icons.window_rounded, 'OPTIMA · 58', hardwareTypes, 58),
  WorkNode(Icons.window_rounded, 'COMFORT · 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'PREMIUM · 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'LUX 80', hardwareTypes, 80),
];

const List<WorkNode> plafenSeries = [
  WorkNode(Icons.window_rounded, 'C-LINE · 58', hardwareTypes, 58),
  WorkNode(Icons.window_rounded, 'L-LINE · 60', hardwareTypes, 60),
  WorkNode(Icons.window_rounded, 'E-LINE · 60', hardwareTypes, 60),
  WorkNode(Icons.window_rounded, 'T-LINE · 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'S-LINE · 75', hardwareTypes, 75),
];

const List<WorkNode> innovaSeries = [
  WorkNode(Icons.window_rounded, 'D-LINE · 60', hardwareTypes, 60),
  WorkNode(Icons.window_rounded, 'G-LINE · 70', hardwareTypes, 70),
  WorkNode(Icons.window_rounded, 'S-LINE · 75', hardwareTypes, 75),
];

/// ─── НАЗВАНИЕ ПРОФИЛЯ (марка) — уровень ПОСЛЕ толщины профиля ───
/// После марки идёт СЕРИЯ, потом тип дома, потом комплектация.
/// Цены по маркам пока заглушки (lib/price_estimate.dart).
const List<WorkNode> brandTypes = [
  WorkNode(Icons.branding_watermark_rounded, 'REHAU', rehauSeries),
  WorkNode(Icons.branding_watermark_rounded, 'VEKA', vekaSeries),
  WorkNode(Icons.branding_watermark_rounded, 'KBE', kbeSeries),
  WorkNode(Icons.branding_watermark_rounded, 'SALAMANDER', salamanderSeries),
  WorkNode(Icons.branding_watermark_rounded, 'NOVOTEX', novotexSeries),
  WorkNode(Icons.branding_watermark_rounded, 'ALUPLAST', aluplastSeries),
  WorkNode(Icons.branding_watermark_rounded, 'МОНБЛАН', monblanSeries),
  WorkNode(Icons.branding_watermark_rounded, 'ПРОПЛЕКС', proplexSeries),
  WorkNode(Icons.branding_watermark_rounded, 'ПЛАФЕН', plafenSeries),
  WorkNode(Icons.branding_watermark_rounded, 'INNOVA D-LINE', innovaSeries),
];

/// Все названия серий — для распознавания серии в цепочке замера.
final Set<String> allSeriesNames = {
  for (final b in brandTypes)
    for (final s in b.children) s.title,
};

/// ─── ПРОФИЛЬ (толщина рамы) — уровень СРАЗУ ПОСЛЕ изделия ───
/// У ВСЕХ ПВХ-изделий: окно, балкон, лоджия, балконный блок.
/// Две кнопки: 60 мм (стандарт) и 70 мм (тёплый профиль).
/// Дальше — название профиля (марка), потом тип дома, потом комплектация.
/// Толщина профиля участвует в расчёте сметы (lib/price_estimate.dart).
const List<WorkNode> profileTypes = [
  WorkNode(Icons.straighten_rounded, 'ПРОФИЛЬ 60 ММ', brandTypes),
  WorkNode(Icons.straighten_rounded, 'ПРОФИЛЬ 70 ММ', brandTypes),
];

/// ─── ВИДЫ ИЗДЕЛИЙ (3-й уровень дерева) ───
/// У КАЖДОГО изделия СВОЁ дерево: вид изделия → тип дома → комплектация.
/// Пустых веток нет — галочка-квадратик появляется ТОЛЬКО на финальном
/// уровне (комплектация), а не на изделии.
const List<WorkNode> windowKinds = [
  WorkNode(Icons.crop_portrait_rounded, 'ОДНОСТВОРЧАТОЕ', profileTypes),
  WorkNode(Icons.splitscreen_rounded, 'ДВУХСТВОРЧАТОЕ', profileTypes),
  WorkNode(Icons.view_column_rounded, 'ТРЁХСТВОРЧАТОЕ', profileTypes),
  WorkNode(Icons.polyline_rounded, 'ФИГУРНОЕ', profileTypes),
];

/// ─── ФОРМА БАЛКОНА / ЛОДЖИИ — уровень ПОСЛЕ выбора парапета ───
/// ПРЯМАЯ — только передняя часть; П-ОБРАЗНАЯ — передняя + два бока;
/// Г-ОБРАЗНАЯ — передняя + один бок; ЭРКЕРНАЯ — с выступающими частями.
/// Дальше — профиль 60/70, марка, серия, тип дома, комплектация.
const List<WorkNode> balconyForms = [
  WorkNode(Icons.crop_landscape_rounded, 'ПРЯМАЯ', profileTypes),
  WorkNode(Icons.view_column_rounded, 'П-ОБРАЗНАЯ', profileTypes),
  WorkNode(Icons.splitscreen_rounded, 'Г-ОБРАЗНАЯ', profileTypes),
  WorkNode(Icons.polyline_rounded, 'ЭРКЕРНАЯ', profileTypes),
];

/// ─── ПАРАПЕТ — ПЕРВЫЙ уровень БАЛКОНА / ЛОДЖИИ ───
/// НА ПАРАПЕТ → (новый / старый / укрепить) → форма.
/// БЕЗ ПАРАПЕТА → сразу форма (остекление от пола до потолка).
const List<WorkNode> balconyBase = [
  WorkNode(Icons.layers_rounded, 'НА ПАРАПЕТ', [
    WorkNode(Icons.window_rounded, 'НА НОВЫЙ ПАРАПЕТ', balconyForms),
    WorkNode(Icons.deck_rounded, 'НА СТАРЫЙ ПАРАПЕТ', balconyForms),
    WorkNode(Icons.construction_rounded, 'УКРЕПИТЬ ПАРАПЕТ', balconyForms),
  ]),
  WorkNode(Icons.open_in_full_rounded, 'БЕЗ ПАРАПЕТА', balconyForms),
];

const List<WorkNode> doorKinds = [
  WorkNode(Icons.door_front_door_rounded, 'БАЛКОННАЯ ПВХ', houseTypes),
  WorkNode(Icons.door_back_door_rounded, 'ВХОДНАЯ ПВХ', houseTypes),
  WorkNode(Icons.door_sliding_rounded, 'РАЗДВИЖНАЯ', houseTypes),
  WorkNode(Icons.sensor_door_rounded, 'АЛЮМИНИЕВАЯ', houseTypes),
];

const List<WorkNode> slopeKinds = [
  WorkNode(Icons.architecture_rounded, 'ВНУТРЕННИЕ', houseTypes),
  WorkNode(Icons.water_drop_rounded, 'НАРУЖНЫЕ', houseTypes),
  WorkNode(Icons.compare_arrows_rounded, 'ВНУТРЕННИЕ И НАРУЖНЫЕ', houseTypes),
  WorkNode(Icons.crop_landscape_rounded, 'УГЛОВЫЕ', houseTypes),
];

const List<WorkNode> flashingKinds = [
  WorkNode(Icons.water_drop_rounded, 'МЕТАЛЛИЧЕСКИЙ', houseTypes),
  WorkNode(Icons.window_rounded, 'ПЛАСТИКОВЫЙ', houseTypes),
  WorkNode(Icons.linear_scale_rounded, 'С ЗАГЛУШКАМИ', houseTypes),
  WorkNode(Icons.open_in_full_rounded, 'ШИРОКИЙ', houseTypes),
];

const List<WorkNode> sillKinds = [
  WorkNode(Icons.shelves, 'ПВХ', houseTypes),
  WorkNode(Icons.layers_rounded, 'ЛАМИНИРОВАННЫЙ', houseTypes),
  WorkNode(Icons.linear_scale_rounded, 'С ЗАГЛУШКАМИ', houseTypes),
  WorkNode(Icons.build_rounded, 'С КРОНШТЕЙНАМИ', houseTypes),
];

const List<WorkNode> facadeKinds = [
  WorkNode(Icons.grid_on_rounded, 'СТОЙКА-РИГЕЛЬ', houseTypes),
  WorkNode(Icons.blur_on_rounded, 'СПАЙДЕР', houseTypes),
  WorkNode(Icons.view_module_rounded, 'СТРУКТУРНОЕ', houseTypes),
  WorkNode(Icons.roofing_rounded, 'ЗЕНИТНЫЙ ФОНАРЬ', houseTypes),
];

/// Финальный уровень для монтажа, ремонта и рекламаций — работы по месту.
const List<WorkNode> serviceTypes = [
  WorkNode(Icons.cleaning_services_rounded, 'БЕЗ УБОРКИ'),
  WorkNode(Icons.auto_awesome_rounded, 'С УБОРКОЙ'),
  WorkNode(Icons.water_drop_rounded, 'С ОТЛИВОМ'),
  WorkNode(Icons.linear_scale_rounded, 'ПСУЛ'),
  WorkNode(Icons.brush_rounded, 'ОТМАЗКА'),
  WorkNode(Icons.delete_sweep_rounded, 'С ВЫВОЗОМ МУСОРА'),
];

/// Финальный уровень РЕМОНТА — только вывоз мусора.
/// Галочка: не отметил — вывоза нет. Отлив/ПСУЛ/отмазка/уборка
/// к ремонту створки отношения не имеют — убраны приказом Босса.
const List<WorkNode> repairTypes = [
  WorkNode(Icons.delete_sweep_rounded, 'С ВЫВОЗОМ МУСОРА'),
];

/// ─── РЕМОНТ: что ремонтируем — ОКНО или ДВЕРЬ ───
/// Набор работ одинаков для окна и двери. Финальный уровень — repairTypes.

/// Части фурнитуры — что именно меняем в контуре.
/// Один общий список: каждый бренд ссылается на него, дублирования нет.
const List<WorkNode> repairHardwareParts = [
  WorkNode(Icons.hardware_rounded, 'ВСЯ ОБВЯЗКА', repairTypes),
  WorkNode(Icons.construction_rounded, 'НОЖНИЦЫ', repairTypes),
  WorkNode(Icons.build_circle_rounded, 'ПЕТЛЯ ВЕРХ', repairTypes),
  WorkNode(Icons.settings_suggest_rounded, 'ПЕТЛЯ НИЗ', repairTypes),
  WorkNode(Icons.lock_rounded, 'ЗАПОРНЫЙ МЕХАНИЗМ', repairTypes),
  WorkNode(Icons.precision_manufacturing_rounded, 'ЗАДНИЙ ЗАПОРНЫЙ', repairTypes),
  WorkNode(Icons.compress_rounded, 'НИЖНИЙ ЗАПОРНЫЙ', repairTypes),
];

/// Фурнитура для ремонта — те же линейки, что и в замере.
/// Бренд → части контура (repairHardwareParts).
const List<WorkNode> repairHardware = [
  WorkNode(Icons.build_circle_rounded, 'FUTURUSS', repairHardwareParts),
  WorkNode(Icons.precision_manufacturing_rounded, 'SIEGENIA', repairHardwareParts),
  WorkNode(Icons.settings_suggest_rounded, 'ROTO', repairHardwareParts),
  WorkNode(Icons.lock_rounded, 'WINKHAUS', repairHardwareParts),
  WorkNode(Icons.construction_rounded, 'MACO', repairHardwareParts),
];

/// Ручки для ремонта — два класса.
const List<WorkNode> repairHandles = [
  WorkNode(Icons.back_hand_rounded, 'ЭКОНОМ', repairTypes),
  WorkNode(Icons.verified_rounded, 'ХОРОШАЯ', repairTypes),
];

/// Стеклопакеты для ремонта — камерность и напыление.
const List<WorkNode> repairGlass = [
  WorkNode(Icons.crop_square_rounded, '1 КАМЕРА', repairTypes),
  WorkNode(Icons.layers_rounded, '2 КАМЕРЫ', repairTypes),
  WorkNode(Icons.shield_rounded, 'НАПЫЛЕНИЕ · МУЛЬТИФУНКЦИОНАЛЬНОЕ', repairTypes),
];

/// Работы по ремонту — один набор на окно и дверь.
const List<WorkNode> repairItems = [
  WorkNode(Icons.hardware_rounded, 'ФУРНИТУРА', repairHardware),
  WorkNode(Icons.back_hand_rounded, 'РУЧКА', repairHandles),
  WorkNode(Icons.compress_rounded, 'ЗАМЕНА УПЛОТНИТЕЛЯ', repairTypes),
  WorkNode(Icons.window_rounded, 'ЗАМЕНА СТЕКЛОПАКЕТА', repairGlass),
];

/// РЕМОНТ: сначала изделие — ОКНО или ДВЕРЬ.
const List<WorkNode> repairTargets = [
  WorkNode(Icons.window_rounded, 'ОКНО', repairItems),
  WorkNode(Icons.door_front_door_rounded, 'ДВЕРЬ', repairItems),
];

/// Данные дерева. У КАЖДОГО пункта — своё дерево, галочек-тупиков нет.
const List<WorkNode> workTree = [
  WorkNode(Icons.straighten_rounded, 'ЗАМЕР', [
    WorkNode(Icons.window_rounded, 'ОКНО', windowKinds),
    // БАЛКОННЫЙ БЛОК: подпункты «ДВУХСТВОРЧАТЫЙ / ТРЁХСТВОРЧАТЫЙ /
    // С ДВЕРЬЮ / УГЛОВОЙ» убраны — состав блока задаётся кнопками
    // на чертеже (зеркало, вид двери, части окна).
    // Сразу после выбора идёт ПРОФИЛЬ 60/70, затем марка, затем тип дома.
    WorkNode(Icons.door_sliding_rounded, 'БАЛКОННЫЙ БЛОК', profileTypes),
    WorkNode(Icons.roofing_rounded, 'БАЛКОН', balconyKinds),
    WorkNode(Icons.deck_rounded, 'ЛОДЖИЯ', loggiaKinds),
    WorkNode(Icons.door_front_door_rounded, 'ДВЕРЬ', doorKinds),
    WorkNode(Icons.architecture_rounded, 'ОТКОСЫ', slopeKinds),
    WorkNode(Icons.water_drop_rounded, 'ОТЛИВ', flashingKinds),
    WorkNode(Icons.shelves, 'ПОДОКОННИКИ', sillKinds),
    WorkNode(Icons.apartment_rounded, 'ФАСАДНОЕ ОСТЕКЛЕНИЕ', facadeKinds),
  ]),
  WorkNode(Icons.construction_rounded, 'МОНТАЖ', [
    WorkNode(Icons.delete_sweep_rounded, 'ДЕМОНТАЖ', [
      WorkNode(Icons.content_cut_rounded, 'ЧАСТИЧНЫЙ', serviceTypes),
      WorkNode(Icons.delete_forever_rounded, 'ПОЛНЫЙ', serviceTypes),
      WorkNode(Icons.local_shipping_rounded, 'С ВЫВОЗОМ', serviceTypes),
    ]),
    WorkNode(Icons.build_rounded, 'УСТАНОВКА', [
      WorkNode(Icons.hardware_rounded, 'НА АНКЕР', serviceTypes),
      WorkNode(Icons.linear_scale_rounded, 'НА ПЛАСТИНЫ', serviceTypes),
      WorkNode(Icons.blur_on_rounded, 'НА ПЕНУ', serviceTypes),
    ]),
    WorkNode(Icons.water_drop_rounded, 'ОТКОСЫ И ОТЛИВЫ', [
      WorkNode(Icons.architecture_rounded, 'НАРУЖНЫЕ', serviceTypes),
      WorkNode(Icons.home_rounded, 'ВНУТРЕННИЕ', serviceTypes),
      WorkNode(Icons.all_inclusive_rounded, 'ПОЛНЫЙ КОНТУР', serviceTypes),
    ]),
    WorkNode(Icons.cleaning_services_rounded, 'УБОРКА', [
      WorkNode(Icons.auto_awesome_rounded, 'СУХАЯ', serviceTypes),
      WorkNode(Icons.water_drop_rounded, 'ВЛАЖНАЯ', serviceTypes),
      WorkNode(Icons.construction_rounded, 'ПОСЛЕ МОНТАЖА', serviceTypes),
    ]),
  ]),
  WorkNode(Icons.build_circle_rounded, 'РЕМОНТ', repairTargets),
  WorkNode(Icons.report_problem_rounded, 'РЕКЛАМАЦИИ', [
    WorkNode(Icons.verified_rounded, 'ГАРАНТИЙНЫЙ СЛУЧАЙ', [
      WorkNode(Icons.air_rounded, 'ПРОДУВАНИЕ', serviceTypes),
      WorkNode(Icons.water_drop_rounded, 'КОНДЕНСАТ', serviceTypes),
      WorkNode(Icons.blur_on_rounded, 'ЗАПОТЕВАНИЕ', serviceTypes),
      WorkNode(Icons.umbrella_rounded, 'ПРОТЕЧКА', serviceTypes),
    ]),
    WorkNode(Icons.replay_rounded, 'ПОВТОРНЫЙ ВЫЕЗД', [
      WorkNode(Icons.verified_rounded, 'ПО ГАРАНТИИ', serviceTypes),
      WorkNode(Icons.payments_rounded, 'ПЛАТНЫЙ', serviceTypes),
    ]),
  ]),
];

class WorkTreeView extends StatefulWidget {
  const WorkTreeView({
    super.key,
    this.onWorkType,
    this.onPathChanged,
    this.onMultiChanged,
    this.autoPath = const [],
    this.autoMulti = const [],
  });

  /// АВТО-РЕЖИМ (обучение): готовый путь по уровням — дерево само
  /// раскрывает и выбирает эти карточки, замерщик ничего не жмёт.
  /// Индексы — как в отфильтрованных списках (с учётом ПРОФИЛЬ 60/70).
  final List<int> autoPath;

  /// АВТО-РЕЖИМ: какие пункты комплектации отметить галочками.
  final List<int> autoMulti;

  /// Индекс выбранного вида работ на 1-м уровне (или -1, если снят выбор).
  final ValueChanged<int>? onWorkType;

  /// Цепочка выбранных уровней (ЗАМЕР → ОКНО → вид → тип дома).
  final ValueChanged<List<String>>? onPathChanged;

  /// Отмеченные пункты комплектации (финальный уровень, мультивыбор).
  final ValueChanged<List<String>>? onMultiChanged;

  @override
  State<WorkTreeView> createState() => _WorkTreeViewState();
}

class _WorkTreeViewState extends State<WorkTreeView>
    with SingleTickerProviderStateMixin {
  /// Бег искр по линиям-веткам (зациклено).
  late final AnimationController _spark;

  // ── габариты ──
  static const double _cardW = 180; // карточка-пункт
  static const double _cardH = 66;
  static const double _gapX = 62; // место под линии-ветки
  static const double _gapY = 12;
  static const double _pad = 10;

  /// Выбранная цепочка: индекс на каждом уровне.
  final List<int> _path = [];

  /// Отмеченные пункты финального уровня (комплектация) — мультивыбор.
  final Set<int> _multi = {};

  final ScrollController _h = ScrollController();
  final ScrollController _v = ScrollController();

  double _vw = 320;
  List<double> _xs = const [];
  List<double> _ws = const [];

  @override
  void initState() {
    super.initState();
    // Искры бегут по линиям непрерывно.
    _spark = AnimationController(
      vsync: this,
      // Замедлено по просьбе Босса: искры бегут по линиям мягко,
      // без спешки (было 1500 мс).
      duration: const Duration(milliseconds: 3200),
    )..repeat();
    // АВТО-РЕЖИМ (обучение): дерево само проходит путь.
    if (widget.autoPath.isNotEmpty) _runAuto();
  }

  /// АВТО-РЕЖИМ: дерево само раскрывает путь и ставит галочки.
  /// Каждый уровень выбирается с паузой — замерщик успевает следить.
  Future<void> _runAuto() async {
    for (var level = 0; level < widget.autoPath.length; level++) {
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      _select(level, widget.autoPath[level]);
    }
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    for (final i in widget.autoMulti) {
      _select(widget.autoPath.length, i);
      await Future.delayed(const Duration(milliseconds: 260));
      if (!mounted) return;
    }
  }

  @override
  void dispose() {
    _spark.dispose();
    _h.dispose();
    _v.dispose();
    super.dispose();
  }

  // ─────────────────────── ДАННЫЕ УРОВНЯ ───────────────────────
  /// Толщина выбранного профиля (60 или 70) из цепочки; 0 — не выбрана.
  /// Профиль стоит ДО марки, поэтому идём по «сырым» детям — фильтр
  /// серий (он ниже по дереву) на этот путь не влияет.
  int _profileMm() {
    var nodes = workTree;
    for (var i = 0; i < _path.length; i++) {
      final n = nodes[_path[i]];
      if (n.title.contains('ПРОФИЛЬ 70')) return 70;
      if (n.title.contains('ПРОФИЛЬ 60')) return 60;
      nodes = n.children;
    }
    return 0;
  }

  /// Дети узла nodes[idx]. У МАРКИ дети-серии фильтруются по толщине
  /// профиля: 60 → серии до 60 мм, 70 → серии от 70 мм.
  List<WorkNode> _kids(List<WorkNode> nodes, int idx) {
    final node = nodes[idx];
    var ch = node.children;
    if (brandNames.contains(node.title)) {
      final mm = _profileMm();
      if (mm > 0) {
        ch = [
          for (final n in ch)
            if (n.mm == 0 || (mm <= 60 ? n.mm <= 60 : n.mm >= 70)) n,
        ];
      }
    }
    return ch;
  }

  /// Дети узла, стоящего на уровне k-1 (k ≥ 1).
  List<WorkNode> _level(int k) {
    if (_path.length < k) return const [];
    var nodes = workTree;
    for (var i = 0; i < k - 1; i++) {
      nodes = _kids(nodes, _path[i]);
    }
    return _kids(nodes, _path[k - 1]);
  }

  /// Колонки дерева: 0 — все 4 карточки 1-го уровня, дальше — раскрытые ветки.
  List<List<WorkNode>> _columns() {
    final cols = <List<WorkNode>>[workTree];
    for (var k = 1; k <= _path.length; k++) {
      final ch = _level(k);
      if (ch.isEmpty) break;
      cols.add(ch);
    }
    return cols;
  }

  // ─────────────────────── ВЫБОР ───────────────────────
  void _select(int level, int index) {
    final node = _nodeAt(level, index);

    // Искры побежали заново — от нажатой карточки по её линиям.
    _spark.value = 0;
    _spark.repeat();

    // ── ФИНАЛЬНЫЙ УРОВЕНЬ (комплектация): мультивыбор ──
    if (node.children.isEmpty) {
      setState(() {
        if (!_multi.remove(index)) _multi.add(index);
      });
      widget.onMultiChanged?.call(_multiTitles());
      return;
    }

    // ── ОБЫЧНЫЙ УРОВЕНЬ: одна ветка; смена ветки сбрасывает комплектацию ──
    final same = _path.length > level && _path[level] == index;
    setState(() {
      if (_path.length > level) _path.removeRange(level, _path.length);
      if (!same) _path.add(index);
      _multi.clear();
    });
    if (level == 0) widget.onWorkType?.call(same ? -1 : index);
    widget.onPathChanged?.call(_titles());
    widget.onMultiChanged?.call(const []);
    _autoScroll();
  }

  /// Узел по уровню и индексу в текущей цепочке.
  WorkNode _nodeAt(int level, int index) {
    var nodes = workTree;
    for (var i = 0; i < level; i++) {
      nodes = _kids(nodes, _path[i]);
    }
    return nodes[index];
  }

  /// Названия выбранной цепочки.
  List<String> _titles() {
    final out = <String>[];
    var nodes = workTree;
    for (var i = 0; i < _path.length; i++) {
      final n = nodes[_path[i]];
      out.add(n.title);
      nodes = _kids(nodes, _path[i]);
    }
    return out;
  }

  /// Названия отмеченных пунктов комплектации.
  List<String> _multiTitles() {
    final cols = _columns();
    if (cols.isEmpty) return const [];
    final last = cols.last;
    final out = <String>[];
    for (var i = 0; i < last.length; i++) {
      if (_multi.contains(i)) out.add(last[i].title);
    }
    return out;
  }

  /// Автоскролл: новая колонка встаёт в центр экрана.
  void _autoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_h.hasClients || _xs.isEmpty) return;
      final i = _xs.length - 1;
      final w = i < _ws.length ? _ws[i] : _cardW;
      final target = (_xs[i] + w / 2 - _vw / 2)
          .clamp(0.0, _h.position.maxScrollExtent)
          .toDouble();
      _h.animateTo(
        target,
        duration: const Duration(milliseconds: 430),
        curve: Curves.easeOutCubic,
      );
    });
  }

  // ─────────────────────── ПОСТРОЕНИЕ ───────────────────────
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final vp = (c.maxHeight.isFinite && c.maxHeight > 160)
            ? c.maxHeight
            : 340.0;
        _vw = c.maxWidth;

        final cols = _columns();
        final n = cols.length;

        final xs = List<double>.filled(n, 0);
        final ws = List<double>.filled(n, 0);
        final colH = List<double>.filled(n, 0);

        for (var k = 0; k < n; k++) {
          ws[k] = _cardW;
          xs[k] = k == 0 ? _pad : xs[k - 1] + ws[k - 1] + _gapX;
          final cnt = cols[k].length;
          colH[k] = cnt == 0 ? 0 : cnt * _cardH + (cnt - 1) * _gapY;
        }
        _xs = xs;
        _ws = ws;

        final canvasW = xs[n - 1] + ws[n - 1] + _pad;
        var contentH = 0.0;
        for (var k = 0; k < n; k++) {
          if (colH[k] > contentH) contentH = colH[k];
        }
        final canvasH = contentH + _pad * 2;

        // Прямоугольники всех карточек.
        final rects = <List<Rect>>[];
        for (var k = 0; k < n; k++) {
          final startY = (canvasH - colH[k]) / 2;
          rects.add([
            for (var j = 0; j < cols[k].length; j++)
              Rect.fromLTWH(
                xs[k],
                startY + j * (_cardH + _gapY),
                ws[k],
                _cardH,
              ),
          ]);
        }

        // Связи: выбранная карточка → её подпункты.
        final edges = <List<Rect>>[];
        for (var k = 1; k < n; k++) {
          final parent = rects[k - 1][_path[k - 1]];
          for (final child in rects[k]) {
            edges.add([parent, child]);
          }
        }

        return SizedBox(
          height: vp,
          child: SingleChildScrollView(
            controller: _v,
            physics: const ClampingScrollPhysics(),
            child: SizedBox(
              height: canvasH,
              child: SingleChildScrollView(
                controller: _h,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: SizedBox(
                  width: canvasW,
                  height: canvasH,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // ── ЛИНИИ-ВЕТКИ + ИСКРЫ ──
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _spark,
                            builder: (_, __) => CustomPaint(
                              painter: _EdgePainter(edges, _spark.value),
                            ),
                          ),
                        ),
                      ),
                      // ── КАРТОЧКИ ВСЕХ УРОВНЕЙ ──
                      for (var k = 0; k < n; k++)
                        for (var j = 0; j < cols[k].length; j++)
                          Positioned(
                            left: rects[k][j].left,
                            top: rects[k][j].top,
                            width: ws[k],
                            height: _cardH,
                            child: k == 0
                                ? _card(
                                    cols[k][j],
                                    selected: _path.isNotEmpty &&
                                        _path[0] == j,
                                    onTap: () => _select(0, j),
                                  )
                                : _appear(
                                    k,
                                    j,
                                    _card(
                                      cols[k][j],
                                      selected: cols[k][j].children.isEmpty
                                          ? _multi.contains(j)
                                          : (_path.length > k &&
                                              _path[k] == j),
                                      onTap: () => _select(k, j),
                                    ),
                                  ),
                          ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Появление ветки с «доворотом» (кручение вокруг оси Y).
  Widget _appear(int level, int index, Widget child) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('wt-$level-$index'),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, v, c) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY((1 - v) * -1.05),
          child: c,
        ),
      ),
      child: child,
    );
  }

  // ─────────────────── КАРТОЧКА-ПУНКТ ───────────────────
  Widget _card(WorkNode node,
      {required bool selected, required VoidCallback onTap}) {
    return _PressCard(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: _dec(selected),
        child: Row(
          children: [
            _iconBox(node.icon, 36, 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                node.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: Colors.white,
                ),
              ),
            ),
            if (node.children.isEmpty)
              _checkBox(selected)
            else if (selected)
              const Icon(Icons.check_rounded, size: 16, color: AppColors.gold)
            else
              const Icon(Icons.chevron_right_rounded,
                  size: 17, color: Color(0xFF3D5169)),
          ],
        ),
      ),
    );
  }

  /// Квадратик-галочка для мультивыбора (финальный уровень).
  Widget _checkBox(bool on) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 19,
      height: 19,
      decoration: BoxDecoration(
        color: on ? AppColors.gold : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: on ? AppColors.gold : const Color(0xFF3D5169),
          width: 1.4,
        ),
      ),
      child: on
          ? const Icon(Icons.check_rounded, size: 13, color: AppColors.navy900)
          : null,
    );
  }

  Widget _iconBox(IconData icon, double size, double iconSize) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.gold.withOpacity(0.24),
            AppColors.bronze.withOpacity(0.10),
          ],
        ),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.gold.withOpacity(0.30)),
      ),
      child: Icon(icon, size: iconSize, color: AppColors.gold),
    );
  }

  BoxDecoration _dec(bool selected) {
    return BoxDecoration(
      color: selected ? const Color(0xFF12233A) : const Color(0xFF0A1220),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: selected
            ? AppColors.gold.withOpacity(0.78)
            : const Color(0xFF1B2C44),
      ),
      boxShadow: selected
          ? [
              BoxShadow(
                color: AppColors.gold.withOpacity(0.20),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ]
          : null,
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  КАРТОЧКА С НАЖАТИЕМ: при касании сжимается, при отпускании — назад
/// ═══════════════════════════════════════════════════════════════════
class _PressCard extends StatefulWidget {
  const _PressCard({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_PressCard> createState() => _PressCardState();
}

class _PressCardState extends State<_PressCard> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: () {
        flashScreen();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.93 : 1.0,
        duration: Duration(milliseconds: _down ? 90 : 190),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ЛИНИИ-ВЕТКИ: от правого торца карточки к левому торцу подпункта
/// ═══════════════════════════════════════════════════════════════════
class _EdgePainter extends CustomPainter {
  _EdgePainter(this.edges, this.t);

  final List<List<Rect>> edges;

  /// 0…1 — фаза бега искр по линиям.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final e in edges) {
      final p1 = Offset(e[0].right, e[0].center.dy);
      final p2 = Offset(e[1].left, e[1].center.dy);
      final dx = (p2.dx - p1.dx) * 0.5;

      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..cubicTo(p1.dx + dx, p1.dy, p2.dx - dx, p2.dy, p2.dx, p2.dy);

      // мягкое свечение
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4
          ..color = AppColors.gold.withOpacity(0.10)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.6),
      );
      // сама линия
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = AppColors.gold.withOpacity(0.55),
      );
      // узелки на концах
      canvas.drawCircle(
          p1, 2.4, Paint()..color = AppColors.gold.withOpacity(0.75));
      canvas.drawCircle(
          p2, 2.0, Paint()..color = AppColors.gold.withOpacity(0.55));

      // ── ИСКРЫ, БЕГУЩИЕ ПО ЛИНИИ ──
      _sparks(canvas, path);
    }

    // ── ИСКРЫ ДОЛЕТЕЛИ → ОБВОДЯТ КОНТУР ПОДПУНКТА ──
    for (final e in edges) {
      _contour(canvas, e[1]);
    }
  }

  /// Искры-точки: бегут от карточки к подпункту, гаснут на концах.
  void _sparks(Canvas canvas, Path path) {
    for (final m in path.computeMetrics()) {
      final len = m.length;
      if (len <= 1) continue;

      for (var s = 0; s < 3; s++) {
        final f = (t + s / 3.0) % 1.0;
        final tan = m.getTangentForOffset(len * f);
        if (tan == null) continue;

        // затухание на концах — искры не «выскакивают» из карточки
        final a = math.sin(math.pi * f);
        if (a <= 0.02) continue;

        final pos = tan.position;

        // хвостик-комета
        final back = m.getTangentForOffset(len * (f - 0.07).clamp(0.0, 1.0));
        if (back != null) {
          canvas.drawLine(
            back.position,
            pos,
            Paint()
              ..strokeWidth = 2.2
              ..strokeCap = StrokeCap.round
              ..color = AppColors.gold.withOpacity(0.30 * a),
          );
        }

        // ореол
        canvas.drawCircle(
          pos,
          4.6,
          Paint()
            ..color = AppColors.gold.withOpacity(0.20 * a)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
        );

        // ядро искры
        canvas.drawCircle(
          pos,
          1.7,
          Paint()..color = AppColors.goldLight.withOpacity(0.95 * a),
        );
      }
    }
  }

  /// Искра долетела до подпункта → обводит его КОНТУР.
  /// Две искры бегут от левого центра вверх и вниз и встречаются справа.
  void _contour(Canvas canvas, Rect card) {
    final r = card.inflate(3.0);
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(16));
    final path = Path()
      ..moveTo(rr.left, rr.center.dy)
      ..lineTo(rr.left, rr.top + rr.tlRadiusY)
      ..arcToPoint(Offset(rr.left + rr.tlRadiusX, rr.top),
          radius: Radius.circular(rr.tlRadiusX), clockwise: true)
      ..lineTo(rr.right - rr.trRadiusX, rr.top)
      ..arcToPoint(Offset(rr.right, rr.top + rr.trRadiusY),
          radius: Radius.circular(rr.trRadiusX), clockwise: true)
      ..lineTo(rr.right, rr.bottom - rr.brRadiusY)
      ..arcToPoint(Offset(rr.right - rr.brRadiusX, rr.bottom),
          radius: Radius.circular(rr.brRadiusX), clockwise: true)
      ..lineTo(rr.left + rr.blRadiusX, rr.bottom)
      ..arcToPoint(Offset(rr.left, rr.bottom - rr.blRadiusY),
          radius: Radius.circular(rr.blRadiusX), clockwise: true)
      ..close();

    // мягкое свечение по контуру — «отзывается» на прилёт искры
    final pulse = math.sin(math.pi * t).clamp(0.0, 1.0);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..color = AppColors.gold.withOpacity(0.10 + 0.22 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.2),
    );

    // бегущие по контуру искры — с двух сторон
    for (final m in path.computeMetrics()) {
      final len = m.length;
      if (len <= 1) continue;

      final p = (t / 0.55).clamp(0.0, 1.0);
      final a = math.sin(math.pi * p);
      if (a <= 0.02) continue;

      final half = len * 0.5;
      for (final dir in const [1.0, -1.0]) {
        final off = dir > 0 ? half * p : len - half * p;
        final tan = m.getTangentForOffset(off);
        if (tan == null) continue;
        final pos = tan.position;

        // хвостик-комета
        final backOff = dir > 0
            ? (off - 10).clamp(0.0, len)
            : (off + 10).clamp(0.0, len);
        final back = m.getTangentForOffset(backOff);
        if (back != null) {
          canvas.drawLine(
            back.position,
            pos,
            Paint()
              ..strokeWidth = 2.4
              ..strokeCap = StrokeCap.round
              ..color = AppColors.gold.withOpacity(0.35 * a),
          );
        }

        // ореол
        canvas.drawCircle(
          pos,
          5.0,
          Paint()
            ..color = AppColors.gold.withOpacity(0.22 * a)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.4),
        );

        // ядро
        canvas.drawCircle(
          pos,
          1.9,
          Paint()..color = AppColors.goldLight.withOpacity(0.95 * a),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EdgePainter old) =>
      old.t != t || old.edges != edges;
}
