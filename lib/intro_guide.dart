import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';
import 'window_visual.dart';

/// ═══════════════════════════════════════════════════════════════════
///  ИНСТРУКЦИЯ-ЗАСТАВКА  ·  v3.4.121
///  Энергичное видео-обучение по приложению:
///   • ПАЛЕЦ ЖМЁТ РЕАЛЬНЫЕ КНОПКИ — позиция берётся у самих кнопок
///     через GlobalKey, палец не «летает мимо»;
///   • ЧЕРТЁЖ — НАСТОЯЩИЙ виджет WindowVisual из приложения
///     (тот же художник, что и в мастере), стандарт — БАЛКОННЫЙ БЛОК;
///   • ДЕРЕВО отдельно: карточки едут пальцем влево-вправо;
///   • ФИНАЛ — ЗАМЕРНЫЙ ЛИСТ с чертежом балконного блока и списком
///     допов (откосы, подоконник, отлив) — списком, без отрисовки.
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
enum _Kind { splash, menu, client, tree, visual, estimate, sheet }

/// Один кадр инструкции.
class _Scene {
  const _Scene({
    required this.title,
    required this.sub,
    required this.icon,
    required this.kind,
    required this.steps,
    required this.taps,
    this.dragTree = false,
  });

  final String title;
  final String sub;
  final IconData icon;
  final _Kind kind;

  /// Строки-подсказки кадра (появляются каскадом).
  final List<String> steps;

  /// Сколько РЕАЛЬНЫХ кнопок палец нажимает в этом кадре.
  final int taps;

  /// Кадр дерева — карточки едут влево-вправо.
  final bool dragTree;
}

/// Кадры: от запуска до ГОТОВОГО ЗАМЕРНОГО ЛИСТА.
/// Названия — как в приложении (work_tree.dart, onboarding.dart).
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
    taps: 1,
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
    taps: 1,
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
      'ДАЛЕЕ',
    ],
    taps: 3,
  ),
  _Scene(
    title: 'ШАГ 2 · ЧТО ДЕЛАЕМ',
    sub: 'ДЕРЕВО ДВИГАЕТСЯ ПАЛЬЦЕМ ВЛЕВО-ВПРАВО',
    icon: Icons.account_tree_rounded,
    kind: _Kind.tree,
    steps: [
      'ЗАМЕР → БАЛКОННЫЙ БЛОК',
      'ПРОФИЛЬ 60 ММ → REHAU',
      'BLITZ NEW · 60 → КИРПИЧКА',
      'ГАЛОЧКИ: ОТЛИВ · ПОДОКОННИК · ОТКОСЫ',
      'ПОДТВЕРДИТЬ (3)',
    ],
    taps: 6,
    dragTree: true,
  ),
  _Scene(
    title: 'ШАГ 4 · ВИЗУАЛЬНЫЙ ЗАМЕР',
    sub: 'ЧЕРТЁЖ БАЛКОННОГО БЛОКА · ТАП ПО ЦИФРЕ',
    icon: Icons.window_rounded,
    kind: _Kind.visual,
    steps: [
      'ТАП ПО ЦИФРЕ — ВВОД РАЗМЕРА В ММ',
      'СВАЙП ВВЕРХ — 1-КАМ ⇄ 2-КАМ',
      'СВАЙП ВНИЗ — ТОЛЩИНА 24 / 32 / 40',
      'ЖМИ «СМЕТА»',
    ],
    taps: 3,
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
    taps: 1,
  ),
  _Scene(
    title: 'ШАГ 6 · ЗАМЕРНЫЙ ЛИСТ',
    sub: 'ЧЕРТЁЖ БАЛКОННОГО БЛОКА · ДОПЫ СПИСКОМ',
    icon: Icons.receipt_long_rounded,
    kind: _Kind.sheet,
    steps: [
      'ЗАКАЗ · ЗК-0001',
      'КЛИЕНТ И АДРЕС',
      'ЧЕРТЁЖ БАЛКОННОГО БЛОКА',
      'ДОПЫ: ОТЛИВ · ПОДОКОННИК · ОТКОСЫ',
      'КОПИРОВАТЬ ИЛИ ОТПРАВИТЬ',
    ],
    taps: 1,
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

  /// Текущий шаг нажатия внутри кадра (какую кнопку палец жмёт сейчас).
  int _step = 0;

  /// Палец: ходит ПО РЕАЛЬНЫМ КНОПКАМ и нажимает их.
  late final AnimationController _finger;

  /// Фон: медленно плывущие орбы.
  late final AnimationController _bg;

  /// Появление кадра.
  late final AnimationController _enter;

  /// Область кадра — в её координатах считаем позицию пальца.
  final GlobalKey _stageKey = GlobalKey();

  /// Ключи РЕАЛЬНЫХ кнопок: [кадр][номер нажатия].
  final List<List<GlobalKey>> _tapKeys = [
    for (final s in _scenes)
      [for (var i = 0; i < s.taps; i++) GlobalKey()],
  ];

  /// Горизонтальный скролл дерева (кадр 4).
  final ScrollController _treeScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _bg = AnimationController(
        vsync: this, duration: const Duration(seconds: 18))
      ..repeat();
    _enter = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 420))
      ..forward();
    _finger = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1150 * _scenes[0].taps),
    )
      ..addListener(_onTick)
      ..addStatusListener(_onStatus)
      ..forward();
  }

  @override
  void dispose() {
    _finger.dispose();
    _bg.dispose();
    _enter.dispose();
    _treeScroll.dispose();
    super.dispose();
  }

  /// Палец прошёл шаг — обновляем подсветку и двигаем дерево.
  void _onTick() {
    final s = _scenes[_page];
    final n = s.taps;
    final raw = _finger.value * n;
    final step = raw.floor().clamp(0, n - 1);
    if (step != _step) {
      setState(() => _step = step);
      if (s.dragTree) _centerTree(step);
    }
  }

  /// Палец нажал все кнопки кадра — едем дальше.
  void _onStatus(AnimationStatus st) {
    if (st != AnimationStatus.completed) return;
    if (_page < _scenes.length - 1) _go(_page + 1);
  }

  void _go(int i) {
    if (i < 0 || i >= _scenes.length) return;
    setState(() {
      _page = i;
      _step = 0;
    });
    _finger.duration = Duration(milliseconds: 1150 * _scenes[i].taps);
    _finger.forward(from: 0);
    _enter.forward(from: 0);
  }

  Future<void> _finish() async {
    await IntroGuide.markSeen();
    if (!mounted) return;
    widget.onDone();
  }

  /// Центр РЕАЛЬНОЙ кнопки в координатах кадра.
  Offset? _spot(int scene, int i) {
    if (i < 0) return null;
    final keys = _tapKeys[scene];
    if (i >= keys.length) return null;
    final ctx = keys[i].currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final g = box.localToGlobal(box.size.center(Offset.zero));
    final stage = _stageKey.currentContext?.findRenderObject();
    if (stage is! RenderBox) return null;
    return stage.globalToLocal(g);
  }

  /// Дерево: подвести нужную колонку к центру экрана.
  void _centerTree(int step) {
    const cols = [1, 2, 3, 4, 5];
    if (step >= cols.length) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_treeScroll.hasClients) return;
      final x = cols[step] * 166.0 +
          66.0 -
          _treeScroll.position.viewportDimension / 2;
      _treeScroll.animateTo(
        x.clamp(0.0, _treeScroll.position.maxScrollExtent).toDouble(),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
    });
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
                  child: Stack(
                    key: _stageKey,
                    children: [
                      Positioned.fill(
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
                            child: _stage(s, _step),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(child: _fingerLayer(s)),
                      ),
                    ],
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

  // ─────────────────────────── ПАЛЕЦ ───────────────────────────
  /// Палец идёт к РЕАЛЬНОЙ кнопке и нажимает её (сжатие + волна).
  Widget _fingerLayer(_Scene s) {
    return AnimatedBuilder(
      animation: _finger,
      builder: (_, __) {
        final n = s.taps;
        final raw = _finger.value * n;
        final step = raw.floor().clamp(0, n - 1);
        final f = (raw - step).clamp(0.0, 1.0);

        final cur = _spot(_page, step);
        if (cur == null) return const SizedBox.shrink();
        final prev = _spot(_page, step - 1) ?? cur;

        // Ход к кнопке — первая половина шага, потом НАЖАТИЕ.
        final move = Curves.easeInOut.transform((f / 0.45).clamp(0.0, 1.0));
        final pos = Offset.lerp(prev, cur, move)!;

        final press = f > 0.5;
        final wave = ((f - 0.5) / 0.5).clamp(0.0, 1.0);

        return Stack(
          children: [
            // Волна от нажатия.
            Positioned(
              left: pos.dx - 44,
              top: pos.dy - 44,
              child: Transform.scale(
                scale: 0.35 + wave * 0.9,
                child: Opacity(
                  opacity: (1 - wave) * 0.85,
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.gold, width: 2),
                    ),
                  ),
                ),
              ),
            ),
            // Палец.
            Positioned(
              left: pos.dx - 24,
              top: pos.dy - 24,
              child: Transform.scale(
                scale: press ? 0.84 : 1.0,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold.withOpacity(press ? 0.34 : 0.18),
                    border: Border.all(
                      color: AppColors.gold.withOpacity(0.85),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withOpacity(0.40),
                        blurRadius: 22,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.touch_app_rounded,
                      size: 25, color: AppColors.goldLight),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ─────────────────────────── КАДРЫ ───────────────────────────
  Widget _stage(_Scene s, int step) {
    switch (s.kind) {
      case _Kind.splash:
        return _splashStage(step);
      case _Kind.menu:
        return _menuStage(step);
      case _Kind.client:
        return _clientStage(step);
      case _Kind.tree:
        return _treeStage(step);
      case _Kind.visual:
        return _visualStage(step);
      case _Kind.estimate:
        return _estimateStage(step);
      case _Kind.sheet:
        return _sheetStage(step);
    }
  }

  Widget _panel({required Widget child, Color? border}) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Container(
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
      ),
    );
  }

  // ── КАДР 1: ЗАПУСК ──
  Widget _splashStage(int step) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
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
                Container(
                  height: 4,
                  decoration:
                      const BoxDecoration(gradient: AppColors.goldGradient),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _TapTarget(
            k: _tapKeys[0][0],
            child: _GoldBtn('НАЧАТЬ РАБОТУ', Icons.arrow_forward_rounded,
                active: step == 0),
          ),
        ],
      ),
    );
  }

  // ── КАДР 2: ГЛАВНОЕ МЕНЮ ──
  Widget _menuStage(int step) {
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
        mainAxisSize: MainAxisSize.min,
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
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: i == 0
                  ? _TapTarget(
                      k: _tapKeys[1][0],
                      child: _MenuCard(
                        title: items[i][0],
                        sub: items[i][1],
                        active: step == 0,
                      ),
                    )
                  : _MenuCard(
                      title: items[i][0],
                      sub: items[i][1],
                    ),
            ),
        ],
      ),
    );
  }

  // ── КАДР 3: ДАННЫЕ КЛИЕНТА ──
  Widget _clientStage(int step) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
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
          _TapTarget(
            k: _tapKeys[2][0],
            child: _Field(
              label: 'ИМЯ КЛИЕНТА',
              value: 'Иванов Иван',
              active: step == 0,
            ),
          ),
          const SizedBox(height: 10),
          _Field(label: 'НОМЕР ТЕЛЕФОНА', value: '+7 900 000-00-00'),
          const SizedBox(height: 10),
          _TapTarget(
            k: _tapKeys[2][1],
            child: _Field(
              label: 'АДРЕС ОБЪЕКТА',
              value: 'ул. Ленина, 12',
              active: step == 1,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: const [
              Expanded(child: _Field(label: 'КВАРТИРА', value: '45')),
              SizedBox(width: 10),
              Expanded(child: _Field(label: 'ЭТАЖ', value: '3')),
            ],
          ),
          const SizedBox(height: 14),
          _TapTarget(
            k: _tapKeys[2][2],
            child: _GoldBtn('ДАЛЕЕ', Icons.arrow_forward_rounded,
                active: step == 2),
          ),
        ],
      ),
    );
  }

  // ── КАДР 4: ДЕРЕВО «ЧТО ДЕЛАЕМ» ──
  /// Карточки едут влево-вправо — дерево можно тянуть пальцем.
  Widget _treeStage(int step) {
    const cols = <List<String>>[
      ['ЗАМЕР', 'МОНТАЖ', 'РЕМОНТ', 'РЕКЛАМАЦИИ'],
      [
        'ОКНО',
        'БАЛКОННЫЙ БЛОК',
        'БАЛКОН',
        'ЛОДЖИЯ',
        'ДВЕРЬ',
        'ОТКОСЫ',
        'ОТЛИВ',
        'ПОДОКОННИКИ',
        'ФАСАДНОЕ ОСТЕКЛЕНИЕ',
      ],
      ['ПРОФИЛЬ 60 ММ', 'ПРОФИЛЬ 70 ММ'],
      [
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
      ],
      ['BLITZ NEW · 60', 'GRAZIO · 70', 'DELIGHT · 70', 'INTELIO 80'],
      [
        'КИРПИЧКА',
        'ПАНЕЛЬКА',
        'ХРУЩЁВКА',
        'СТАЛИНКА',
        'ДЕРЕВЯНЫЙ ДОМ',
        'ИЗ БЛОКА',
      ],
      [
        'ПРОСТО ОКНО',
        'С ОТЛИВОМ',
        'С ПОДОКОННИКОМ',
        'С ОТКОСАМИ',
        'АБРИС',
        'ПСУЛ',
        'ОТМАЗКА',
        'ОТМАЗКА С ДВУХ СТОРОН',
      ],
    ];

    /// Куда палец жмёт: (колонка, строка) по шагам.
    const taps = <List<int>>[
      [1, 1],
      [2, 0],
      [3, 0],
      [4, 0],
      [5, 0],
    ];

    return _panel(
      border: AppColors.gold.withOpacity(0.55),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: const [
              Icon(Icons.swipe_rounded, size: 15, color: AppColors.gold),
              SizedBox(width: 8),
              Expanded(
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
            child: SingleChildScrollView(
              controller: _treeScroll,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < cols.length; c++) ...[
                    if (c > 0)
                      SizedBox(
                        width: 34,
                        height: 196,
                        child: CustomPaint(
                          size: const Size(34, 196),
                          painter: _BranchPainter(_finger.value),
                        ),
                      ),
                    SizedBox(
                      width: 132,
                      child: Column(
                        children: [
                          for (var r = 0; r < cols[c].length; r++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 7),
                              child: _treeCard(c, r, cols[c][r], taps, step),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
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
                child: Text(
                  step >= 5
                      ? '☑ С ОТЛИВОМ  ☑ С ПОДОКОННИКОМ  ☑ С ОТКОСАМИ'
                      : '☐ С ОТЛИВОМ  ☐ С ПОДОКОННИКОМ  ☐ С ОТКОСАМИ',
                  style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    color: AppColors.gold,
                  ),
                ),
              ),
              const Spacer(),
              _TapTarget(
                k: _tapKeys[3][5],
                child: _GoldBtn(
                  'ПОДТВЕРДИТЬ (3)',
                  Icons.check_rounded,
                  active: step == 5,
                  compact: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Карточка дерева. Если это цель нажатия — оборачиваем в ключ.
  Widget _treeCard(
      int c, int r, String title, List<List<int>> taps, int step) {
    var tapIndex = -1;
    for (var t = 0; t < taps.length; t++) {
      if (taps[t][0] == c && taps[t][1] == r) tapIndex = t;
    }
    final chosen = tapIndex >= 0 && step >= tapIndex;
    final active = tapIndex >= 0 && step == tapIndex;
    // Финальный уровень (комплектация) — мультивыбор галочками.
    final isMulti = c == 6;
    final checked = isMulti && step >= 5 && (r == 1 || r == 2 || r == 3);

    final card = _TreeCard(
      title: title,
      chosen: chosen,
      active: active,
      multi: isMulti,
      checked: checked,
    );
    if (tapIndex < 0) return card;
    return _TapTarget(k: _tapKeys[3][tapIndex], child: card);
  }

  // ── КАДР 5: ВИЗУАЛЬНЫЙ ЗАМЕР (НАСТОЯЩИЙ ЧЕРТЁЖ) ──
  Widget _visualStage(int step) {
    return Stack(
      children: [
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0B1524),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: AppColors.gold.withOpacity(0.30)),
                ),
                child: const Text(
                  'БАЛКОННЫЙ БЛОК · ПРОФИЛЬ 60 ММ · REHAU · '
                  'BLITZ NEW · 60 · КИРПИЧКА',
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
              // НАСТОЯЩИЙ чертёж приложения — тот же WindowVisual.
              _TapTarget(
                k: _tapKeys[4][0],
                child: const WindowVisual(
                  sashes: 1,
                  arched: false,
                  selectedGlass: 1,
                  onGlass: _noGlass,
                  balcony: true,
                  doorOnLeft: false,
                  doorKind: 1,
                  winParts: 1,
                  winCellModes: [0],
                  widthMm: 2000,
                  heightMm: 2100,
                  winWidthMm: 1298,
                  winHeightMm: 1400,
                  doorWidthMm: 700,
                  glassLabel: '2-КАМ',
                  glassThk: 32,
                ),
              ),
              const SizedBox(height: 10),
              _TapTarget(
                k: _tapKeys[4][2],
                child: _GoldBtn('СМЕТА', Icons.calculate_rounded,
                    active: step == 2),
              ),
            ],
          ),
        ),
        // ДИАЛОГ ВВОДА РАЗМЕРА — как в приложении (тап по цифре).
        if (step == 1)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.72),
              alignment: Alignment.center,
              padding: const EdgeInsets.all(18),
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF0B1524),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.gold.withOpacity(0.45)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ШИРИНА',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.3,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'ВВЕДИ РАЗМЕР В ММ',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: Color(0xFF7E93AC),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A1220),
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: AppColors.gold.withOpacity(0.55)),
                      ),
                      child: const Text(
                        '2000  ММ',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _TapTarget(
                      k: _tapKeys[4][1],
                      child: _GoldBtn('ОК', Icons.check_rounded,
                          active: step == 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ── КАДР 6: СМЕТА ──
  Widget _estimateStage(int step) {
    const rows = [
      ['ПЛОЩАДЬ ИЗДЕЛИЯ', '4,20 м²'],
      ['ПРОФИЛЬ · REHAU · BLITZ NEW · 60', 'включено'],
      ['СТЕКЛОПАКЕТ 2-КАМ · 32 ММ', 'включено'],
      ['С ОТЛИВОМ · С ПОДОКОННИКОМ · С ОТКОСАМИ', 'включено'],
    ];
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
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
                  '41 900 ₽',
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
          _TapTarget(
            k: _tapKeys[5][0],
            child: _GoldBtn('ЗАМЕРНЫЙ ЛИСТ', Icons.receipt_long_rounded,
                active: step == 0),
          ),
        ],
      ),
    );
  }

  // ── КАДР 7: ЗАМЕРНЫЙ ЛИСТ (ЧЕРТЁЖ + ДОПЫ СПИСКОМ) ──
  Widget _sheetStage(int step) {
    return _panel(
      border: AppColors.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded,
                  size: 16, color: AppColors.gold),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ЗАМЕРНЫЙ ЛИСТ · ЗАКАЗ ЗК-0001',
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
          // ЧЕРТЁЖ БАЛКОННОГО БЛОКА — настоящий, из приложения.
          const WindowVisual(
            sashes: 1,
            arched: false,
            selectedGlass: 1,
            onGlass: _noGlass,
            balcony: true,
            doorOnLeft: false,
            doorKind: 1,
            winParts: 1,
            winCellModes: [0],
            widthMm: 2000,
            heightMm: 2100,
            winWidthMm: 1298,
            winHeightMm: 1400,
            doorWidthMm: 700,
            glassLabel: '2-КАМ',
            glassThk: 32,
          ),
          const SizedBox(height: 10),
          _kv('КЛИЕНТ', 'Иванов Иван'),
          _kv('ТЕЛЕФОН', '+7 900 000-00-00'),
          _kv('АДРЕС', 'ул. Ленина, 12 · кв. 45 · эт. 3'),
          _kv('ИЗДЕЛИЕ',
              'ЗАМЕР · БАЛКОННЫЙ БЛОК · ПРОФИЛЬ 60 ММ · REHAU · '
              'BLITZ NEW · 60 · КИРПИЧКА'),
          _kv('РАЗМЕРЫ',
              'ВСЕГО 2000 × 2100 · ОКНО 1298 × 1400 · ДВЕРЬ 700 ММ'),
          _kv('СТЕКЛОПАКЕТ', '2-КАМ · 32 ММ'),
          // ДОПЫ — СПИСКОМ, без отрисовки (как просил Босс).
          _kv('КОМПЛЕКТАЦИЯ', 'С ОТЛИВОМ · С ПОДОКОННИКОМ · С ОТКОСАМИ'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _GhostBtn('КОПИРОВАТЬ', Icons.copy_rounded),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TapTarget(
                  k: _tapKeys[6][0],
                  child: _GoldBtn('ОТПРАВИТЬ', Icons.send_rounded,
                      active: step == 0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Строка «подпись — значение» в замерном листе.
  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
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
                letterSpacing: 1.0,
                color: Color(0xFF7E93AC),
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                height: 1.3,
                color: Colors.white,
              ),
            ),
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
}

/// Пустой колбэк для чертежа (в инструкции нажимать нечего).
void _noGlass(int _) {}

/// ═══════════════════════════════════════════════════════════════════
///  ОБЁРТКА РЕАЛЬНОЙ КНОПКИ — по её ключу палец находит точку нажатия
/// ═══════════════════════════════════════════════════════════════════
class _TapTarget extends StatelessWidget {
  const _TapTarget({required this.k, required this.child});
  final GlobalKey k;
  final Widget child;

  @override
  Widget build(BuildContext context) => KeyedSubtree(key: k, child: child);
}

/// ═══════════════════════════════════════════════════════════════════
///  ЗОЛОТАЯ КНОПКА (подсвечивается, когда палец её нажимает)
/// ═══════════════════════════════════════════════════════════════════
class _GoldBtn extends StatelessWidget {
  const _GoldBtn(this.text, this.icon,
      {this.active = false, this.compact = false});
  final String text;
  final IconData icon;
  final bool active;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: compact ? null : double.infinity,
      height: compact ? 38 : 46,
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 12)
          : EdgeInsets.zero,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(compact ? 11 : 13),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(active ? 0.55 : 0.25),
            blurRadius: active ? 24 : 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: compact ? 9.5 : 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: AppColors.navy900,
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: compact ? 14 : 17, color: AppColors.navy900),
        ],
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ПРОЗРАЧНАЯ КНОПКА (золотая рамка)
/// ═══════════════════════════════════════════════════════════════════
class _GhostBtn extends StatelessWidget {
  const _GhostBtn(this.text, this.icon);
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF0B1524),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.gold.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: AppColors.gold),
          const SizedBox(width: 7),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  КАРТОЧКА ПАНЕЛИ (главное меню)
/// ═══════════════════════════════════════════════════════════════════
class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.title,
    required this.sub,
    this.active = false,
  });
  final String title;
  final String sub;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF12233A) : const Color(0xFF0B1524),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: active
              ? AppColors.gold.withOpacity(0.85)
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
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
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
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ПОЛЕ ВВОДА (данные клиента)
/// ═══════════════════════════════════════════════════════════════════
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.value,
    this.active = false,
  });
  final String label;
  final String value;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
            color: active ? AppColors.gold : const Color(0xFF7E93AC),
          ),
        ),
        const SizedBox(height: 5),
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xFF0B1524),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active
                  ? AppColors.gold.withOpacity(0.75)
                  : const Color(0xFF1B2C44),
            ),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  КАРТОЧКА ДЕРЕВА (как в work_tree.dart)
/// ═══════════════════════════════════════════════════════════════════
class _TreeCard extends StatelessWidget {
  const _TreeCard({
    required this.title,
    required this.chosen,
    required this.active,
    required this.multi,
    required this.checked,
  });
  final String title;
  final bool chosen;
  final bool active;
  final bool multi;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    final on = multi ? checked : chosen;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 132,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(
        color: on ? const Color(0xFF12233A) : const Color(0xFF0B1524),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: on
              ? AppColors.gold.withOpacity(active ? 1.0 : 0.80)
              : const Color(0xFF1B2C44),
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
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
                letterSpacing: 0.4,
                color: on ? AppColors.gold : Colors.white,
              ),
            ),
          ),
          if (multi)
            Container(
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                color: checked ? AppColors.gold : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: checked ? AppColors.gold : const Color(0xFF3D5169),
                  width: 1.3,
                ),
              ),
              child: checked
                  ? const Icon(Icons.check_rounded,
                      size: 11, color: AppColors.navy900)
                  : null,
            ),
        ],
      ),
    );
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
