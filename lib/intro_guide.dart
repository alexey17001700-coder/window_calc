import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';

/// ═══════════════════════════════════════════════════════════════════
///  ИНСТРУКЦИЯ-ЗАСТАВКА  ·  v3.4.119
///  Энергичная анимированная инструкция по приложению:
///  • показывает НАЖАТИЯ пальцем и ПЕРЕХОДЫ по кнопкам;
///  • отдельно выделяет ДЕРЕВО — как его двигать пальцем влево-вправо;
///  • заканчивается ГОТОВЫМ ВИЗУАЛЬНЫМ ЗАМЕРОМ (чертёж + размеры).
///  Показывается при первом входе; повторно — кнопкой «ИНСТРУКЦИЯ».
/// ═══════════════════════════════════════════════════════════════════
class IntroGuide {
  static const String _key = 'window_calc_intro_seen';

  /// Смотрел ли замерщик инструкцию.
  static Future<bool> seen() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_key) ?? false;
  }

  /// Отметить инструкцию просмотренной.
  static Future<void> markSeen() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_key, true);
  }
}

/// Вид кадра инструкции.
enum _Kind { splash, menu, client, tree, visual, estimate, result }

/// Один кадр инструкции.
class _Scene {
  const _Scene({
    required this.title,
    required this.sub,
    required this.icon,
    required this.kind,
    required this.steps,
    required this.taps,
  });

  final String title;
  final String sub;
  final IconData icon;
  final _Kind kind;

  /// Строки-подсказки кадра (появляются каскадом).
  final List<String> steps;

  /// Точки нажатия пальцем — доли экрана (0..1).
  final List<Offset> taps;
}

/// Кадры инструкции: от запуска до ГОТОВОГО ВИЗУАЛЬНОГО ЗАМЕРА.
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
    taps: [Offset(0.5, 0.88)],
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
    taps: [Offset(0.5, 0.30)],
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
    taps: [Offset(0.5, 0.34), Offset(0.5, 0.52), Offset(0.5, 0.90)],
  ),
  _Scene(
    title: 'ШАГ 2 · ЧТО ДЕЛАЕМ',
    sub: 'ДЕРЕВО ДВИГАЕТСЯ ПАЛЬЦЕМ ВЛЕВО-ВПРАВО',
    icon: Icons.account_tree_rounded,
    kind: _Kind.tree,
    steps: [
      'ЗАМЕР → ОКНО',
      'ДВУХСТВОРЧАТОЕ → ПРОФИЛЬ 70 ММ',
      'REHAU → GRAZIO · 70 → КИРПИЧКА',
      'ГАЛОЧКИ: С ОТЛИВОМ · С ПОДОКОННИКОМ',
      'ПОДТВЕРДИТЬ (2)',
    ],
    taps: [
      Offset(0.22, 0.42),
      Offset(0.55, 0.42),
      Offset(0.85, 0.55),
      Offset(0.5, 0.90),
    ],
  ),
  _Scene(
    title: 'ШАГ 4 · ВИЗУАЛЬНЫЙ ЗАМЕР',
    sub: 'ТАП ПО ЦИФРЕ · СВАЙП ПО СТЕКЛУ',
    icon: Icons.window_rounded,
    kind: _Kind.visual,
    steps: [
      'ТАП ПО ЦИФРЕ — ВВОД РАЗМЕРА В ММ',
      'СВАЙП ВВЕРХ — 1-КАМ ⇄ 2-КАМ',
      'СВАЙП ВНИЗ — ТОЛЩИНА 24 / 32 / 40',
      'ТАП ПО СТВОРКЕ — РЕЖИМ ОТКРЫВАНИЯ',
    ],
    taps: [
      Offset(0.5, 0.42),
      Offset(0.5, 0.28),
      Offset(0.5, 0.62),
      Offset(0.5, 0.90),
    ],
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
    taps: [Offset(0.5, 0.90)],
  ),
  _Scene(
    title: 'ГОТОВЫЙ ВИЗУАЛЬНЫЙ ЗАМЕР',
    sub: 'ЧЕРТЁЖ · РАЗМЕРЫ · НОМЕР ЗАКАЗА',
    icon: Icons.verified_rounded,
    kind: _Kind.result,
    steps: [
      'ОКНО 1300 × 1400 ММ',
      'ДВУХСТВОРЧАТОЕ · ПРОФИЛЬ 70 ММ',
      'REHAU · GRAZIO · 70 · КИРПИЧКА',
      'С ОТЛИВОМ · С ПОДОКОННИКОМ',
      'ЗК-0001 · КОПИРОВАТЬ И ОТПРАВИТЬ',
    ],
    taps: [Offset(0.5, 0.92)],
  ),
];

/// ═══════════════════════════════════════════════════════════════════
///  ЭКРАН ИНСТРУКЦИИ
/// ═══════════════════════════════════════════════════════════════════
class IntroGuideScreen extends StatefulWidget {
  const IntroGuideScreen({super.key, required this.onDone});

  /// Закрыть инструкцию (пропуск или завершение).
  final VoidCallback onDone;

  @override
  State<IntroGuideScreen> createState() => _IntroGuideScreenState();
}

class _IntroGuideScreenState extends State<IntroGuideScreen>
    with TickerProviderStateMixin {
  int _page = 0;
  Timer? _timer;

  /// Палец: ходит по точкам нажатия.
  late final AnimationController _finger;

  /// Фон: медленно плывущие орбы.
  late final AnimationController _bg;

  /// Появление кадра.
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _finger = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat();
    _bg = AnimationController(
        vsync: this, duration: const Duration(seconds: 18))
      ..repeat();
    _enter = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 420))
      ..forward();
    // Кадры сменяются сами — энергично, без ожидания.
    _timer = Timer.periodic(const Duration(milliseconds: 5200), (_) {
      if (!mounted) return;
      if (_page < _scenes.length - 1) _go(_page + 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _finger.dispose();
    _bg.dispose();
    _enter.dispose();
    super.dispose();
  }

  void _go(int i) {
    if (i < 0 || i >= _scenes.length) return;
    setState(() => _page = i);
    _enter.forward(from: 0);
    _finger.forward(from: 0);
  }

  Future<void> _finish() async {
    await IntroGuide.markSeen();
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
              builder: (_, __) => CustomPaint(painter: _IntroBg(_bg.value)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _topBar(),
                _progress(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.06, 0),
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
                  'ИНСТРУКЦИЯ',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'КАК РАБОТАТЬ С ПРИЛОЖЕНИЕМ',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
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
            if (i > 0) const SizedBox(width: 5),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                height: 4,
                decoration: BoxDecoration(
                  color: i <= _page
                      ? AppColors.gold
                      : const Color(0xFF1B2C44),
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
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: AppColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: _stage(s)),
                // ── ПАЛЕЦ, ПОКАЗЫВАЮЩИЙ НАЖАТИЯ ──
                AnimatedBuilder(
                  animation: _finger,
                  builder: (_, __) {
                    final p = _fingerPos(_finger.value, s.taps);
                    final pulse =
                        1.0 + 0.18 * math.sin(_finger.value * math.pi * 6);
                    return Positioned(
                      left: p.dx * MediaQuery.of(context).size.width - 26,
                      top: p.dy * (MediaQuery.of(context).size.height * 0.62) -
                          26,
                      child: IgnorePointer(
                        child: Transform.scale(
                          scale: pulse,
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.gold.withOpacity(0.18),
                              border: Border.all(
                                color: AppColors.gold.withOpacity(0.75),
                                width: 1.6,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.gold.withOpacity(0.35),
                                  blurRadius: 22,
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
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // ── СТРОКИ-ПОДСКАЗКИ КАДРА ──
          for (var i = 0; i < s.steps.length; i++)
            _stepRow(s.steps[i], i),
        ],
      ),
    );
  }

  Widget _stepRow(String text, int i) {
    return TweenAnimationBuilder<double>(
      key: ValueKey<String>('$_page-$i'),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 260 + i * 90),
      curve: Curves.easeOut,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset((1 - v) * 18, 0),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            const Icon(Icons.bolt_rounded, size: 14, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: Color(0xFFC8D4E4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
      case _Kind.result:
        return _resultStage();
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
          for (final l in const [
            'ИНИЦИАЛИЗАЦИЯ ЯДРА',
            'ЗАГРУЗКА ПРАЙС-ЛИСТА',
            'ПОДГОТОВКА ШАБЛОНОВ ОКОН',
            'СИСТЕМА ГОТОВА',
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      size: 13, color: AppColors.gold),
                  const SizedBox(width: 8),
                  Text(
                    l,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: Color(0xFF9FB0C6),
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
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Text(
              'НАЧАТЬ РАБОТУ',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: AppColors.navy900,
              ),
            ),
          ),
        ],
      ),
    );
  }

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
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: i == 0
                    ? const Color(0xFF12233A)
                    : const Color(0xFF0B1524),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: i == 0
                      ? AppColors.gold.withOpacity(0.80)
                      : const Color(0xFF1B2C44),
                ),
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
          const SizedBox(height: 12),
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
            const SizedBox(height: 10),
          ],
          Container(
            width: double.infinity,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Text(
              'ДАЛЕЕ',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: AppColors.navy900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ДЕРЕВО: карточки едут влево-вправо, по линиям бегут искры.
  Widget _treeStage() {
    const cols = [
      ['ЗАМЕР', 'МОНТАЖ', 'РЕМОНТ', 'РЕКЛАМАЦИИ'],
      ['ОКНО', 'БАЛКОННЫЙ БЛОК', 'БАЛКОН', 'ЛОДЖИЯ'],
      ['ДВУХСТВОРЧАТОЕ', 'ТРЁХСТВОРЧАТОЕ', 'ФИГУРНОЕ'],
      ['ПРОФИЛЬ 70 ММ', 'ПРОФИЛЬ 60 ММ'],
      ['REHAU', 'VEKA', 'KBE'],
      ['GRAZIO · 70', 'BLITZ NEW · 60'],
      ['КИРПИЧКА', 'ПАНЕЛЬКА', 'ХРУЩЁВКА'],
    ];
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
            height: 210,
            child: AnimatedBuilder(
              animation: _finger,
              builder: (_, __) {
                // Дерево само едет влево-вправо — как будто его тянут пальцем.
                final shift = math.sin(_finger.value * math.pi * 2) * 46;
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
                                  width: 34,
                                  child: CustomPaint(
                                    size: const Size(34, 210),
                                    painter: _BranchPainter(_finger.value),
                                  ),
                                ),
                              SizedBox(
                                width: 132,
                                child: Column(
                                  children: [
                                    for (var r = 0; r < cols[c].length; r++)
                                      Container(
                                        width: 132,
                                        margin:
                                            const EdgeInsets.only(bottom: 7),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 9, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: (c <= 2 && r == 0)
                                              ? const Color(0xFF12233A)
                                              : const Color(0xFF0B1524),
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          border: Border.all(
                                            color: (c <= 2 && r == 0)
                                                ? AppColors.gold
                                                    .withOpacity(0.80)
                                                : const Color(0xFF1B2C44),
                                          ),
                                        ),
                                        child: Text(
                                          cols[c][r],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.4,
                                            color: (c <= 2 && r == 0)
                                                ? AppColors.gold
                                                : Colors.white,
                                          ),
                                        ),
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
                  '☑ С ОТЛИВОМ   ☑ С ПОДОКОННИКОМ',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.gold,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Text(
                  'ПОДТВЕРДИТЬ (2)',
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

  /// ВИЗУАЛЬНЫЙ ЗАМЕР: чертёж + подсказки свайпов.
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
              'ОКНО · ДВУХСТВОРЧАТОЕ · ПРОФИЛЬ 70 ММ · REHAU · GRAZIO · 70',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 190,
            child: AnimatedBuilder(
              animation: _finger,
              builder: (_, __) => CustomPaint(
                size: const Size(double.infinity, 190),
                painter: _WindowPainter(
                  t: _finger.value,
                  widthMm: 1300,
                  heightMm: 1400,
                  glassLabel: '2-КАМ',
                  glassThk: 32,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'ТАП ПО ЦИФРЕ — ВВОД РАЗМЕРА · СВАЙП ВВЕРХ — КАМЕРНОСТЬ · '
            'СВАЙП ВНИЗ — ТОЛЩИНА',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: Color(0xFF7E93AC),
            ),
          ),
        ],
      ),
    );
  }

  Widget _estimateStage() {
    const rows = [
      ['ПЛОЩАДЬ ИЗДЕЛИЯ', '1,82 м²'],
      ['ПРОФИЛЬ · REHAU · GRAZIO · 70', 'включено'],
      ['СТЕКЛОПАКЕТ 2-КАМ · 32 ММ', 'включено'],
      ['С ОТЛИВОМ · С ПОДОКОННИКОМ', 'включено'],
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
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC8D4E4),
                      ),
                    ),
                  ),
                  Text(
                    r[1],
                    style: const TextStyle(
                      fontSize: 9.5,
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
          Container(
            width: double.infinity,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Text(
              'ЗАМЕРНЫЙ ЛИСТ',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: AppColors.navy900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ФИНАЛ: ГОТОВЫЙ ВИЗУАЛЬНЫЙ ЗАМЕР — чертёж с размерами и номером заказа.
  Widget _resultStage() {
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
          const SizedBox(height: 10),
          SizedBox(
            height: 200,
            child: AnimatedBuilder(
              animation: _finger,
              builder: (_, __) => CustomPaint(
                size: const Size(double.infinity, 200),
                painter: _WindowPainter(
                  t: _finger.value,
                  widthMm: 1300,
                  heightMm: 1400,
                  glassLabel: '2-КАМ',
                  glassThk: 32,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'ОКНО · ДВУХСТВОРЧАТОЕ · ПРОФИЛЬ 70 ММ · REHAU · GRAZIO · 70 · '
            'КИРПИЧКА · С ОТЛИВОМ · С ПОДОКОННИКОМ',
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: Color(0xFFC8D4E4),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B1524),
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(color: AppColors.gold.withOpacity(0.5)),
                  ),
                  child: const Text(
                    'КОПИРОВАТЬ',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.gold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Text(
                    'ОТПРАВИТЬ',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.navy900,
                    ),
                  ),
                ),
              ),
            ],
          ),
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
                      last ? 'НАЧАТЬ РАБОТУ' : 'ДАЛЕЕ',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppColors.navy900,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      last
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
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

  /// Позиция пальца: плавный ход по точкам нажатия кадра.
  Offset _fingerPos(double t, List<Offset> taps) {
    if (taps.isEmpty) return const Offset(0.5, 0.5);
    if (taps.length == 1) return taps[0];
    final segs = taps.length - 1;
    final raw = t * segs;
    final i = raw.floor().clamp(0, segs - 1);
    final f = (raw - i).clamp(0.0, 1.0);
    final e = Curves.easeInOut.transform(f);
    return Offset.lerp(taps[i], taps[i + 1], e)!;
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ФОН ИНСТРУКЦИИ — тёмный градиент + золотые орбы
/// ═══════════════════════════════════════════════════════════════════
class _IntroBg extends CustomPainter {
  _IntroBg(this.t);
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
  bool shouldRepaint(covariant _IntroBg old) => old.t != t;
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

/// ═══════════════════════════════════════════════════════════════════
///  ЧЕРТЁЖ ОКНА: рама, створки, размерные линии, стеклопакет
/// ═══════════════════════════════════════════════════════════════════
class _WindowPainter extends CustomPainter {
  _WindowPainter({
    required this.t,
    required this.widthMm,
    required this.heightMm,
    required this.glassLabel,
    required this.glassThk,
  });

  final double t;
  final int widthMm;
  final int heightMm;
  final String glassLabel;
  final int glassThk;

  @override
  void paint(Canvas canvas, Size size) {
    const padL = 40.0;
    const padT = 30.0;
    const padR = 16.0;
    const padB = 26.0;

    final w = size.width - padL - padR;
    final h = size.height - padT - padB;
    if (w <= 10 || h <= 10) return;

    final frame = Rect.fromLTWH(padL, padT, w, h);

    // ── рама ──
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame, const Radius.circular(6)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..color = AppColors.gold,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame, const Radius.circular(6)),
      Paint()..color = const Color(0xFF0E1B2C),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame, const Radius.circular(6)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..color = AppColors.gold,
    );

    // ── створки: делим пополам ──
    final midX = frame.left + w / 2;
    canvas.drawLine(
      Offset(midX, frame.top),
      Offset(midX, frame.bottom),
      Paint()
        ..strokeWidth = 2.4
        ..color = AppColors.gold.withOpacity(0.85),
    );

    // ── стёкла ──
    final glassPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF2E6FB8).withOpacity(0.30),
          const Color(0xFF9FB0C6).withOpacity(0.10),
        ],
      ).createShader(frame);
    final g1 = Rect.fromLTRB(frame.left + 5, frame.top + 5, midX - 3, frame.bottom - 5);
    final g2 = Rect.fromLTRB(midX + 3, frame.top + 5, frame.right - 5, frame.bottom - 5);
    canvas.drawRect(g1, glassPaint);
    canvas.drawRect(g2, glassPaint);

    // ── подпись стеклопакета в углу ──
    _text(canvas, '$glassLabel · $glassThk ММ', Offset(g1.left + 6, g1.top + 6),
        9, AppColors.goldLight, FontWeight.w800);

    // ── размерная линия ШИРИНА (сверху) ──
    _dimH(canvas, frame.left, frame.right, frame.top - 14, '$widthMm');
    // ── размерная линия ВЫСОТА (слева) ──
    _dimV(canvas, frame.top, frame.bottom, frame.left - 16, '$heightMm');

    // ── бегущая искра по периметру рамы ──
    final per = Path()
      ..addRRect(RRect.fromRectAndRadius(frame, const Radius.circular(6)));
    for (final m in per.computeMetrics()) {
      final len = m.length;
      if (len <= 1) continue;
      final f = t % 1.0;
      final tan = m.getTangentForOffset(len * f);
      if (tan == null) continue;
      canvas.drawCircle(
        tan.position,
        5.0,
        Paint()
          ..color = AppColors.gold.withOpacity(0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.4),
      );
      canvas.drawCircle(
        tan.position,
        2.0,
        Paint()..color = AppColors.goldLight,
      );
    }
  }

  void _dimH(Canvas canvas, double x1, double x2, double y, String label) {
    final p = Paint()
      ..strokeWidth = 1.2
      ..color = AppColors.gold.withOpacity(0.75);
    canvas.drawLine(Offset(x1, y), Offset(x2, y), p);
    canvas.drawLine(Offset(x1, y - 4), Offset(x1, y + 4), p);
    canvas.drawLine(Offset(x2, y - 4), Offset(x2, y + 4), p);
    _text(canvas, label, Offset((x1 + x2) / 2 - 12, y - 14), 10, AppColors.gold,
        FontWeight.w800);
  }

  void _dimV(Canvas canvas, double y1, double y2, double x, String label) {
    final p = Paint()
      ..strokeWidth = 1.2
      ..color = AppColors.gold.withOpacity(0.75);
    canvas.drawLine(Offset(x, y1), Offset(x, y2), p);
    canvas.drawLine(Offset(x - 4, y1), Offset(x + 4, y1), p);
    canvas.drawLine(Offset(x - 4, y2), Offset(x + 4, y2), p);
    _text(canvas, label, Offset(x - 34, (y1 + y2) / 2), 10, AppColors.gold,
        FontWeight.w800);
  }

  void _text(Canvas canvas, String s, Offset at, double size, Color color,
      FontWeight weight) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant _WindowPainter old) => old.t != t;
}
