import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';
import 'window_visual.dart';

/// ═══════════════════════════════════════════════════════════════════
///  АВТО-ДЕМО  ·  v3.4.121
///  Скрипт САМ проходит по приложению: показывает нажатия пальцем,
///  переходы по кнопкам, движение дерева, и заканчивает ГОТОВЫМ
///  ВИЗУАЛЬНЫМ ЗАМЕРОМ балконного блока. Потом возвращает в меню.
///  Показывается при первом входе; повторно — кнопкой «ИНСТРУКЦИЯ».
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

/// Вид кадра авто-демо.
enum _Kind { splash, menu, client, tree, visual, estimate, sheet, done }

/// Один кадр: что показываем и куда «жмёт» палец.
class _Scene {
  const _Scene({
    required this.title,
    required this.sub,
    required this.icon,
    required this.kind,
    required this.steps,
    required this.from,
    required this.tap,
  });

  final String title;
  final String sub;
  final IconData icon;
  final _Kind kind;

  /// Строки-подсказки кадра.
  final List<String> steps;

  /// Откуда палец начинает движение (доли сцены 0..1).
  final Offset from;

  /// Куда палец приходит и «нажимает» (доли сцены 0..1).
  final Offset tap;
}

/// Кадры: от запуска до ГОТОВОГО ВИЗУАЛЬНОГО ЗАМЕРА и возврата в меню.
const List<_Scene> _scenes = [
  _Scene(
    title: 'ЗАПУСК',
    sub: 'СИСТЕМА ГОТОВА · ЖМИ «НАЧАТЬ РАБОТУ»',
    icon: Icons.rocket_launch_rounded,
    kind: _Kind.splash,
    steps: [
      'ИНИЦИАЛИЗАЦИЯ ЯДРА',
      'ЗАГРУЗКА ПРАЙС-ЛИСТА',
      'ПОДГОТОВКА ШАБЛОНОВ ОКОН',
      'СИСТЕМА ГОТОВА',
    ],
    from: Offset(0.5, 0.62),
    tap: Offset(0.5, 0.86),
  ),
  _Scene(
    title: 'ГЛАВНОЕ МЕНЮ',
    sub: 'ПАНЕЛЬ ЗАМЕРЩИКА · ЖМИ «СОЗДАТЬ ЗАМЕР»',
    icon: Icons.grid_view_rounded,
    kind: _Kind.menu,
    steps: [
      'СОЗДАТЬ ЗАМЕР',
      'СОХРАНЁННЫЕ ЗАМЕРЫ',
      'НАСТРОЙКИ ПРАЙСА',
      'СЕРВИС И РЕМОНТ',
      'ПРОВЕРИТЬ ОБНОВЛЕНИЕ',
    ],
    from: Offset(0.5, 0.62),
    tap: Offset(0.5, 0.24),
  ),
  _Scene(
    title: 'ШАГ 1 · ДАННЫЕ КЛИЕНТА',
    sub: 'ЗАПОЛНИ ПОЛЯ · ЖМИ «ДАЛЕЕ»',
    icon: Icons.person_rounded,
    kind: _Kind.client,
    steps: [
      'ИМЯ КЛИЕНТА',
      'НОМЕР ТЕЛЕФОНА',
      'АДРЕС ОБЪЕКТА',
      'КВАРТИРА · ЭТАЖ',
    ],
    from: Offset(0.5, 0.30),
    tap: Offset(0.5, 0.88),
  ),
  _Scene(
    title: 'ШАГ 2 · ЧТО ДЕЛАЕМ',
    sub: 'ДЕРЕВО ДВИГАЕТСЯ ПАЛЬЦЕМ ВЛЕВО-ВПРАВО',
    icon: Icons.account_tree_rounded,
    kind: _Kind.tree,
    steps: [
      'ЗАМЕР → БАЛКОННЫЙ БЛОК',
      'ПРОФИЛЬ 70 ММ → REHAU',
      'GRAZIO · 70 → КИРПИЧКА',
      'ГАЛОЧКИ: С ОТЛИВОМ · С ПОДОКОННИКОМ · С ОТКОСАМИ',
      'ПОДТВЕРДИТЬ (3)',
    ],
    from: Offset(0.5, 0.30),
    tap: Offset(0.5, 0.90),
  ),
  _Scene(
    title: 'ШАГ 4 · ВИЗУАЛЬНЫЙ ЗАМЕР',
    sub: 'ТАП ПО ЦИФРЕ · СВАЙП ПО СТЕКЛУ',
    icon: Icons.window_rounded,
    kind: _Kind.visual,
    steps: [
      'ЧЕРТЁЖ БАЛКОННОГО БЛОКА ПО ГОСТ',
      'ТАП ПО ЦИФРЕ — ВВОД РАЗМЕРА В ММ',
      'СВАЙП ВВЕРХ — 1-КАМ ⇄ 2-КАМ',
      'СВАЙП ВНИЗ — ТОЛЩИНА 24 / 32 / 40',
    ],
    from: Offset(0.5, 0.30),
    tap: Offset(0.5, 0.42),
  ),
  _Scene(
    title: 'ШАГ 5 · СМЕТА',
    sub: 'ЦЕНА СЧИТАЕТСЯ САМА · ЖМИ «ЗАМЕРНЫЙ ЛИСТ»',
    icon: Icons.calculate_rounded,
    kind: _Kind.estimate,
    steps: [
      'ПЛОЩАДЬ ИЗДЕЛИЯ',
      'ПРОФИЛЬ · МАРКА · СЕРИЯ',
      'СТЕКЛОПАКЕТ И ТОЛЩИНА',
      'КОМПЛЕКТАЦИЯ',
      'ИТОГО В РУБЛЯХ',
    ],
    from: Offset(0.5, 0.30),
    tap: Offset(0.5, 0.90),
  ),
  _Scene(
    title: 'ШАГ 6 · ЗАМЕРНЫЙ ЛИСТ',
    sub: 'ЧЕРТЁЖ · РАЗМЕРЫ · НОМЕР ЗАКАЗА · КОМПЛЕКТАЦИЯ',
    icon: Icons.receipt_long_rounded,
    kind: _Kind.sheet,
    steps: [
      'ЗАКАЗ · ЗК-0001',
      'КЛИЕНТ · АДРЕС',
      'БАЛКОННЫЙ БЛОК 2000 × 2100 ММ',
      'КОМПЛЕКТАЦИЯ: С ОТЛИВОМ · С ПОДОКОННИКОМ · С ОТКОСАМИ',
      'КОПИРОВАТЬ · ОТПРАВИТЬ',
    ],
    from: Offset(0.5, 0.30),
    tap: Offset(0.5, 0.92),
  ),
  _Scene(
    title: 'ГОТОВО',
    sub: 'ЗАМЕР СОХРАНЁН · ВОЗВРАТ В ГЛАВНОЕ МЕНЮ',
    icon: Icons.verified_rounded,
    kind: _Kind.done,
    steps: [
      'ЗАМЕР ЗАПИСАН В АРХИВ',
      'ЛИСТ ГОТОВ К ОТПРАВКЕ',
      'ВОЗВРАТ В ПАНЕЛЬ ЗАМЕРЩИКА',
    ],
    from: Offset(0.5, 0.30),
    tap: Offset(0.5, 0.86),
  ),
];

/// ═══════════════════════════════════════════════════════════════════
///  ЭКРАН АВТО-ДЕМО
/// ═══════════════════════════════════════════════════════════════════
class AutoDemoScreen extends StatefulWidget {
  const AutoDemoScreen({super.key, required this.onDone});

  /// Закрыть демо (пропуск или завершение) — возврат в меню.
  final VoidCallback onDone;

  @override
  State<AutoDemoScreen> createState() => _AutoDemoScreenState();
}

class _AutoDemoScreenState extends State<AutoDemoScreen>
    with TickerProviderStateMixin {
  int _page = 0;

  /// Ход кадра: палец едет к кнопке и «нажимает».
  late final AnimationController _step;

  /// Фон: медленно плывущие орбы.
  late final AnimationController _bg;

  /// Появление кадра.
  late final AnimationController _enter;

  static const Duration _stepDur = Duration(milliseconds: 3400);

  @override
  void initState() {
    super.initState();
    _bg = AnimationController(
        vsync: this, duration: const Duration(seconds: 18))
      ..repeat();
    _enter = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 420))
      ..forward();
    _step = AnimationController(vsync: this, duration: _stepDur)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _next();
      })
      ..forward();
  }

  @override
  void dispose() {
    _step.dispose();
    _bg.dispose();
    _enter.dispose();
    super.dispose();
  }

  void _next() {
    if (!mounted) return;
    if (_page < _scenes.length - 1) {
      setState(() => _page++);
      _enter.forward(from: 0);
      _step.forward(from: 0);
    } else {
      _finish();
    }
  }

  void _go(int i) {
    if (i < 0 || i >= _scenes.length) return;
    setState(() => _page = i);
    _enter.forward(from: 0);
    _step.forward(from: 0);
  }

  Future<void> _finish() async {
    await AutoDemo.markSeen();
    if (!mounted) return;
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final s = _scenes[_page];
    final last = _page == _scenes.length - 1;
    return Scaffold(
      backgroundColor: AppColors.navy900,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bg,
              builder: (_, __) => CustomPaint(painter: _DemoBg(_bg.value)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _topBar(),
                _progress(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.05, 0),
                          end: Offset.zero,
                        ).animate(a),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(
                      key: ValueKey<int>(_page),
                      child: _body(s),
                    ),
                  ),
                ),
                _bottomBar(last),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── ШАПКА ───────────────────────────
  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.play_circle_fill_rounded,
                color: AppColors.navy900, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ОБУЧЕНИЕ',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'ПРИЛОЖЕНИЕ ПРОХОДИТ САМО · СМОТРИ НАЖАТИЯ',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _finish,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFF0A1220),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold.withOpacity(0.42)),
              ),
              child: const Text(
                'ПРОПУСТИТЬ',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: AppColors.gold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _progress() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          for (var i = 0; i < _scenes.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                height: 4,
                decoration: BoxDecoration(
                  color:
                      i <= _page ? AppColors.gold : const Color(0xFF1B2C44),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─────────────────────────── ТЕЛО ───────────────────────────
  Widget _body(_Scene s) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold.withOpacity(0.35)),
                ),
                child: Icon(s.icon, size: 21, color: AppColors.gold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      s.sub,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) => Stack(
                children: [
                  Positioned.fill(child: _stage(s)),
                  _finger(s, c.maxWidth, c.maxHeight),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < s.steps.length; i++) _stepRow(s.steps[i], i),
        ],
      ),
    );
  }

  Widget _stepRow(String text, int i) {
    return TweenAnimationBuilder<double>(
      key: ValueKey<String>('$_page-$i'),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 240 + i * 80),
      curve: Curves.easeOut,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset((1 - v) * 16, 0),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(
          children: [
            const Icon(Icons.bolt_rounded, size: 14, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: Color(0xFFC8D4E4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────── ПАЛЕЦ, ПОКАЗЫВАЮЩИЙ НАЖАТИЕ ───────────────────
  Widget _finger(_Scene s, double w, double h) {
    return AnimatedBuilder(
      animation: _step,
      builder: (_, __) {
        final raw = (_step.value / 0.72).clamp(0.0, 1.0);
        final t = Curves.easeInOut.transform(raw);
        final p = Offset.lerp(s.from, s.tap, t)!;
        final tapping = _step.value > 0.72;
        final k = tapping
            ? 1.0 +
                0.20 *
                    math.sin((_step.value - 0.72) / 0.28 * math.pi * 3)
            : 1.0;
        return Positioned(
          left: p.dx * w - 26,
          top: p.dy * h - 26,
          child: IgnorePointer(
            child: Transform.scale(
              scale: k,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.gold.withOpacity(tapping ? 0.34 : 0.16),
                  border: Border.all(
                    color: AppColors.gold.withOpacity(0.80),
                    width: 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(tapping ? 0.55 : 0.30),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: const Icon(Icons.touch_app_rounded,
                    size: 26, color: AppColors.goldLight),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Подсвечена ли кнопка кадра (палец дошёл и «нажал»).
  bool get _pressed => _step.value > 0.72;

  // ─────────────────────── СЦЕНА КАДРА ───────────────────────
  Widget _stage(_Scene s) {
    switch (s.kind) {
      case _Kind.splash:
        return _splashStage();
      case _Kind.menu:
        return _menuStage();
      case _Kind.client:
        return _clientStage();
      case _Kind.tree:
        return _treeStage();
      case _Kind.visual:
        return _visualStage();
      case _Kind.estimate:
        return _estimateStage();
      case _Kind.sheet:
        return _sheetStage();
      case _Kind.done:
        return _doneStage();
    }
  }

  Widget _panel({required Widget child, Color? border}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1220),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: border ?? AppColors.gold.withOpacity(0.30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.45),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  /// Кнопка с подсветкой, когда палец её «нажимает».
  Widget _btn(String text, {IconData? icon, bool ghost = false}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: double.infinity,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: ghost ? null : AppColors.goldGradient,
        color: ghost ? const Color(0xFF0B1524) : null,
        borderRadius: BorderRadius.circular(13),
        border: ghost
            ? Border.all(color: AppColors.gold.withOpacity(0.5))
            : null,
        boxShadow: _pressed
            ? [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.55),
                  blurRadius: 26,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: ghost ? AppColors.gold : AppColors.navy900,
            ),
          ),
          if (icon != null) ...[
            const SizedBox(width: 8),
            Icon(icon,
                size: 17, color: ghost ? AppColors.gold : AppColors.navy900),
          ],
        ],
      ),
    );
  }

  // ── КАДР 1: ЗАПУСК ──
  Widget _splashStage() {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ЗАМЕРЩИК ОКОН · ALMAS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < 4; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(
                    i == 3
                        ? Icons.check_circle_rounded
                        : Icons.check_rounded,
                    size: 13,
                    color: i == 3 ? AppColors.gold : const Color(0xFF3E5A7C),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    const [
                      'ИНИЦИАЛИЗАЦИЯ ЯДРА',
                      'ЗАГРУЗКА ПРАЙС-ЛИСТА',
                      'ПОДГОТОВКА ШАБЛОНОВ ОКОН',
                      'СИСТЕМА ГОТОВА',
                    ][i],
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: i == 3
                          ? AppColors.goldLight
                          : const Color(0xFF6E819A),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(height: 4, color: const Color(0xFF1B2C44)),
                FractionallySizedBox(
                  widthFactor: 1,
                  child: Container(
                    height: 4,
                    decoration:
                        const BoxDecoration(gradient: AppColors.goldGradient),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _btn('НАЧАТЬ РАБОТУ', icon: Icons.arrow_forward_rounded),
        ],
      ),
    );
  }

  // ── КАДР 2: ГЛАВНОЕ МЕНЮ ──
  Widget _menuStage() {
    const items = [
      ['СОЗДАТЬ ЗАМЕР', 'Новый расчёт по шагам'],
      ['СОХРАНЁННЫЕ ЗАМЕРЫ', 'Архив замеров'],
      ['НАСТРОЙКИ ПРАЙСА', 'Себе · клиенту · монтажнику'],
      ['СЕРВИС И РЕМОНТ', 'Заявки и работы'],
      ['ПРОВЕРИТЬ ОБНОВЛЕНИЕ', 'Версия и обновления'],
    ];
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Панель замерщика',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < items.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: i == 0
                    ? const Color(0xFF12233A)
                    : const Color(0xFF0B1524),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: i == 0
                      ? AppColors.gold.withOpacity(_pressed ? 1.0 : 0.80)
                      : const Color(0xFF1B2C44),
                ),
                boxShadow: (i == 0 && _pressed)
                    ? [
                        BoxShadow(
                          color: AppColors.gold.withOpacity(0.45),
                          blurRadius: 20,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.arrow_forward_rounded,
                        size: 16, color: AppColors.gold),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i][0],
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          items[i][1],
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF7E93AC),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── КАДР 3: ДАННЫЕ КЛИЕНТА ──
  Widget _clientStage() {
    const fields = [
      ['ИМЯ КЛИЕНТА', 'Иванов Иван'],
      ['НОМЕР ТЕЛЕФОНА', '+7 900 000-00-00'],
      ['АДРЕС ОБЪЕКТА', 'ул. Ленина, 12'],
      ['КВАРТИРА · ЭТАЖ', '45 · 3'],
    ];
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ДАННЫЕ КЛИЕНТА',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          for (final f in fields) ...[
            Text(
              f[0],
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: Color(0xFF7E93AC),
              ),
            ),
            const SizedBox(height: 5),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFF0B1524),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF1B2C44)),
              ),
              child: Text(
                f[1],
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 9),
          ],
          _btn('ДАЛЕЕ', icon: Icons.arrow_forward_rounded),
        ],
      ),
    );
  }

  // ── КАДР 4: ДЕРЕВО «ЧТО ДЕЛАЕМ» ──
  /// Дерево едет влево-вправо (как будто его тянут пальцем),
  /// а активная карточка на каждом уровне подсвечивается по очереди.
  Widget _treeStage() {
    const cols = [
      ['ЗАМЕР', 'МОНТАЖ', 'РЕМОНТ', 'РЕКЛАМАЦИИ'],
      ['ОКНО', 'БАЛКОННЫЙ БЛОК', 'БАЛКОН', 'ЛОДЖИЯ'],
      ['ПРОФИЛЬ 60 ММ', 'ПРОФИЛЬ 70 ММ'],
      ['REHAU', 'VEKA', 'KBE'],
      ['GRAZIO · 70', 'BLITZ NEW · 60'],
      ['КИРПИЧКА', 'ПАНЕЛЬКА', 'ХРУЩЁВКА'],
    ];
    const chosen = [0, 1, 1, 0, 0, 0];
    return _panel(
      border: AppColors.gold.withOpacity(0.55),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.swipe_rounded, size: 15, color: AppColors.gold),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ДВИГАЙ ДЕРЕВО ПАЛЬЦЕМ →',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: AppColors.gold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 196,
            child: AnimatedBuilder(
              animation: _step,
              builder: (_, __) {
                // Дерево само едет влево-вправо — как будто его тянут пальцем.
                final shift = math.sin(_step.value * math.pi * 2) * 44;
                // Какой уровень сейчас «выбирается».
                final level = (_step.value * cols.length)
                    .floor()
                    .clamp(0, cols.length - 1);
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      Positioned(
                        left: -shift,
                        top: 0,
                        bottom: 0,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var c = 0; c < cols.length; c++) ...[
                              if (c > 0)
                                SizedBox(
                                  width: 30,
                                  child: CustomPaint(
                                    size: const Size(30, 196),
                                    painter: _BranchPainter(_step.value),
                                  ),
                                ),
                              SizedBox(
                                width: 128,
                                child: Column(
                                  children: [
                                    for (var r = 0; r < cols[c].length; r++)
                                      _treeCard(
                                        cols[c][r],
                                        active: c <= level && chosen[c] == r,
                                        done: c < level,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF12233A),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.gold.withOpacity(0.7)),
                ),
                child: const Text(
                  '☑ ОТЛИВ  ☑ ПОДОКОННИК  ☑ ОТКОСЫ',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    color: AppColors.gold,
                  ),
                ),
              ),
              const Spacer(),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: _pressed
                      ? [
                          BoxShadow(
                            color: AppColors.gold.withOpacity(0.55),
                            blurRadius: 22,
                          ),
                        ]
                      : null,
                ),
                child: const Text(
                  'ПОДТВЕРДИТЬ (3)',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppColors.navy900,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _treeCard(String title, {required bool active, required bool done}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 128,
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF12233A) : const Color(0xFF0B1524),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: active
              ? AppColors.gold.withOpacity(0.85)
              : const Color(0xFF1B2C44),
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.30),
                  blurRadius: 14,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
                color: active ? AppColors.gold : Colors.white,
              ),
            ),
          ),
          if (done)
            const Icon(Icons.check_rounded, size: 13, color: AppColors.gold),
        ],
      ),
    );
  }

  // ── КАДР 5: ВИЗУАЛЬНЫЙ ЗАМЕР (реальный чертёж приложения) ──
  Widget _visualStage() {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0B1524),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.gold.withOpacity(0.30)),
            ),
            child: const Text(
              'БАЛКОННЫЙ БЛОК · ПРОФИЛЬ 70 ММ · REHAU · GRAZIO · 70 · КИРПИЧКА',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: IgnorePointer(
                child: WindowVisual(
                  sashes: 1,
                  arched: false,
                  selectedGlass: 1,
                  onGlass: (_) {},
                  balcony: true,
                  doorOnLeft: false,
                  doorKind: 1,
                  winParts: 1,
                  winCellModes: const [0],
                  widthMm: 2000,
                  heightMm: 2100,
                  winWidthMm: 1298,
                  winHeightMm: 1400,
                  doorWidthMm: 700,
                  glassLabel: '2-КАМ',
                  glassThk: 32,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── КАДР 6: СМЕТА ──
  Widget _estimateStage() {
    const rows = [
      ['ПЛОЩАДЬ ИЗДЕЛИЯ', '4,20 м²'],
      ['ПРОФИЛЬ · REHAU · GRAZIO · 70', 'включено'],
      ['СТЕКЛОПАКЕТ 2-КАМ · 32 ММ', 'включено'],
      ['С ОТЛИВОМ · С ПОДОКОННИКОМ · С ОТКОСАМИ', 'включено'],
    ];
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'СМЕТА',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      size: 13, color: AppColors.gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      r[0],
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC8D4E4),
                      ),
                    ),
                  ),
                  Text(
                    r[1],
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF12233A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.gold.withOpacity(0.7)),
            ),
            child: const Column(
              children: [
                Text(
                  'ИТОГО',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    color: Color(0xFF7E93AC),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '38 400 ₽',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _btn('ЗАМЕРНЫЙ ЛИСТ', icon: Icons.receipt_long_rounded),
        ],
      ),
    );
  }

  // ── КАДР 7: ЗАМЕРНЫЙ ЛИСТ (балконный блок + комплектация) ──
  Widget _sheetStage() {
    return _panel(
      border: AppColors.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded,
                  size: 16, color: AppColors.gold),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ЗАКАЗ · ЗК-0001',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'ГОТОВО',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppColors.gold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IgnorePointer(
                    child: WindowVisual(
                      sashes: 1,
                      arched: false,
                      selectedGlass: 1,
                      onGlass: (_) {},
                      balcony: true,
                      doorOnLeft: false,
                      doorKind: 1,
                      winParts: 1,
                      winCellModes: const [0],
                      widthMm: 2000,
                      heightMm: 2100,
                      winWidthMm: 1298,
                      winHeightMm: 1400,
                      doorWidthMm: 700,
                      glassLabel: '2-КАМ',
                      glassThk: 32,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _sheetRow('КЛИЕНТ', 'Иванов Иван'),
                  _sheetRow('АДРЕС', 'ул. Ленина, 12 · кв. 45 · эт. 3'),
                  _sheetRow('ИЗДЕЛИЕ', 'ЗАМЕР · БАЛКОННЫЙ БЛОК'),
                  _sheetRow('ПРОФИЛЬ', 'ПРОФИЛЬ 70 ММ · REHAU · GRAZIO · 70'),
                  _sheetRow('СТЕКЛОПАКЕТ', '2-КАМ · 32 ММ'),
                  _sheetRow('ГАБАРИТ', '2000 × 2100 ММ'),
                  _sheetRow('ОКНО', '1298 × 1400 ММ'),
                  _sheetRow('ДВЕРЬ', '700 ММ · СТЕКЛО + СЭНДВИЧ'),
                  _sheetRow('КОМПЛЕКТАЦИЯ',
                      'С ОТЛИВОМ · С ПОДОКОННИКОМ · С ОТКОСАМИ'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _btn('КОПИРОВАТЬ', ghost: true),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _btn('ОТПРАВИТЬ', icon: Icons.send_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sheetRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              k,
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: Color(0xFF7E93AC),
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                height: 1.25,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── КАДР 8: ГОТОВО ──
  Widget _doneStage() {
    return _panel(
      border: AppColors.gold,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.45),
                  blurRadius: 30,
                ),
              ],
            ),
            child: const Icon(Icons.check_rounded,
                size: 46, color: AppColors.navy900),
          ),
          const SizedBox(height: 18),
          const Text(
            'ЗАМЕР ГОТОВ',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'ЛИСТ СОХРАНЁН В АРХИВ · ВОЗВРАТ В ПАНЕЛЬ ЗАМЕРЩИКА',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 20),
          _btn('В ГЛАВНОЕ МЕНЮ', icon: Icons.home_rounded),
        ],
      ),
    );
  }

  // ─────────────────────────── НИЗ ───────────────────────────
  Widget _bottomBar(bool last) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Row(
        children: [
          if (_page > 0) ...[
            GestureDetector(
              onTap: () => _go(_page - 1),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A1220),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.gold.withOpacity(0.42)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.arrow_back_rounded,
                        size: 16, color: AppColors.gold),
                    SizedBox(width: 7),
                    Text(
                      'НАЗАД',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.9,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: GestureDetector(
              onTap: last ? _finish : () => _go(_page + 1),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      last ? 'В ГЛАВНОЕ МЕНЮ' : 'ДАЛЕЕ',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppColors.navy900,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      last ? Icons.home_rounded : Icons.arrow_forward_rounded,
                      size: 17,
                      color: AppColors.navy900,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ФОН АВТО-ДЕМО — тёмный градиент + золотые орбы
/// ═══════════════════════════════════════════════════════════════════
class _DemoBg extends CustomPainter {
  _DemoBg(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B1522), Color(0xFF060C16)],
        ).createShader(rect),
    );
    _orb(canvas, size, 0.20, 0.16, 0.55, AppColors.gold, 0.14, 0.0);
    _orb(canvas, size, 0.84, 0.74, 0.60, const Color(0xFF2E6FB8), 0.16, 0.4);
    _orb(canvas, size, 0.50, 0.96, 0.46, AppColors.bronze, 0.10, 0.7);
  }

  void _orb(Canvas canvas, Size size, double cx, double cy, double r,
      Color color, double alpha, double phase) {
    final ang = t * math.pi * 2 + phase * math.pi * 2;
    final ox = cx + math.sin(ang) * 0.05;
    final oy = cy + math.cos(ang * 0.8) * 0.04;
    final center = Offset(ox * size.width, oy * size.height);
    final radius = r * size.width;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(center, radius, [
          color.withOpacity(alpha),
          color.withOpacity(0.0),
        ]),
    );
  }

  @override
  bool shouldRepaint(covariant _DemoBg old) => old.t != t;
}

/// ═══════════════════════════════════════════════════════════════════
///  ЛИНИЯ-ВЕТКА С БЕГУЩЕЙ ИСКРОЙ (в кадре дерева)
/// ═══════════════════════════════════════════════════════════════════
class _BranchPainter extends CustomPainter {
  _BranchPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Offset(0, size.height * 0.16);
    final p2 = Offset(size.width, size.height * 0.16);
    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..cubicTo(p1.dx + 12, p1.dy, p2.dx - 12, p2.dy, p2.dx, p2.dy);

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = AppColors.gold.withOpacity(0.50),
    );

    for (final m in path.computeMetrics()) {
      final len = m.length;
      if (len <= 1) continue;
      for (var s = 0; s < 2; s++) {
        final f = (t + s / 2.0) % 1.0;
        final tan = m.getTangentForOffset(len * f);
        if (tan == null) continue;
        final a = math.sin(math.pi * f);
        if (a <= 0.02) continue;
        canvas.drawCircle(
          tan.position,
          4.0,
          Paint()
            ..color = AppColors.gold.withOpacity(0.22 * a)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
        );
        canvas.drawCircle(
          tan.position,
          1.6,
          Paint()..color = AppColors.goldLight.withOpacity(0.95 * a),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BranchPainter old) => old.t != t;
}
