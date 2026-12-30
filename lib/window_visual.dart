import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';
import 'work_tree.dart';

/// ═══════════════════════════════════════════════════════════════════
///  ЧЕРТЁЖ ОКНА ПО ГОСТ  ·  v3.4.24
///  Рабочий чертёж, а не картинка:
///   • белый лист, ТОЛЬКО тонкие чёрные линии — без заливок и градиентов;
///   • стена чистым контуром (без штриховки), проём, рама двойной линией;
///   • ОСЕВЫЕ линии штрихпунктиром (вертикальная и горизонтальная);
///   • УГЛОВЫЕ ВЫНОСКИ 90° по четырём углам проёма;
///   • створки с обвязкой и штапиком;
///   • РАЗМЕРНЫЕ ЛИНИИ: габарит сверху и слева, промежуточные — по секциям
///     (нижний ряд) и по высоте стеклопакета / арки (справа), с выносными
///     линиями, стрелками и числами в мм.
///  СТВОРКИ КЛИКАБЕЛЬНЫ: нажатие меняет обозначение открывания
///  по кругу (глухая → поворотная → поворотно-откидная → откидная
///  → снова глухая) — как на реальном чертеже.
/// ═══════════════════════════════════════════════════════════════════

/// Обозначения створок — циклически сменяются по нажатию.
/// 0 — Г (глухая), 1 — П (поворотная), 2 — ПО (поворотно-откидная),
/// 3 — О (откидная).
const List<String> kSashModeNames = [
  'ГЛУХАЯ',
  'ПОВОРОТНАЯ',
  'ПОВОРОТНО-ОТКИДНАЯ',
  'ОТКИДНАЯ',
];

/// Буквенные обозначения по ГОСТ — рисуются прямо на створке.
const List<String> kSashModeLetter = ['Г', 'П', 'ПО', 'О'];

/// Максимум частей в оконной части балконного блока.
/// Нужен для деления передней части соединителями (кость / Н-образный).
const int kMaxWinParts = 6;

/// Короткие подписи для плашек под чертежом.
const List<String> kSashModeShort = [
  'Г · ГЛУХАЯ',
  'П · ПОВОР.',
  'ПО · ПОВ.-ОТКИД.',
  'О · ОТКИД.',
];

/// СОЕДИНИТЕЛЬНАЯ ПЛАНКА балконного блока (окно + дверь), ММ.
/// Общая ширина блока = ширина окна + планка + ширина двери.
/// Планка стоит между окном и дверью и «съедает» 2 мм из общей ширины.
const int kBalconyPlankMm = 2;

class WindowVisual extends StatefulWidget {
  const WindowVisual({
    super.key,
    required this.sashes,
    required this.arched,
    required this.selectedGlass,
    required this.onGlass,
    this.parts = const [],
    this.sashModes = const [],
    this.onSashTap,
    this.widthMm = 0,
    this.heightMm = 0,
    this.sectionWidths = const [],
    this.hingeCounts = const [],
    this.balcony = false,
    this.noDoor = false,
    this.doorOnLeft = false,
    this.doorKind = 1,
    this.winParts = 1,
    this.winCellModes = const [],
    this.winWidthMm = 0,
    this.winHeightMm = 0,
    this.doorWidthMm = 0,
    this.winSectionWidths = const [],
    this.winJoints = const [],
    this.sideLeftFrac = 0,
    this.sideRightFrac = 0,
    this.sideLeftMode = 0,
    this.sideRightMode = 0,
    this.onWinTap,
    this.onWinCellTap,
    this.onDoorTap,
    this.onDimTap,
    this.glassLabel = '2-КАМ',
    this.glassThk = 32,
    this.onGlassSwipeUp,
    this.onGlassSwipeDown,
  });

  /// Подпись стеклопакета на чертеже: «1-КАМ» или «2-КАМ».
  /// Рисуется в правом верхнем углу КАЖДОГО стеклопакета изделия.
  final String glassLabel;

  /// Толщина стеклопакета, ММ (24 / 32 / 40). Допустимые значения
  /// зависят от толщины рамы.
  final int glassThk;

  /// СВАЙП ВВЕРХ по стеклопакету — камерность (одна ⇄ две камеры).
  /// Один выбор действует на ВСЕ стеклопакеты изделия.
  final VoidCallback? onGlassSwipeUp;

  /// СВАЙП ВНИЗ по стеклопакету — толщина стеклопакета из допустимых
  /// для толщины рамы.
  final VoidCallback? onGlassSwipeDown;

  /// Число створок: 1, 2, 3 или 4.
  final int sashes;

  /// Фигурное окно (арочный верх).
  final bool arched;

  /// Выбранный стеклопакет (-1 — не выбран).
  final int selectedGlass;

  /// Нажатие на стеклопакет.
  final ValueChanged<int> onGlass;

  /// Отмеченная комплектация (влияет на чертёж).
  final List<String> parts;

  /// Обозначение каждой створки (индекс в kSashModeNames).
  final List<int> sashModes;

  /// Нажатие на створку — сменить обозначение.
  final ValueChanged<int>? onSashTap;

  /// Габарит по ширине, мм (0 — неизвестно).
  final int widthMm;

  /// Габарит по высоте, мм (0 — неизвестно).
  final int heightMm;

  /// Доли ширины секций (сумма ≈ 1.0). Пусто — секции равные.
  final List<double> sectionWidths;

  /// Число петель на каждой створке. По умолчанию 2 — верхняя и нижняя.
  /// Дополнительные петли замерщик добавляет ВРУЧНУЮ (например, на дверь).
  final List<int> hingeCounts;

  /// БАЛКОННЫЙ БЛОК: окно + балконная дверь в ОДНОЙ раме.
  /// Рисуется отдельным чертежом — окно сверху, дверь во всю высоту,
  /// под окном простенок (стена).
  final bool balcony;

  /// ОСТЕКЛЕНИЕ БАЛКОНА/ЛОДЖИИ: двери НЕТ, передняя часть — цельное окно
  /// во всю высоту. Отдельный признак — не путать с балконным блоком.
  final bool noDoor;

  /// Зеркало балконного блока: дверь СЛЕВА (иначе окно слева).
  final bool doorOnLeft;

  /// Вид балконной двери:
  /// 0 — стекло во всю дверь; 1 — верх стекло + низ белый сэндвич;
  /// 2 — верх стекло + низ стекло (низ меньше верха).
  final int doorKind;

  /// Число частей ОКОННОЙ части: 1 — цельный глухарь, 2 — две части.
  final int winParts;

  /// Обозначение частей окна: 0 — глухарь, 1 — створка (по ГОСТ).
  final List<int> winCellModes;

  /// Ширина окна, мм (0 — неизвестно).
  final int winWidthMm;

  /// Высота окна, мм (0 — неизвестно).
  final int winHeightMm;

  /// Ширина двери, мм (0 — неизвестно).
  final int doorWidthMm;

  /// Доли ширины ЧАСТЕЙ ОКОННОЙ ЧАСТИ балконного блока
  /// (2 части — можно менять ширину каждой, как у створок окна).
  final List<double> winSectionWidths;

  /// Соединители между частями окна (длина = частей − 1):
  /// 0 — нет, 1 — планка (Н-образный, 2–3 мм), 2 — кость (2 см).
  final List<int> winJoints;

  /// Доля ширины ЛЕВОЙ боковой части (0 — боковой нет).
  final double sideLeftFrac;

  /// Доля ширины ПРАВОЙ боковой части (0 — боковой нет).
  final double sideRightFrac;

  /// Режим боковой части: 0 — глухое (сэндвич), 1 — створка (сэндвич).
  final int sideLeftMode;
  final int sideRightMode;

  /// ТАП ПО ОКНУ балконного блока — сменить стеклопакет.
  final VoidCallback? onWinTap;

  /// ТАП ПО ЧАСТИ ОКОННОЙ ЧАСТИ балконного блока — сменить обозначение
  /// створки (глухая → поворотная → поворотно-откидная → откидная),
  /// как у обычного окна. Индекс — номер части окна.
  final ValueChanged<int>? onWinCellTap;

  /// ТАП ПО ДВЕРИ балконного блока — сменить вид низа (стекло/сэндвич).
  final VoidCallback? onDoorTap;

  /// ТАП ПО РАЗМЕРНОМУ ЧИСЛУ на чертеже — ввод своего размера.
  /// Передаётся имя поля: ШИРИНА, ВЫСОТА, ШИРИНА ОКНА, ВЫСОТА ОКНА,
  /// ШИРИНА ДВЕРИ.
  final ValueChanged<String>? onDimTap;

  @override
  State<WindowVisual> createState() => _WindowVisualState();
}

class _WindowVisualState extends State<WindowVisual> {
  /// Подсвеченная створка.
  int _sel = 0;

  List<int> get _modes => widget.sashModes.length == widget.sashes
      ? widget.sashModes
      : List<int>.filled(widget.sashes, 1);

  void _tap(int i) {
    HapticFeedback.selectionClick();
    setState(() => _sel = i);
    widget.onSashTap?.call(i);
  }

  @override
  Widget build(BuildContext context) {
    final modes = _modes;
    final modeLabel = widget.balcony
        ? 'БАЛКОННЫЙ БЛОК'
        : 'СЕКЦИЯ ${_sel + 1} · ${kSashModeNames[modes[_sel].clamp(0, 3)]}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── ЗАГОЛОВОК ЧЕРТЕЖА ──
        Row(
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'ЧЕРТЁЖ · ГОСТ',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                modeLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF7E93AC),
                ),
              ),
            ),
            const Icon(Icons.touch_app_rounded,
                size: 13, color: Color(0xFF7E93AC)),
          ],
        ),
        const SizedBox(height: 10),

        // ── САМ ЧЕРТЁЖ ──
        LayoutBuilder(
          builder: (context, c) {
            // ── ПРОПОРЦИЯ ЧЕРТЕЖА — из реальных размеров изделия (ГОСТ) ──
            // 1500×500 — широкое и низкое, 500×1500 — узкое и высокое.
            final double aspect =
                (widget.widthMm > 0 && widget.heightMm > 0)
                    ? widget.widthMm / widget.heightMm
                    : 1.16;
            // Авто-fit по обеим осям: изделие и ВСЕ размерные подписи всегда
            // видны целиком. Не хватает места — чертёж отдаляется (масштаб
            // уменьшается), но подписи остаются читаемыми.
            // Отступы под размерные линии в _geo (44/30/90/84) фиксированные,
            // поэтому габарит изделия = лист − отступы (90 = 44+46, 84 = 30+54),
            // и его пропорция держится точно при любом масштабе.
            final double availW = c.maxWidth;
            final double availH =
                c.maxHeight.isFinite ? c.maxHeight : double.infinity;
            double wallW = math.max(20, availW - 90);
            double wallH = wallW / aspect;
            final double wallHMax = availH - 84;
            if (wallHMax > 20 && wallH > wallHMax) {
              wallH = wallHMax;
              wallW = wallH * aspect;
            }
            final size = Size(wallW + 90, wallH + 84);
            // Балконный блок рисуется СВОИМ чертежом (окно + дверь).
            // ТАП по окну — смена стеклопакета, тап по двери — вид низа.
            if (widget.balcony) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                // СВАЙП ВЕРТИКАЛЬНО по стеклопакету: вверх — камерность,
                // вниз — толщина. Один выбор на ВСЕ стеклопакеты изделия.
                onVerticalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v <= -120) {
                    HapticFeedback.selectionClick();
                    widget.onGlassSwipeUp?.call();
                  } else if (v >= 120) {
                    HapticFeedback.selectionClick();
                    widget.onGlassSwipeDown?.call();
                  }
                },
                onTapUp: (d) {
                  final g = _balconyGeo(
                      size, widget.doorOnLeft, _bWinFrac, _bWinHFrac,
                      leftFrac: widget.sideLeftFrac,
                      rightFrac: widget.sideRightFrac);
                  final p = d.localPosition;
                  final f = _dimHit(size, p);
                  if (f != null) {
                    HapticFeedback.selectionClick();
                    widget.onDimTap?.call(f);
                  } else if (g.winOuter.inflate(3).contains(p)) {
                    // ТАП ПО ОКОННОЙ ЧАСТИ — смена обозначения створки
                    // (глухая → поворотная → ПО → откидная), как у окна.
                    // Если обработчик не задан — прежнее: смена стеклопакета.
                    final ci = _winCellHit(size, p);
                    HapticFeedback.selectionClick();
                    if (ci >= 0 && widget.onWinCellTap != null) {
                      widget.onWinCellTap!.call(ci);
                    } else {
                      widget.onWinTap?.call();
                    }
                  } else if (g.doorOuter.inflate(3).contains(p)) {
                    HapticFeedback.selectionClick();
                    widget.onDoorTap?.call();
                  }
                },
                child: CustomPaint(
                  size: size,
                  painter: _BalconyPainter(
                    glassLabel: widget.glassLabel,
                    glassThk: widget.glassThk,
                    doorOnLeft: widget.doorOnLeft,
                    doorKind: widget.doorKind,
                    winParts: widget.winParts,
                    winCellModes: widget.winCellModes,
                    winJoints: widget.winJoints,
                    winSectionWidths: widget.winSectionWidths,
                    sideLeftFrac: widget.sideLeftFrac,
                    sideRightFrac: widget.sideRightFrac,
                    sideLeftMode: widget.sideLeftMode,
                    sideRightMode: widget.sideRightMode,
                    widthMm: widget.widthMm,
                    heightMm: widget.heightMm,
                    winWidthMm: widget.winWidthMm,
                    winHeightMm: widget.winHeightMm,
                    doorWidthMm: widget.doorWidthMm,
                    noDoor: widget.noDoor,
                    tappable: const {
                      'ШИРИНА',
                      'ВЫСОТА',
                      'ВЫСОТА ОКНА',
                      'ШИРИНА ОКНА',
                      'ШИРИНА ДВЕРИ',
                      'ШИРИНА ЛЕВОЙ',
                      'ШИРИНА ПРАВОЙ',
                      'ВЫСОТА ЛЕВОЙ',
                      'ВЫСОТА ПРАВОЙ',
                    },
                  ),
                ),
              );
            }
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              // СВАЙП ВЕРТИКАЛЬНО по стеклопакету: вверх — камерность,
              // вниз — толщина. Один выбор на ВСЕ стеклопакеты изделия.
              onVerticalDragEnd: (d) {
                final v = d.primaryVelocity ?? 0;
                if (v <= -120) {
                  HapticFeedback.selectionClick();
                  widget.onGlassSwipeUp?.call();
                } else if (v >= 120) {
                  HapticFeedback.selectionClick();
                  widget.onGlassSwipeDown?.call();
                }
              },
              onTapUp: (d) {
                final f = _dimHit(size, d.localPosition);
                if (f != null) {
                  HapticFeedback.selectionClick();
                  widget.onDimTap?.call(f);
                  return;
                }
                final i = _hit(size, d.localPosition);
                if (i >= 0) _tap(i);
              },
              child: CustomPaint(
                size: size,
                painter: _GostPainter(
                  glassLabel: widget.glassLabel,
                  glassThk: widget.glassThk,
                  sashes: widget.sashes,
                  arched: widget.arched,
                  parts: widget.parts,
                  modes: modes,
                  selected: _sel,
                  widthMm: widget.widthMm,
                  heightMm: widget.heightMm,
                  sectionWidths: widget.sectionWidths,
                  hingeCounts: widget.hingeCounts,
                  tappable: const {'ШИРИНА', 'ВЫСОТА'},
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),

        // ── ОБОЗНАЧЕНИЯ СТВОРОК (у балконного блока — свои кнопки) ──
        if (!widget.balcony) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < widget.sashes; i++)
                _SashChip(
                  index: i,
                  name: kSashModeShort[modes[i].clamp(0, 3)],
                  selected: _sel == i,
                  onTap: () => _tap(i),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        // ── ПОДПИСЬ ──
        Row(
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'СТЕКЛОПАКЕТ',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${widget.glassLabel} · ${widget.glassThk} ММ',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.gold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // ── СВАЙП ПО СТЕКЛУ (плашки выбора убраны приказом Босса) ──
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF0A1220),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.gold.withOpacity(0.30)),
          ),
          child: const Row(
            children: [
              Icon(Icons.swipe_vertical_rounded, size: 16, color: AppColors.gold),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'СВАЙП ВВЕРХ — КАМЕРНОСТЬ · СВАЙП ВНИЗ — ТОЛЩИНА',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: Color(0xFF7E93AC),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Доля ширины окна в габарите балконного блока — как в художнике.
  /// Считаем от ОБЩЕЙ ширины (окно + планка + дверь), а не от суммы частей:
  /// иначе планка не учитывалась бы в пропорциях чертежа.
  double get _bWinFrac {
    // ОСТЕКЛЕНИЕ БАЛКОНА/ЛОДЖИИ: двери нет — окно занимает ВСЮ переднюю часть.
    // В художнике при noDoor _winFrac = 1.0, значит и хит-тест должен быть 1.0,
    // иначе тап по правой/нижней части окна не попадает в winOuter.
    if (widget.noDoor) return 1.0;
    if (widget.winWidthMm > 0 && widget.widthMm > 0) {
      return (widget.winWidthMm / widget.widthMm).clamp(0.15, 0.85);
    }
    if (widget.winWidthMm > 0 && widget.doorWidthMm > 0) {
      return widget.winWidthMm / (widget.winWidthMm + widget.doorWidthMm);
    }
    return 0.58;
  }

  /// Доля высоты окна в высоте двери — как в художнике.
  double get _bWinHFrac {
    // ОСТЕКЛЕНИЕ БАЛКОНА/ЛОДЖИИ: окно во всю высоту (в художнике _winHFrac = 1.0).
    if (widget.noDoor) return 1.0;
    if (widget.winHeightMm > 0 && widget.heightMm > 0) {
      return (widget.winHeightMm / widget.heightMm).clamp(0.25, 0.85);
    }
    return 0.62;
  }

  /// Палец рядом с точкой (радиус захвата вокруг размерного числа).
  bool _near(Offset p, Offset c, {double r = 17}) => (p - c).distance <= r;

  /// Какое РАЗМЕРНОЕ ЧИСЛО под пальцем (null — не по цифре).
  /// Тап по цифре открывает ввод своего размера.
  String? _dimHit(Size size, Offset p) {
    if (widget.balcony) {
      final g = _balconyGeo(size, widget.doorOnLeft, _bWinFrac, _bWinHFrac,
          leftFrac: widget.sideLeftFrac, rightFrac: widget.sideRightFrac);
      final winOnRight = widget.doorOnLeft;
      // ОБЩАЯ ШИРИНА — сверху (ведущий размер балконного блока)
      final dimTop = g.wall.top - 15;
      if (_near(p, Offset(g.opening.center.dx, dimTop - 8))) return 'ШИРИНА';
      // высота двери — на стороне двери (у остекления двери нет)
      final doorX = winOnRight ? g.wall.left - 17 : g.wall.right + 17;
      if (!widget.noDoor &&
          _near(p, Offset(doorX - 9, g.doorOuter.center.dy))) {
        return 'ВЫСОТА';
      }
      // высота окна — на стороне окна
      final winX = winOnRight ? g.wall.right + 17 : g.wall.left - 17;
      if (_near(p, Offset(winX + (winOnRight ? 9 : -9),
          g.winOuter.center.dy))) {
        return 'ВЫСОТА ОКНА';
      }
      // ширины окна и двери — снизу
      final dimBot = g.wall.bottom + 15;
      if (_near(p, Offset(g.winOuter.center.dx, dimBot + 9))) {
        return 'ШИРИНА ОКНА';
      }
      if (!widget.noDoor &&
          _near(p, Offset(g.doorOuter.center.dx, dimBot + 9))) {
        return 'ШИРИНА ДВЕРИ';
      }
      // РАЗМЕРЫ БОКОВЫХ ЧАСТЕЙ (П- / Г-образная, эркер).
      if (g.sideLeft.width > 8) {
        if (_near(p, Offset(g.sideLeft.center.dx, dimTop - 8))) {
          return 'ШИРИНА ЛЕВОЙ';
        }
        if (_near(p, Offset(g.sideLeft.left - 26, g.sideLeft.center.dy))) {
          return 'ВЫСОТА ЛЕВОЙ';
        }
      }
      if (g.sideRight.width > 8) {
        if (_near(p, Offset(g.sideRight.center.dx, dimTop - 8))) {
          return 'ШИРИНА ПРАВОЙ';
        }
        if (_near(p, Offset(g.sideRight.right + 26, g.sideRight.center.dy))) {
          return 'ВЫСОТА ПРАВОЙ';
        }
      }
      return null;
    }
    final g = _geo(size);
    final dimTop = g.wall.top - 15;
    if (_near(p, Offset(g.opening.center.dx, dimTop - 8))) return 'ШИРИНА';
    final dimLeft = g.wall.left - 17;
    if (_near(p, Offset(dimLeft - 9, g.opening.center.dy))) return 'ВЫСОТА';
    return null;
  }

  /// Какая СЕКЦИЯ под пальцем.
  /// Секция — вся ячейка проёма целиком (рама + обвязка + штапик + стекло),
  /// поэтому попадание считается по проёму, а не по стеклу: палец может
  /// промахнуться мимо стекла на профиль — секция всё равно определится.
  int _hit(Size size, Offset p) {
    final g = _geo(size);
    // Палец вне проёма (стена, поле листа) — не наша секция.
    if (!_openPath(g.opening, widget.arched).contains(p)) return -1;
    final cells =
        _sashRects(g.opening.deflate(2), widget.sashes, widget.sectionWidths);
    for (var i = 0; i < cells.length; i++) {
      if (cells[i].inflate(4).contains(p)) return i;
    }
    // Попал в проём, но между ячейками (арка) — берём ближайшую по X.
    var best = 0;
    var dist = double.infinity;
    for (var i = 0; i < cells.length; i++) {
      final d = (cells[i].center.dx - p.dx).abs();
      if (d < dist) {
        dist = d;
        best = i;
      }
    }
    return best;
  }

  /// Попадание в ЧАСТЬ ОКОННОЙ ЧАСТИ балконного блока — для смены
  /// обозначения створки тапом (как у обычного окна).
  int _winCellHit(Size size, Offset p) {
    final g = _balconyGeo(size, widget.doorOnLeft, _bWinFrac, _bWinHFrac,
        leftFrac: widget.sideLeftFrac, rightFrac: widget.sideRightFrac);
    if (!g.winOuter.inflate(3).contains(p)) return -1;
    final n = widget.winParts.clamp(1, kMaxWinParts);
    final cells = _sashRects(g.winInner, n, widget.winSectionWidths);
    for (var i = 0; i < cells.length; i++) {
      if (cells[i].inflate(4).contains(p)) return i;
    }
    return -1;
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ПЛАШКА СТВОРКИ (номер + обозначение по ГОСТ)
/// ═══════════════════════════════════════════════════════════════════
class _SashChip extends StatelessWidget {
  const _SashChip({
    required this.index,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF12233A) : const Color(0xFF0A1220),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected
                ? AppColors.gold.withOpacity(0.80)
                : const Color(0xFF1B2C44),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${index + 1}',
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: AppColors.gold,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              name,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  КАРТОЧКА СТЕКЛОПАКЕТА (сжимается при нажатии)
/// ═══════════════════════════════════════════════════════════════════
class _GlassChip extends StatefulWidget {
  const _GlassChip({
    required this.node,
    required this.selected,
    required this.onTap,
  });

  final WorkNode node;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_GlassChip> createState() => _GlassChipState();
}

class _GlassChipState extends State<_GlassChip> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.94 : 1.0,
        duration: Duration(milliseconds: _down ? 90 : 190),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: sel ? const Color(0xFF12233A) : const Color(0xFF0A1220),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: sel
                  ? AppColors.gold.withOpacity(0.78)
                  : const Color(0xFF1B2C44),
            ),
            boxShadow: sel
                ? [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.20),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(widget.node.icon, size: 16, color: AppColors.gold),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  widget.node.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                    color: Colors.white,
                  ),
                ),
              ),
              if (sel)
                const Icon(Icons.check_rounded,
                    size: 14, color: AppColors.gold),
            ],
          ),
        ),
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ГЕОМЕТРИЯ ЧЕРТЕЖА (общая для рисования и попадания пальцем)
/// ═══════════════════════════════════════════════════════════════════
class _Geo {
  const _Geo(this.wall, this.opening, this.frameOuter, this.frameInner,
      this.glass);
  final Rect wall;
  final Rect opening;
  final Rect frameOuter;
  final Rect frameInner;
  final Rect glass;
}

_Geo _geo(Size s) {
  final wall = Rect.fromLTWH(
    44,
    30,
    math.max(20, s.width - 90),
    math.max(20, s.height - 84),
  );
  final opening = wall.deflate(11);
  final frameOuter = opening.deflate(5);
  final frameInner = frameOuter.deflate(4.5);
  return _Geo(wall, opening, frameOuter, frameInner, frameInner);
}

/// Доли ширины секций: пусто или не то число — делим поровну.
List<double> _normWidths(int n, List<double> widths) {
  if (widths.length == n) {
    final sum = widths.fold<double>(0, (a, b) => a + b);
    if (sum > 0) return [for (final w in widths) w / sum];
  }
  return List<double>.filled(n, 1.0 / n);
}

/// Прямоугольники секций с УЧЁТОМ ручной ширины (долей).
List<Rect> _sashRects(Rect glass, int n, [List<double>? widths]) {
  final out = <Rect>[];
  final ws = _normWidths(n, widths ?? const []);
  var x = glass.left;
  for (var i = 0; i < n; i++) {
    final w = glass.width * ws[i];
    out.add(Rect.fromLTWH(x, glass.top, w, glass.height));
    x += w;
  }
  return out;
}

Path _openPath(Rect r, bool arched) {
  if (!arched) return Path()..addRect(r);
  final rad = r.width * 0.5;
  return Path()
    ..moveTo(r.left, r.bottom)
    ..lineTo(r.left, r.top + rad)
    ..arcToPoint(
      Offset(r.right, r.top + rad),
      radius: Radius.circular(rad),
      clockwise: true,
    )
    ..lineTo(r.right, r.bottom)
    ..close();
}

/// ═══════════════════════════════════════════════════════════════════
///  ЗАЛИВКИ ЗАПОЛНЕНИЙ · v3.4.78
///   • СТЕКЛО — ГОЛУБОЕ, в центре ПЛЮСИК (обозначение «это стекло»);
///   • СЭНДВИЧ — белая «сгущёнка», в центре буква S.
/// ═══════════════════════════════════════════════════════════════════
const Color _kGlassFill = Color(0xFFD9EAF8);
const Color _kSandwichFill = Color(0xFFFCFCF8);
const Color _kInk = Color(0xFF16233A);

/// Толщина ИМПОСТА двери балконного блока — реальный профиль, не палочка.
/// 10 px ≈ 9 % ширины двери — импост читается как профиль, а не как линия.
const double _kImpostW = 10.0;

Paint _fillPaint(Color c) => Paint()..color = c;

Paint _inkLine(double w) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..color = _kInk;

/// Плюсик в центре стекла — обозначение «это стекло».
void _plusMark(Canvas canvas, Rect r) {
  final d = math.min(r.width, r.height) * 0.22;
  if (d < 3) return;
  final c = r.center;
  final p = _inkLine(0.9);
  canvas.drawLine(Offset(c.dx - d, c.dy), Offset(c.dx + d, c.dy), p);
  canvas.drawLine(Offset(c.dx, c.dy - d), Offset(c.dx, c.dy + d), p);
}

/// Буква в центре панели (S — сэндвич).
void _letterMark(Canvas canvas, Rect r, String s) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w900,
        color: _kInk,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, r.center - Offset(tp.width / 2, tp.height / 2));
}

/// СТЕКЛО: голубая заливка + контур + плюсик + подпись стеклопакета.
/// Подпись («2-КАМ · 32») рисуется в ПРАВОМ ВЕРХНЕМ углу панели, чтобы
/// не мешать обозначению створки Г/П/ПО/О в левом верхнем углу.
void _glassPanel(Canvas canvas, Rect r, {String? label}) {
  canvas.drawRect(r, _fillPaint(_kGlassFill));
  canvas.drawRect(r, _inkLine(0.9));
  _plusMark(canvas, r);
  if (label != null && label.isNotEmpty) _glassMark(canvas, r, label);
}

/// Подпись стеклопакета в правом верхнем углу панели.
void _glassMark(Canvas canvas, Rect r, String s) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: const TextStyle(
        fontSize: 7.0,
        fontWeight: FontWeight.w800,
        color: _kInk,
        letterSpacing: 0.1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  if (r.width < tp.width + 12 || r.height < 20) return;
  final box = Rect.fromLTWH(
    r.right - tp.width - 9,
    r.top + 3,
    tp.width + 5,
    tp.height + 3,
  );
  canvas.drawRect(box, Paint()..color = const Color(0xFFF7F9FC));
  canvas.drawRect(box, _inkLine(0.7));
  tp.paint(canvas, Offset(box.left + 2.5, box.top + 1.5));
}

/// СЭНДВИЧ: белая «сгущёнка» + контур + буква S.
void _sandwichPanel(Canvas canvas, Rect r) {
  canvas.drawRect(r, _fillPaint(_kSandwichFill));
  canvas.drawRect(r, _inkLine(0.9));
  _letterMark(canvas, r, 'S');
}

/// ═══════════════════════════════════════════════════════════════════
///  ХУДОЖНИК ЧЕРТЕЖА
/// ═══════════════════════════════════════════════════════════════════
class _GostPainter extends CustomPainter {
  _GostPainter({
    required this.sashes,
    required this.arched,
    required this.parts,
    required this.modes,
    required this.selected,
    required this.widthMm,
    required this.heightMm,
    this.sectionWidths = const [],
    this.hingeCounts = const [],
    this.tappable = const {},
    this.glassLabel = '2-КАМ',
    this.glassThk = 32,
  });

  /// Поля размеров, которые можно менять тапом по цифре на чертеже.
  final Set<String> tappable;

  /// Подпись стеклопакета («2-КАМ») и его толщина в ММ.
  final String glassLabel;
  final int glassThk;

  /// Подпись, которая рисуется в углу КАЖДОГО стеклопакета.
  String get _mark => glassLabel.isEmpty ? '' : '$glassLabel · $glassThk';

  final int sashes;
  final bool arched;
  final List<String> parts;
  final List<int> modes;
  final int selected;
  final int widthMm;
  final int heightMm;
  final List<double> sectionWidths;
  final List<int> hingeCounts;

  static const _ink = Color(0xFF16233A);
  static const _paper = Color(0xFFF7F9FC);
  static const _axis = Color(0xFF5B6B80);

  Paint _line(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..color = c;

  @override
  void paint(Canvas canvas, Size size) {
    final g = _geo(size);

    // ── ЛИСТ ──
    final sheet = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(14),
    );
    canvas.drawRRect(sheet, Paint()..color = _paper);
    canvas.drawRRect(
      sheet,
      _line(const Color(0xFFC9D4E2), 1),
    );

    // ── СТЕНА: рамка вокруг изделия убрана (v3.4.138) ──
    //    (лишняя, пересекалась с выносными линиями размеров)

    // ── ПРОЁМ ──
    final openPath = _openPath(g.opening, arched);
    canvas.drawPath(openPath, _line(_ink, 1.3));

    // ── РАМА (двойная линия) ──
    canvas.drawRect(g.frameOuter, _line(_ink, 1.2));
    canvas.drawRect(g.frameInner, _line(_ink, 1.0));

    // ── ОСЕВЫЕ ЛИНИИ (штрихпунктир) ──
    _axisV(canvas, g.opening.center.dx, g.wall.top - 18, g.wall.bottom + 18);
    _axisH(canvas, g.opening.center.dy, g.wall.left - 18, g.wall.right + 18);

    // ── СТВОРКИ ──
    final rects = _sashRects(g.glass, sashes, sectionWidths);
    canvas.save();
    canvas.clipPath(openPath);
    for (var i = 0; i < rects.length; i++) {
      final s = rects[i];
      final o = s.deflate(2.5);
      canvas.drawRect(o, _line(_ink, 1.1));
      final gl = o.deflate(3.5);
      _glassPanel(canvas, gl, label: _mark);

      _openingMark(canvas, gl, modes[i].clamp(0, 3), hingeLeft: i == 0);
      _hardware(canvas, o, modes[i].clamp(0, 3),
          hingeLeft: i == 0, hinges: _hingesFor(i));
      _sashLetter(canvas, gl, modes[i].clamp(0, 3));

      if (i == selected) {
        canvas.drawRect(
          s.deflate(1),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..color = AppColors.gold,
        );
      }
    }
    canvas.restore();

    // ── УГЛОВЫЕ ВЫНОСКИ 90° ──
    _corner90(canvas, g.opening.topLeft, 1, 1);
    _corner90(canvas, g.opening.topRight, -1, 1);
    _corner90(canvas, g.opening.bottomLeft, 1, -1);
    _corner90(canvas, g.opening.bottomRight, -1, -1);

    // ── КОМПЛЕКТАЦИЯ НА ЧЕРТЕЖЕ ──
    // Откосы, отлив и подоконник на чертеже НЕ рисуются (приказ Босса):
    // они показываются полями в блоке допов ПОД чертежом (ExtrasBlock).

    // ── РАЗМЕРНЫЕ ЛИНИИ ──
    // Габарит по ширине — сверху, с выносными линиями от углов проёма.
    final dimTop = g.wall.top - 15;
    _dimH(canvas, g.opening.left, g.opening.right, dimTop,
        widthMm > 0 ? '$widthMm' : '?', field: 'ШИРИНА');
    _extV(canvas, g.opening.left, g.opening.top, dimTop);
    _extV(canvas, g.opening.right, g.opening.top, dimTop);

    // Габарит по высоте — слева, с выносными линиями.
    final dimLeft = g.wall.left - 17;
    _dimV(canvas, g.opening.top, g.opening.bottom, dimLeft,
        heightMm > 0 ? '$heightMm' : '?', field: 'ВЫСОТА');
    _extH(canvas, g.opening.top, g.opening.left, dimLeft);
    _extH(canvas, g.opening.bottom, g.opening.left, dimLeft);

    // Промежуточные размеры по ширине — по каждой секции (нижний ряд).
    if (rects.length > 1) {
      final y = g.wall.bottom + 17;
      final ws = _normWidths(sashes, sectionWidths);
      for (var i = 0; i < rects.length; i++) {
        final r = rects[i];
        _dimH(canvas, r.left, r.right, y,
            widthMm > 0 ? '${(widthMm * ws[i]).round()}' : '?',
            small: true, below: true);
        _extV(canvas, r.left, g.opening.bottom, y);
        _extV(canvas, r.right, g.opening.bottom, y);
      }
    }

    // Промежуточный размер по высоте — справа: у фигурного окна это высота
    // арки, у обычного — высота стеклопакета.
    if (heightMm > 0) {
      final x = g.wall.right + 17;
      if (arched) {
        final rad = g.opening.width * 0.5;
        final hArch = (heightMm * rad / g.opening.height).round();
        _dimV(canvas, g.opening.top, g.opening.top + rad, x, '$hArch',
            small: true, right: true);
        _extH(canvas, g.opening.top, g.opening.right, x);
        _extH(canvas, g.opening.top + rad, g.opening.right, x);
      } else {
        final gt = g.frameInner.top;
        final gb = g.frameInner.bottom;
        final hGlass = (heightMm * (gb - gt) / g.opening.height).round();
        _dimV(canvas, gt, gb, x, '$hGlass', small: true, right: true);
        _extH(canvas, gt, g.frameInner.right, x);
        _extH(canvas, gb, g.frameInner.right, x);
      }
    }

    // ── ПОДПИСЬ ЛИСТА ──
    _text(canvas, 'РАЗМЕРЫ В ММ', Offset(g.wall.left, size.height - 12),
        size: 7.5, color: const Color(0xFF7E93AC), alignLeft: true);
  }

  // ─────────────── ОСЕВАЯ ЛИНИЯ (штрихпунктир) ───────────────
  void _axisV(Canvas canvas, double x, double y1, double y2) =>
      _dashDot(canvas, Offset(x, y1), Offset(x, y2));

  void _axisH(Canvas canvas, double y, double x1, double x2) =>
      _dashDot(canvas, Offset(x1, y), Offset(x2, y));

  void _dashDot(Canvas canvas, Offset a, Offset b) {
    final total = (b - a).distance;
    if (total <= 0) return;
    final dir = (b - a) / total;
    final p = _line(_axis, 0.8);
    double t = 0;
    while (t < total) {
      final dash = math.min(9.0, total - t);
      canvas.drawLine(a + dir * t, a + dir * (t + dash), p);
      t += dash + 3;
      if (t >= total) break;
      final dot = math.min(1.6, total - t);
      canvas.drawLine(a + dir * t, a + dir * (t + dot), p);
      t += dot + 3;
    }
  }

  // ─────────────── УГЛОВАЯ ВЫНОСКА 90° ───────────────
  void _corner90(Canvas canvas, Offset c, int sx, int sy) {
    const d = 9.0;
    final p = _line(_ink, 0.9);
    canvas.drawLine(c, Offset(c.dx + sx * d, c.dy), p);
    canvas.drawLine(c, Offset(c.dx, c.dy + sy * d), p);
  }

  // ─────────────── ОБОЗНАЧЕНИЕ ОТКРЫВАНИЯ (ГОСТ) ───────────────
  void _openingMark(Canvas canvas, Rect g, int mode,
      {required bool hingeLeft}) {
    final p = _line(_ink, 1.2);
    final cy = g.center.dy;

    // ── ПОВОРОТНАЯ (П) и ПОВОРОТНО-ОТКИДНАЯ (ПО):
    //    ВЕРШИНА — К РУЧКЕ, два угла основания — К ПЕТЛЯМ
    //    (верхняя и нижняя петля створки), на всю высоту створки.
    if (mode == 1 || mode == 2) {
      final topY = g.top + g.height * 0.10;
      final botY = g.top + g.height * 0.90;
      final Path t;
      if (hingeLeft) {
        // петли слева → ручка справа → вершина справа
        t = Path()
          ..moveTo(g.right - 3, cy)
          ..lineTo(g.left + 3, topY)
          ..lineTo(g.left + 3, botY)
          ..close();
      } else {
        // петли справа → ручка слева → вершина слева
        t = Path()
          ..moveTo(g.left + 3, cy)
          ..lineTo(g.right - 3, topY)
          ..lineTo(g.right - 3, botY)
          ..close();
      }
      canvas.drawPath(t, p);
    }

    // ── ОТКИДНАЯ (О) и ПОВОРОТНО-ОТКИДНАЯ (ПО):
    //    вершина ВВЕРХУ на верхней кромке, основание растянуто ВНИЗ
    //    до самой нижней кромки створки.
    if (mode == 2 || mode == 3) {
      final half = g.width * 0.22;
      final t = Path()
        ..moveTo(g.center.dx, g.top + 3)
        ..lineTo(g.center.dx - half, g.bottom - 3)
        ..lineTo(g.center.dx + half, g.bottom - 3)
        ..close();
      canvas.drawPath(t, p);
    }
  }

  // ─────────────── БУКВЕННОЕ ОБОЗНАЧЕНИЕ СТВОРКИ (Г/П/ПО/О) ───────────────
  void _sashLetter(Canvas canvas, Rect g, int mode) {
    final s = kSashModeLetter[mode.clamp(0, 3)];
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w900,
          color: _ink,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // рамка-плашка в левом верхнем углу стекла
    final box = Rect.fromLTWH(
      g.left + 4,
      g.top + 4,
      tp.width + 10,
      tp.height + 5,
    );
    canvas.drawRect(box, Paint()..color = _paper);
    canvas.drawRect(box, _line(_ink, 1.0));
    tp.paint(canvas, Offset(box.left + 5, box.top + 2.5));
  }

  // ─────────────── ФУРНИТУРА (по типу створки) ───────────────
  //  Г  — глухая:            фурнитуры нет;
  //  П  — поворотная:        петли на одной стороне, ручка напротив;
  //  ПО — поворотно-откидная: петли + ручка + нижняя петля откидывания;
  //  О  — откидная:          петли снизу, ручка сверху.
  /// Сколько петель у створки i. По умолчанию 2 (верхняя и нижняя).
  int _hingesFor(int i) {
    if (hingeCounts.length == sashes) return hingeCounts[i].clamp(2, 6);
    return 2;
  }

  /// Положения петель по высоте створки (доли 0..1).
  /// 2 петли — верхняя и нижняя; больше — равномерно между ними.
  List<double> _hingePositions(int n) {
    if (n <= 2) return const [0.10, 0.90];
    final out = <double>[];
    for (var i = 0; i < n; i++) {
      out.add(0.10 + 0.80 * i / (n - 1));
    }
    return out;
  }

  void _hardware(Canvas canvas, Rect o, int mode,
      {required bool hingeLeft, int hinges = 2}) {
    if (mode == 0) return; // глухая — без фурнитуры

    final ink = Paint()..color = _ink;
    final n = hinges.clamp(2, 6);

    // ── ОТКИДНАЯ: петли по НИЖНЕЙ обвязке, ручка сверху ──
    if (mode == 3) {
      const pw = 12.0;
      final pos = _hingePositions(n);
      for (final t in pos) {
        canvas.drawRect(
          Rect.fromLTWH(o.left + o.width * t - pw / 2, o.bottom - 3.4, pw, 3.4),
          ink,
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(o.center.dx - 7, o.top + 1.2, 14, 2.6),
          const Radius.circular(1.3),
        ),
        ink,
      );
      return;
    }

    // ── П и ПО: петли по стороне петель.
    //    По умолчанию ДВЕ — верхняя и нижняя. Доп. петли — вручную.
    final hx = hingeLeft ? o.left : o.right - 3;
    for (final t in _hingePositions(n)) {
      canvas.drawRect(
        Rect.fromLTWH(hx, o.top + o.height * t - 5, 3, 10),
        ink,
      );
    }

    // ручка на противоположной петлям стороне (площадка + рычаг)
    final rx = hingeLeft ? o.right - 5.4 : o.left + 1.6;
    canvas.drawRect(Rect.fromLTWH(rx, o.center.dy - 4, 3.8, 8), ink);
    canvas.drawRect(Rect.fromLTWH(rx, o.center.dy - 7.5, 2.2, 15), ink);

    // ── ПО: нижняя петля откидывания ──
    if (mode == 2) {
      canvas.drawRect(
        Rect.fromLTWH(o.center.dx - 6, o.bottom - 3.4, 12, 3.4),
        ink,
      );
    }
  }

  // ─────────────── РАЗМЕРЫ ───────────────
  void _dimH(Canvas canvas, double x1, double x2, double y, String label,
      {bool small = false, bool below = false, String? field}) {
    final p = _line(_ink, 0.9);
    canvas.drawLine(Offset(x1, y), Offset(x2, y), p);
    canvas.drawLine(Offset(x1, y - 4), Offset(x1, y + 4), p);
    canvas.drawLine(Offset(x2, y - 4), Offset(x2, y + 4), p);
    _arrow(canvas, Offset(x1, y), -1);
    _arrow(canvas, Offset(x2, y), 1);
    _text(
      canvas,
      label,
      Offset((x1 + x2) / 2, y + (below ? 9 : -8)),
      size: small ? 7.5 : 9.5,
      chip: field != null && tappable.contains(field),
    );
  }

  void _dimV(Canvas canvas, double y1, double y2, double x, String label,
      {bool small = false, bool right = false, String? field}) {
    final p = _line(_ink, 0.9);
    canvas.drawLine(Offset(x, y1), Offset(x, y2), p);
    canvas.drawLine(Offset(x - 4, y1), Offset(x + 4, y1), p);
    canvas.drawLine(Offset(x - 4, y2), Offset(x + 4, y2), p);
    _arrowV(canvas, Offset(x, y1), -1);
    _arrowV(canvas, Offset(x, y2), 1);
    _text(canvas, label, Offset(x + (right ? 9 : -9), (y1 + y2) / 2),
        size: small ? 7.5 : 9.5, vertical: true,
        chip: field != null && tappable.contains(field));
  }

  // ─────────────── ВЫНОСНЫЕ ЛИНИИ ───────────────
  /// Выносная линия к горизонтальному размеру (вертикальная).
  void _extV(Canvas canvas, double x, double fromY, double toY) {
    final p = _line(const Color(0xFF8FA3BC), 0.7);
    final dir = toY < fromY ? -1.0 : 1.0;
    canvas.drawLine(Offset(x, fromY), Offset(x, toY + dir * 3), p);
  }

  /// Выносная линия к вертикальному размеру (горизонтальная).
  void _extH(Canvas canvas, double y, double fromX, double toX) {
    final p = _line(const Color(0xFF8FA3BC), 0.7);
    final dir = toX < fromX ? -1.0 : 1.0;
    canvas.drawLine(Offset(fromX, y), Offset(toX + dir * 3, y), p);
  }

  void _arrow(Canvas canvas, Offset tip, int dir) {
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(tip.dx + dir * 7, tip.dy - 2.6)
        ..lineTo(tip.dx + dir * 7, tip.dy + 2.6)
        ..close(),
      Paint()..color = _ink,
    );
  }

  void _arrowV(Canvas canvas, Offset tip, int dir) {
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(tip.dx - 2.6, tip.dy + dir * 7)
        ..lineTo(tip.dx + 2.6, tip.dy + dir * 7)
        ..close(),
      Paint()..color = _ink,
    );
  }

  void _text(Canvas canvas, String s, Offset center,
      {double size = 9.5,
      Color color = _ink,
      bool vertical = false,
      bool alignLeft = false,
      bool chip = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // ЗОЛОТАЯ ПЛАШКА под размерным числом — подсказка «по цифре можно тапнуть».
    if (chip) {
      final bw = (vertical ? tp.height : tp.width) + 11;
      final bh = (vertical ? tp.width : tp.height) + 6;
      final rr = RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: bw, height: bh),
        const Radius.circular(4),
      );
      canvas.drawRRect(rr, Paint()..color = const Color(0xFFFFF4D6));
      canvas.drawRRect(rr, _line(AppColors.gold, 1.0));
    }
    if (vertical) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
      return;
    }
    final dx = alignLeft ? center.dx : center.dx - tp.width / 2;
    tp.paint(canvas, Offset(dx, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _GostPainter old) =>
      old.glassLabel != glassLabel ||
      old.glassThk != glassThk ||
      old.sashes != sashes ||
      old.arched != arched ||
      old.selected != selected ||
      old.widthMm != widthMm ||
      old.heightMm != heightMm ||
      !_sameD(old.sectionWidths, sectionWidths) ||
      !_sameInt(old.hingeCounts, hingeCounts) ||
      !_same(old.parts, parts) ||
      !_sameInt(old.modes, modes);

  bool _same(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool _sameInt(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool _sameD(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ГЕОМЕТРИЯ БАЛКОННОГО БЛОКА
///  Проём Г-образный: дверь во всю высоту + окно сверху.
///  Под окном — простенок (стена), а не стекло.
/// ═══════════════════════════════════════════════════════════════════
class _BalconyGeo {
  const _BalconyGeo({
    required this.wall,
    required this.sideLeft,
    required this.sideRight,
    required this.opening,
    required this.winOuter,
    required this.winInner,
    required this.doorOuter,
    required this.doorInner,
    required this.voidRect,
    required this.openPath,
  });
  final Rect wall;
  final Rect sideLeft;
  final Rect sideRight;
  final Rect opening;
  final Rect winOuter;
  final Rect winInner;
  final Rect doorOuter;
  final Rect doorInner;
  final Rect voidRect;
  final Path openPath;
}

_BalconyGeo _balconyGeo(
    Size s, bool doorOnLeft, double winFrac, double winHFrac,
    {double leftFrac = 0, double rightFrac = 0}) {
  final wall = Rect.fromLTWH(
    44,
    30,
    math.max(20, s.width - 90),
    math.max(20, s.height - 84),
  );
  // БОКОВЫЕ ЧАСТИ — в ряд по бокам от передней (доли от ширины листа).
  // Считаем их в ТОЙ ЖЕ площади, что и передняя часть (с отступом 11 px),
  // иначе боковые выходили выше и шире передней.
  final cw = math.max(20.0, wall.width - 22);
  final chh = math.max(20.0, wall.height - 22);
  final lw = cw * leftFrac.clamp(0.0, 0.45).toDouble();
  final rw = cw * rightFrac.clamp(0.0, 0.45).toDouble();
  final front = Rect.fromLTWH(wall.left + 11 + lw, wall.top + 11,
      math.max(20.0, cw - lw - rw), chh);
  final opening = front;
  final sideLeft = lw > 0
      ? Rect.fromLTWH(wall.left, opening.top, lw, opening.height)
      : Rect.zero;
  final sideRight = rw > 0
      ? Rect.fromLTWH(wall.right - rw, opening.top, rw, opening.height)
      : Rect.zero;
  final winW = opening.width * winFrac;
  final winH = opening.height * winHFrac;
  final Rect winOuter;
  final Rect doorOuter;
  final Rect voidRect;
  if (doorOnLeft) {
    doorOuter = Rect.fromLTWH(
        opening.left, opening.top, opening.width - winW, opening.height);
    winOuter = Rect.fromLTWH(
        opening.left + doorOuter.width, opening.top, winW, winH);
    voidRect = Rect.fromLTWH(opening.left + doorOuter.width,
        opening.top + winH, winW, opening.height - winH);
  } else {
    winOuter = Rect.fromLTWH(opening.left, opening.top, winW, winH);
    doorOuter = Rect.fromLTWH(
        opening.left + winW, opening.top, opening.width - winW, opening.height);
    voidRect = Rect.fromLTWH(
        opening.left, opening.top + winH, winW, opening.height - winH);
  }
  final Path openPath;
  if (doorOnLeft) {
    openPath = Path()
      ..moveTo(opening.left, opening.top)
      ..lineTo(opening.right, opening.top)
      ..lineTo(opening.right, opening.top + winH)
      ..lineTo(opening.left + doorOuter.width, opening.top + winH)
      ..lineTo(opening.left + doorOuter.width, opening.bottom)
      ..lineTo(opening.left, opening.bottom)
      ..close();
  } else {
    openPath = Path()
      ..moveTo(opening.left, opening.top)
      ..lineTo(opening.right, opening.top)
      ..lineTo(opening.right, opening.bottom)
      ..lineTo(opening.left + winW, opening.bottom)
      ..lineTo(opening.left + winW, opening.top + winH)
      ..lineTo(opening.left, opening.top + winH)
      ..close();
  }
  return _BalconyGeo(
    wall: wall,
    sideLeft: sideLeft,
    sideRight: sideRight,
    opening: opening,
    winOuter: winOuter,
    winInner: winOuter.deflate(5),
    doorOuter: doorOuter,
    doorInner: doorOuter.deflate(5),
    voidRect: voidRect,
    openPath: openPath,
  );
}

/// ═══════════════════════════════════════════════════════════════════
///  ХУДОЖНИК БАЛКОННОГО БЛОКА · v3.4.70
///   • дверь — во всю высоту проёма, окно — сверху, стык боком и по верху;
///   • под окном — простенок (стена), а не стекло;
///   • дверь: стекло в пол / стекло + белый сэндвич / стекло + стекло;
///   • окно: 1 или 2 части (глухарь / глухарь + створка / створка + створка);
///   • размеры: габарит, высота двери, ширина и высота окна,
///     и АВТО-зазор от низа окна до пола (только показ, не менять).
/// ═══════════════════════════════════════════════════════════════════
class _BalconyPainter extends CustomPainter {
  _BalconyPainter({
    required this.doorOnLeft,
    required this.doorKind,
    required this.winParts,
    required this.winCellModes,
    required this.winJoints,
    this.winSectionWidths = const [],
    this.sideLeftFrac = 0,
    this.sideRightFrac = 0,
    this.sideLeftMode = 0,
    this.sideRightMode = 0,
    required this.widthMm,
    required this.heightMm,
    required this.winWidthMm,
    required this.winHeightMm,
    required this.doorWidthMm,
    this.noDoor = false,
    this.tappable = const {},
    this.glassLabel = '2-КАМ',
    this.glassThk = 32,
  });

  /// Поля размеров, которые можно менять тапом по цифре на чертеже.
  final Set<String> tappable;

  /// Подпись стеклопакета («2-КАМ») и его толщина в ММ.
  final String glassLabel;
  final int glassThk;

  /// Подпись, которая рисуется в углу КАЖДОГО стеклопакета.
  String get _mark => glassLabel.isEmpty ? '' : '$glassLabel · $glassThk';

  final bool doorOnLeft;
  final int doorKind;
  final int winParts;
  final List<int> winCellModes;
  final List<int> winJoints;

  /// Доля ширины ЛЕВОЙ боковой части (0 — боковой нет).
  final double sideLeftFrac;

  /// Доля ширины ПРАВОЙ боковой части (0 — боковой нет).
  final double sideRightFrac;

  /// Режим боковой части: 0 — глухое (сэндвич), 1 — створка (сэндвич).
  final int sideLeftMode;
  final int sideRightMode;
  final List<double> winSectionWidths;
  final int widthMm;
  final int heightMm;
  final int winWidthMm;
  final int winHeightMm;
  final int doorWidthMm;

  /// ОСТЕКЛЕНИЕ БАЛКОНА/ЛОДЖИИ: двери НЕТ, передняя часть — цельное окно
  /// во всю высоту. Это НЕ балконный блок («окно + дверь»).
  final bool noDoor;

  static const _ink = Color(0xFF16233A);
  static const _paper = Color(0xFFF7F9FC);
  static const _axis = Color(0xFF5B6B80);

  /// Доля ширины окна в общем габарите.
  /// Считаем от ОБЩЕЙ ширины (окно + планка + дверь) — планка учтена.
  double get _winFrac {
    // Остекление балкона/лоджии — двери нет, окно занимает всю переднюю часть.
    if (noDoor) return 1.0;
    if (winWidthMm > 0 && widthMm > 0) {
      return (winWidthMm / widthMm).clamp(0.15, 0.85);
    }
    if (winWidthMm > 0 && doorWidthMm > 0) {
      return winWidthMm / (winWidthMm + doorWidthMm);
    }
    return 0.58;
  }

  /// Доля высоты окна в высоте двери.
  double get _winHFrac {
    // Остекление балкона/лоджии — во всю высоту, простенка под окном нет.
    if (noDoor) return 1.0;
    if (winHeightMm > 0 && heightMm > 0) {
      return (winHeightMm / heightMm).clamp(0.25, 0.85);
    }
    return 0.62;
  }

  /// БОКОВАЯ ЧАСТЬ (в ряд): рама + стекло «СЭНДВИЧ».
  void _sidePart(Canvas canvas, Rect r, int mode) {
    if (r.width < 8) return;
    canvas.drawRect(r, _line(_ink, 1.2));
    final inner = r.deflate(5);
    canvas.drawRect(inner, _line(_ink, 1.0));
    // СТВОРКА (mode != 0): диагонали открывания + ручка.
    if (mode != 0) {
      final p = Path()
        ..moveTo(inner.left, inner.top)
        ..lineTo(inner.right, inner.bottom)
        ..moveTo(inner.right, inner.top)
        ..lineTo(inner.left, inner.bottom);
      canvas.drawPath(p, _line(_axis, 0.9));
      canvas.drawCircle(
          Offset(inner.right - 6, inner.center.dy), 2.2, _line(_ink, 1.0));
    }
    final tp = TextPainter(
      text: TextSpan(
        text: mode == 0 ? 'СЭНДВИЧ' : 'СЭНДВИЧ · СТВОРКА',
        style: const TextStyle(
            fontSize: 9, color: _axis, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: math.max(10.0, inner.width));
    tp.paint(
        canvas,
        Offset(inner.center.dx - tp.width / 2,
            inner.center.dy - tp.height / 2));
  }

  Paint _line(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..color = c;

  @override
  void paint(Canvas canvas, Size size) {
    final g = _balconyGeo(size, doorOnLeft, _winFrac, _winHFrac,
        leftFrac: sideLeftFrac, rightFrac: sideRightFrac);

    // ── ЛИСТ ──
    final sheet = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(14),
    );
    canvas.drawRRect(sheet, Paint()..color = _paper);
    canvas.drawRRect(sheet, _line(const Color(0xFFC9D4E2), 1));

    // ── СТЕНА: рамка вокруг изделия убрана (v3.4.138) ──

    // ── ПРОСТЕНОК ПОД ОКНОМ (стена, не стекло) ──
    if (g.voidRect.height > 1) {
      canvas.drawRect(g.voidRect, _line(_ink, 1.1));
    }

    // ── ПРОЁМ (Г-образный) ──
    if (!noDoor) canvas.drawPath(g.openPath, _line(_ink, 1.3));

    // ── РАМЫ ──
    canvas.drawRect(g.winOuter, _line(_ink, 1.2));
    canvas.drawRect(g.winInner, _line(_ink, 1.0));
    if (g.doorOuter.width > 1) {
      canvas.drawRect(g.doorOuter, _line(_ink, 1.2));
      canvas.drawRect(g.doorInner, _line(_ink, 1.0));
    }

    // ── БОКОВЫЕ ЧАСТИ (в ряд по бокам от передней) ──
    _sidePart(canvas, g.sideLeft, sideLeftMode);
    _sidePart(canvas, g.sideRight, sideRightMode);

    // ── РАЗМЕРЫ БОКОВЫХ ЧАСТЕЙ (тап по числу — ввод своего размера) ──
    final sideLmm = (widthMm * sideLeftFrac).round();
    final sideRmm = (widthMm * sideRightFrac).round();
    if (g.sideLeft.width > 8) {
      _dimH(canvas, g.sideLeft.left, g.sideLeft.right, g.wall.top - 15,
          sideLmm > 0 ? '$sideLmm' : '?',
          small: true, field: 'ШИРИНА ЛЕВОЙ');
      _dimV(canvas, g.sideLeft.top, g.sideLeft.bottom, g.sideLeft.left - 17,
          heightMm > 0 ? '$heightMm' : '?',
          small: true, field: 'ВЫСОТА ЛЕВОЙ');
    }
    if (g.sideRight.width > 8) {
      _dimH(canvas, g.sideRight.left, g.sideRight.right, g.wall.top - 15,
          sideRmm > 0 ? '$sideRmm' : '?',
          small: true, field: 'ШИРИНА ПРАВОЙ');
      _dimV(canvas, g.sideRight.top, g.sideRight.bottom, g.sideRight.right + 17,
          heightMm > 0 ? '$heightMm' : '?',
          small: true, right: true, field: 'ВЫСОТА ПРАВОЙ');
    }

    // ── СОЕДИНИТЕЛЬНАЯ ПЛАНКА между окном и дверью ──
    if (!noDoor) _plankStrip(canvas, g);

    // ── ОКОННАЯ ЧАСТЬ ──
    _windowCells(canvas, g);

    // ── ДВЕРЬ ──
    if (!noDoor) _door(canvas, g);

    // ── ОСЕВЫЕ ──
    _axisV(canvas, g.doorOuter.center.dx, g.wall.top - 18, g.wall.bottom + 18);
    _axisH(canvas, g.winOuter.center.dy, g.wall.left - 18, g.wall.right + 18);

    // ── УГЛОВЫЕ ВЫНОСКИ 90° ──
    _corner90(canvas, g.opening.topLeft, 1, 1);
    _corner90(canvas, g.opening.topRight, -1, 1);
    _corner90(canvas, g.opening.bottomLeft, 1, -1);
    _corner90(canvas, g.opening.bottomRight, -1, -1);

    // ── РАЗМЕРЫ ──
    final winOnRight = doorOnLeft;

    // габарит по ширине — сверху
    final dimTop = g.wall.top - 15;
    _dimH(canvas, g.opening.left, g.opening.right, dimTop,
        widthMm > 0 ? '$widthMm' : '?', field: 'ШИРИНА');
    _extV(canvas, g.opening.left, g.opening.top, dimTop);
    _extV(canvas, g.opening.right, g.opening.top, dimTop);

    // высота двери — на стороне двери
    final doorX = winOnRight ? g.wall.left - 17 : g.wall.right + 17;
    final doorEdge = winOnRight ? g.doorOuter.left : g.doorOuter.right;
    if (!noDoor) {
      _dimV(canvas, g.doorOuter.top, g.doorOuter.bottom, doorX,
          heightMm > 0 ? '$heightMm' : '?', field: 'ВЫСОТА');
      _extH(canvas, g.doorOuter.top, doorEdge, doorX);
      _extH(canvas, g.doorOuter.bottom, doorEdge, doorX);
    } else {
      // Остекление: высота передней части — справа, тап меняет 'ВЫСОТА'.
      _dimV(canvas, g.opening.top, g.opening.bottom, g.wall.right + 17,
          heightMm > 0 ? '$heightMm' : '?', right: true, field: 'ВЫСОТА');
      _extH(canvas, g.opening.top, g.opening.right, g.wall.right + 17);
      _extH(canvas, g.opening.bottom, g.opening.right, g.wall.right + 17);
    }

    // высота окна и АВТО-зазор — на стороне окна
    final winX = winOnRight ? g.wall.right + 17 : g.wall.left - 17;
    final winEdge = winOnRight ? g.winOuter.right : g.winOuter.left;
    _dimV(canvas, g.winOuter.top, g.winOuter.bottom, winX,
        winHeightMm > 0 ? '$winHeightMm' : '?',
        small: true, right: winOnRight, field: 'ВЫСОТА ОКНА');
    _extH(canvas, g.winOuter.top, winEdge, winX);
    _extH(canvas, g.winOuter.bottom, winEdge, winX);

    final gap = (heightMm > 0 && winHeightMm > 0) ? heightMm - winHeightMm : 0;
    _dimV(canvas, g.winOuter.bottom, g.opening.bottom, winX,
        gap > 0 ? '$gap' : '?',
        small: true, right: winOnRight);
    _extH(canvas, g.opening.bottom, winEdge, winX);

    // ширина окна и ширина двери — снизу
    final dimBot = g.wall.bottom + 15;
    _dimH(canvas, g.winOuter.left, g.winOuter.right, dimBot,
        winWidthMm > 0 ? '$winWidthMm' : '?',
        small: true, below: true, field: 'ШИРИНА ОКНА');
    _extV(canvas, g.winOuter.left, g.winOuter.bottom, dimBot);
    _extV(canvas, g.winOuter.right, g.winOuter.bottom, dimBot);

    if (!noDoor) {
      _dimH(canvas, g.doorOuter.left, g.doorOuter.right, dimBot,
          doorWidthMm > 0 ? '$doorWidthMm' : '?',
          small: true, below: true, field: 'ШИРИНА ДВЕРИ');
      _extV(canvas, g.doorOuter.left, g.opening.bottom, dimBot);
      _extV(canvas, g.doorOuter.right, g.opening.bottom, dimBot);
    }

    // ── ПОДПИСЬ ЛИСТА ──
    _text(canvas, 'РАЗМЕРЫ В ММ', Offset(g.wall.left, size.height - 6),
        size: 7.5, color: const Color(0xFF7E93AC), alignLeft: true);
  }

  // ─────────────── СОЕДИНИТЕЛЬНАЯ ПЛАНКА (окно ⇄ дверь) ───────────────
  /// Планка между окном и дверью — kBalconyPlankMm.
  /// На чертеже это тонкая стойка профиля на стыке: минимум 2 px,
  /// иначе при масштабе 2 мм на 2000 мм её просто не видно.
  void _plankStrip(Canvas canvas, _BalconyGeo g) {
    final x = doorOnLeft ? g.winOuter.left : g.winOuter.right;
    final w = math.max(
      2.0,
      g.opening.width * kBalconyPlankMm / math.max(1, widthMm),
    );
    final r = Rect.fromLTWH(x - w / 2, g.opening.top, w, g.opening.height);
    canvas.drawRect(r, Paint()..color = const Color(0xFFD5DCE7));
    canvas.drawRect(r, _line(_ink, 0.9));
  }

  // ─────────────── ОКОННАЯ ЧАСТЬ (1 или 2 части) ───────────────
  void _windowCells(Canvas canvas, _BalconyGeo g) {
    final n = winParts.clamp(1, kMaxWinParts);
    final rects = _sashRects(g.winInner, n, winSectionWidths);
    for (var i = 0; i < rects.length; i++) {
      final o = rects[i].deflate(2.5);
      canvas.drawRect(o, _line(_ink, 1.1));
      final gl = o.deflate(3.5);
      _glassPanel(canvas, gl, label: _mark);
      final mode = i < winCellModes.length ? winCellModes[i].clamp(0, 3) : 0;
      if (mode != 0) {
        _openingMark(canvas, gl, mode, hingeLeft: i == 0);
        _handle(canvas, o, hingeLeft: i == 0);
      }
    }

    // ── СОЕДИНИТЕЛИ МЕЖДУ ЧАСТЯМИ ──
    //  Планка (Н-образный, 2–3 мм) — тонкая линия, кость (2 см) — толстая.
    for (var i = 0; i + 1 < rects.length; i++) {
      final t = i < winJoints.length ? winJoints[i] : 0;
      if (t == 0) continue;
      final w = t == 2 ? 5.0 : 1.6;
      final r = Rect.fromLTWH(
          rects[i].right - w / 2, g.winInner.top, w, g.winInner.height);
      canvas.drawRect(r, Paint()..color = const Color(0xFFD5DCE7));
      canvas.drawRect(r, _line(_ink, 0.8));
    }
  }

  // ─────────────── БАЛКОННАЯ ДВЕРЬ ───────────────
  void _door(Canvas canvas, _BalconyGeo g) {
    final inner = g.doorInner;
    final glass = inner.deflate(3.5);
    final kind = doorKind.clamp(0, 2);

    if (kind == 0) {
      // 0 — стекло во всю дверь, БЕЗ импоста
      _glassPanel(canvas, glass, label: _mark);
    } else {
      // ИМПОСТ — реальный профиль, а не тонкая палочка.
      final splitY = inner.top + inner.height * 0.62;
      final half = _kImpostW / 2;
      final top = Rect.fromLTWH(glass.left, glass.top, glass.width,
          math.max(2, splitY - half - glass.top));
      final bot = Rect.fromLTWH(glass.left, splitY + half, glass.width,
          math.max(2, glass.bottom - splitY - half));
      final impost = Rect.fromLTWH(
          glass.left, splitY - half, glass.width, _kImpostW);

      // верх — стекло
      _glassPanel(canvas, top, label: _mark);

      // низ — белый сэндвич (1) или стекло (2)
      if (kind == 1) {
        _sandwichPanel(canvas, bot);
      } else {
        _glassPanel(canvas, bot, label: _mark);
      }

      // сам импост поверх — толстая планка профиля
      canvas.drawRect(impost, Paint()..color = const Color(0xFFD5DCE7));
      canvas.drawRect(impost, _line(_ink, 1.1));
    }

    // ── ФУРНИТУРА ДВЕРИ ──
    //  Петли — НАПРОТИВ стыка с окном: стык справа → петли слева,
    //  стык слева → петли справа (Босс). Ручка — с внешнего края блока.
    final hingesOnLeft = doorOnLeft;
    _doorRail(canvas, inner, hingesOnLeft: hingesOnLeft);

    // ── ТРЕУГОЛЬНИКИ ОТКРЫВАНИЯ ──
    //  П (поворотная) + О (откидная), ОБА растянуты НА ВСЮ ВЫСОТУ двери
    //  и рисуются ПОВЕРХ деления стекло/сэндвич — чтобы верхняя часть
    //  не читалась как отдельная створка, а нижняя — как вторая вставка.
    _doorMarks(canvas, glass, hingesOnLeft: hingesOnLeft);
  }

  // ─────────────── ФУРНИТУРА ДВЕРИ (петли + ручка) ───────────────
  void _doorRail(Canvas canvas, Rect o, {required bool hingesOnLeft}) {
    final ink = Paint()..color = _ink;

    // петли — ДВЕ: одна СВЕРХУ, одна СНИЗУ (Босс)
    final hx = hingesOnLeft ? o.left + 1.2 : o.right - 4.2;
    for (final t in const [0.06, 0.94]) {
      canvas.drawRect(
        Rect.fromLTWH(hx, o.top + o.height * t - 7, 3, 14),
        ink,
      );
    }

    // ручка — на высоте пояса, с противоположной петлям стороны
    final rx = hingesOnLeft ? o.right - 6.4 : o.left + 2.4;
    canvas.drawRect(Rect.fromLTWH(rx, o.center.dy - 5, 4.2, 10), ink);
    canvas.drawRect(Rect.fromLTWH(rx, o.center.dy - 9, 2.4, 18), ink);
  }

  // ─────────────── ТРЕУГОЛЬНИКИ ДВЕРИ (П + О на всю высоту) ───────────────
  void _doorMarks(Canvas canvas, Rect g, {required bool hingesOnLeft}) {
    final p = _line(_ink, 1.15);

    // ── П · ПОВОРОТНАЯ: вершина — к РУЧКЕ, два угла основания — К ПЕТЛЯМ
    //    (верхняя петля 6% и нижняя 94% высоты двери) — на всю высоту.
    final topY = g.top + g.height * 0.06;
    final botY = g.top + g.height * 0.94;
    final Path tp;
    if (hingesOnLeft) {
      // петли слева → ручка справа → вершина справа
      tp = Path()
        ..moveTo(g.right - 5, g.center.dy)
        ..lineTo(g.left + 5, topY)
        ..lineTo(g.left + 5, botY)
        ..close();
    } else {
      // петли справа → ручка слева → вершина слева
      tp = Path()
        ..moveTo(g.left + 5, g.center.dy)
        ..lineTo(g.right - 5, topY)
        ..lineTo(g.right - 5, botY)
        ..close();
    }
    canvas.drawPath(tp, p);

    // ── О · ОТКИДНАЯ: вершина ВВЕРХУ, основание ВНИЗУ —
    //    ОТ ВЕРХНЕЙ КРОМКИ ДО НИЖНЕЙ, одним вытянутым треугольником.
    //    Именно это убирает «призрак створки» в верхней части двери.
    final halfO = g.width * 0.24;
    final Path to = Path()
      ..moveTo(g.center.dx, g.top + 4)
      ..lineTo(g.center.dx - halfO, g.bottom - 4)
      ..lineTo(g.center.dx + halfO, g.bottom - 4)
      ..close();
    canvas.drawPath(to, p);
  }

  // ─────────────── РУЧКА + ПЕТЛИ СТВОРКИ ОКНА ───────────────
  void _handle(Canvas canvas, Rect o, {required bool hingeLeft}) {
    final ink = Paint()..color = _ink;
    final hx = hingeLeft ? o.left : o.right - 3;
    for (final t in const [0.10, 0.90]) {
      canvas.drawRect(Rect.fromLTWH(hx, o.top + o.height * t - 5, 3, 10), ink);
    }
    final rx = hingeLeft ? o.right - 5.4 : o.left + 1.6;
    canvas.drawRect(Rect.fromLTWH(rx, o.center.dy - 4, 3.8, 8), ink);
    canvas.drawRect(Rect.fromLTWH(rx, o.center.dy - 7.5, 2.2, 15), ink);
  }

  // ─────────────── ОБОЗНАЧЕНИЕ ОТКРЫВАНИЯ (ГОСТ) ───────────────
  void _openingMark(Canvas canvas, Rect g, int mode,
      {required bool hingeLeft}) {
    final p = _line(_ink, 1.2);
    final cy = g.center.dy;

    if (mode == 1 || mode == 2) {
      final topY = g.top + g.height * 0.10;
      final botY = g.top + g.height * 0.90;
      final Path t;
      if (hingeLeft) {
        t = Path()
          ..moveTo(g.right - 3, cy)
          ..lineTo(g.left + 3, topY)
          ..lineTo(g.left + 3, botY)
          ..close();
      } else {
        t = Path()
          ..moveTo(g.left + 3, cy)
          ..lineTo(g.right - 3, topY)
          ..lineTo(g.right - 3, botY)
          ..close();
      }
      canvas.drawPath(t, p);
    }

    if (mode == 2 || mode == 3) {
      final half = g.width * 0.22;
      final t = Path()
        ..moveTo(g.center.dx, g.top + 3)
        ..lineTo(g.center.dx - half, g.bottom - 3)
        ..lineTo(g.center.dx + half, g.bottom - 3)
        ..close();
      canvas.drawPath(t, p);
    }
  }

  // ─────────────── ОСЕВАЯ ЛИНИЯ (штрихпунктир) ───────────────
  void _axisV(Canvas canvas, double x, double y1, double y2) =>
      _dashDot(canvas, Offset(x, y1), Offset(x, y2));

  void _axisH(Canvas canvas, double y, double x1, double x2) =>
      _dashDot(canvas, Offset(x1, y), Offset(x2, y));

  void _dashDot(Canvas canvas, Offset a, Offset b) {
    final total = (b - a).distance;
    if (total <= 0) return;
    final dir = (b - a) / total;
    final p = _line(_axis, 0.8);
    double t = 0;
    while (t < total) {
      final dash = math.min(9.0, total - t);
      canvas.drawLine(a + dir * t, a + dir * (t + dash), p);
      t += dash + 3;
      if (t >= total) break;
      final dot = math.min(1.6, total - t);
      canvas.drawLine(a + dir * t, a + dir * (t + dot), p);
      t += dot + 3;
    }
  }

  // ─────────────── УГЛОВАЯ ВЫНОСКА 90° ───────────────
  void _corner90(Canvas canvas, Offset c, int sx, int sy) {
    const d = 9.0;
    final p = _line(_ink, 0.9);
    canvas.drawLine(c, Offset(c.dx + sx * d, c.dy), p);
    canvas.drawLine(c, Offset(c.dx, c.dy + sy * d), p);
  }

  // ─────────────── РАЗМЕРЫ ───────────────
  void _dimH(Canvas canvas, double x1, double x2, double y, String label,
      {bool small = false, bool below = false, String? field}) {
    final p = _line(_ink, 0.9);
    canvas.drawLine(Offset(x1, y), Offset(x2, y), p);
    canvas.drawLine(Offset(x1, y - 4), Offset(x1, y + 4), p);
    canvas.drawLine(Offset(x2, y - 4), Offset(x2, y + 4), p);
    _arrow(canvas, Offset(x1, y), -1);
    _arrow(canvas, Offset(x2, y), 1);
    _text(
      canvas,
      label,
      Offset((x1 + x2) / 2, y + (below ? 9 : -8)),
      size: small ? 7.5 : 9.5,
      chip: field != null && tappable.contains(field),
    );
  }

  void _dimV(Canvas canvas, double y1, double y2, double x, String label,
      {bool small = false, bool right = false, String? field}) {
    final p = _line(_ink, 0.9);
    canvas.drawLine(Offset(x, y1), Offset(x, y2), p);
    canvas.drawLine(Offset(x - 4, y1), Offset(x + 4, y1), p);
    canvas.drawLine(Offset(x - 4, y2), Offset(x + 4, y2), p);
    _arrowV(canvas, Offset(x, y1), -1);
    _arrowV(canvas, Offset(x, y2), 1);
    _text(canvas, label, Offset(x + (right ? 9 : -9), (y1 + y2) / 2),
        size: small ? 7.5 : 9.5, vertical: true,
        chip: field != null && tappable.contains(field));
  }

  // ─────────────── ВЫНОСНЫЕ ЛИНИИ ───────────────
  void _extV(Canvas canvas, double x, double fromY, double toY) {
    final p = _line(const Color(0xFF8FA3BC), 0.7);
    final dir = toY < fromY ? -1.0 : 1.0;
    canvas.drawLine(Offset(x, fromY), Offset(x, toY + dir * 3), p);
  }

  void _extH(Canvas canvas, double y, double fromX, double toX) {
    final p = _line(const Color(0xFF8FA3BC), 0.7);
    final dir = toX < fromX ? -1.0 : 1.0;
    canvas.drawLine(Offset(fromX, y), Offset(toX + dir * 3, y), p);
  }

  void _arrow(Canvas canvas, Offset tip, int dir) {
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(tip.dx + dir * 7, tip.dy - 2.6)
        ..lineTo(tip.dx + dir * 7, tip.dy + 2.6)
        ..close(),
      Paint()..color = _ink,
    );
  }

  void _arrowV(Canvas canvas, Offset tip, int dir) {
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(tip.dx - 2.6, tip.dy + dir * 7)
        ..lineTo(tip.dx + 2.6, tip.dy + dir * 7)
        ..close(),
      Paint()..color = _ink,
    );
  }

  void _text(Canvas canvas, String s, Offset center,
      {double size = 9.5,
      Color color = _ink,
      bool vertical = false,
      bool alignLeft = false,
      bool chip = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // ЗОЛОТАЯ ПЛАШКА под размерным числом — подсказка «по цифре можно тапнуть».
    if (chip) {
      final bw = (vertical ? tp.height : tp.width) + 11;
      final bh = (vertical ? tp.width : tp.height) + 6;
      final rr = RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: bw, height: bh),
        const Radius.circular(4),
      );
      canvas.drawRRect(rr, Paint()..color = const Color(0xFFFFF4D6));
      canvas.drawRRect(rr, _line(AppColors.gold, 1.0));
    }
    if (vertical) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
      return;
    }
    final dx = alignLeft ? center.dx : center.dx - tp.width / 2;
    tp.paint(canvas, Offset(dx, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _BalconyPainter old) =>
      old.glassLabel != glassLabel ||
      old.glassThk != glassThk ||
      old.doorOnLeft != doorOnLeft ||
      old.doorKind != doorKind ||
      old.winParts != winParts ||
      old.widthMm != widthMm ||
      old.heightMm != heightMm ||
      old.winWidthMm != winWidthMm ||
      old.winHeightMm != winHeightMm ||
      old.doorWidthMm != doorWidthMm ||
      !_sameInt(old.winCellModes, winCellModes) ||
      !_sameD(old.winSectionWidths, winSectionWidths) ||
      !_sameInt(old.winJoints, winJoints) ||
      old.sideLeftFrac != sideLeftFrac ||
      old.sideRightFrac != sideRightFrac ||
      old.sideLeftMode != sideLeftMode ||
      old.sideRightMode != sideRightMode ||
      old.noDoor != noDoor ||
      old.tappable != tappable;

  bool _sameInt(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  bool _sameD(List<double> a, List<double> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
