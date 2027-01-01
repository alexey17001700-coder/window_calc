import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';
import 'screen_flash.dart';
import 'measure_history.dart';
import 'measure_sizes.dart';
import 'measure_sheet.dart';
import 'order_number.dart';
import 'price_estimate.dart';
import 'window_visual.dart';
import 'window_extras.dart';
import 'work_tree.dart';
import 'guide_layer.dart';

/// ═══════════════════════════════════════════════════════════════════
///  ПРЕМИАЛЬНЫЙ ЭКРАН  ·  v3.4.17
///  Пять шагов мастера:
///    1) «ДАННЫЕ КЛИЕНТА» — карточка с полями;
///    2) «ЧТО ДЕЛАЕМ» — дерево НА ЭКРАНЕ + мультивыбор комплектации;
///    3) «РАЗМЕРЫ» — по одному экрану на каждый отмеченный пункт,
///       ввод в ММ или СМ (программа определяет сама и переводит в ММ);
///    4) «ВИЗУАЛЬНЫЙ ЗАМЕР» — нарисованное окно + выбор стеклопакета;
///    5) «ЗАМЕРНЫЙ ЛИСТ» — итог в ММ, копирование и отправка листа.
/// ═══════════════════════════════════════════════════════════════════
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinish,
    this.onBack,
    this.auto = false,
    this.draft,
  });
  final VoidCallback onFinish;

  /// СОХРАНЁННЫЙ ЗАМЕР: если задан — мастер открывается с его данными,
  /// а правки сохраняются как ДУБЛЬ (оригинал не трогаем).
  final MeasureRecord? draft;

  /// Возврат на главный экран (заставка с проверкой обновлений).
  final VoidCallback? onBack;

  /// АВТО-РЕЖИМ (обучение): мастер проходит САМ — заполняет поля
  /// заглушками, выбирает дерево, идёт по шагам и возвращает в меню.
  final bool auto;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _addr = TextEditingController();
  final TextEditingController _flat = TextEditingController();
  final TextEditingController _floor = TextEditingController();

  /// Пробегающий блик по карточке (медленный и мягкий).
  late final AnimationController _shine;

  /// Плавный ход блика: разгон и торможение без рывков.
  late final Animation<double> _shineT;

  /// Шаг мастера: 0 — клиент, 1 — дерево, 2 — размеры, 3 — визуальный замер,
  /// 4 — замерный лист (отправка).
  int _step = 0;

  // ─── ОБУЧЕНИЕ: палец-курсор + крупные подсказки ───
  /// Кнопка, на которую сейчас показывает палец (нижняя правая).
  final GlobalKey _nextKey = GlobalKey();

  /// Текст крупной подсказки (пусто — слой обучения скрыт).
  String _guideHint = '';

  /// Где стоит подсказка: сверху, по центру или снизу.
  GuideHintAlign _guideAlign = GuideHintAlign.bottom;

  /// Куда едет палец (глобальные координаты точки нажатия).
  Offset? _guideTarget;

  /// Палец «нажимает» — сжимается и пускает волну.
  bool _guidePress = false;

  /// НОМЕР ЗАКАЗА этого замера («ЗК-0001»). Присваивается при подтверждении
  /// дерева и растёт с каждым новым замером (lib/order_number.dart).
  String _orderNo = '';

  /// Выбранная цепочка дерева: ЗАМЕР → ОКНО → вид → тип дома.
  List<String> _picked = const [];

  /// Отмеченная комплектация (финальный уровень дерева, мультивыбор).
  List<String> _multi = const [];

  /// Размеры по пунктам комплектации — уже в МИЛЛИМЕТРАХ.
  Map<String, Map<String, int>> _sizes = const {};

  /// Дополнительные данные допов (цвет/RAL, класс, расширение, рулоны,
  /// метры) — уходят в замерный лист и историю.
  Map<String, Map<String, String>> _extraMeta = const {};

  /// Число рулонов по допам (ПСУЛ, АБРИС) — для сметы (цена за рулон).
  Map<String, int> _extraRolls = const {};

  /// Метраж выбранной бухты по допам (ПСУЛ 6/7 м, АБРИС 21/24 м) — для сметы.
  Map<String, int> _extraRollLen = const {};

  /// Размеры, введённые ТАПОМ ПО ЦИФРЕ прямо на чертеже (ММ).
  /// Ключ — имя поля: ШИРИНА, ВЫСОТА, ШИРИНА ОКНА, ВЫСОТА ОКНА,
  /// ШИРИНА ДВЕРИ.
  Map<String, int> _visSizes = const {};

  /// КАМЕРНОСТЬ стеклопакета: 0 — однокамерный (1-КАМ), 1 — двухкамерный
  /// (2-КАМ). Меняется СВАЙПОМ ВВЕРХ по стеклопакету на чертеже.
  /// ОДИН выбор действует на ВСЕ стеклопакеты изделия сразу.
  int _glassCam = 1;

  /// ТОЛЩИНА стеклопакета, ММ. Меняется СВАЙПОМ ВНИЗ по стеклопакету.
  /// Допустимые значения зависят от толщины рамы: 60 мм → 24/32,
  /// 70 мм и толще → 24/32/40.
  int _glassThk = 32;

  /// Обозначение каждой створки на чертеже (индекс в kSashModeNames).
  List<int> _sashModes = const [];

  /// Ручное число створок (0 — по типу изделия из дерева).
  int _sashManual = 0;

  /// Доли ширины секций (пусто — секции равные).
  List<double> _secW = const [];

  /// Число петель на каждой створке (пусто — по 2: верхняя и нижняя).
  /// Дополнительные петли замерщик добавляет ВРУЧНУЮ (например, на дверь).
  List<int> _hinges = const [];

  /// ПЕТЛИ ПРОСТОЙ ДВЕРИ ПВХ: количество (2..4) и режим открывания.
  /// 2 петли — стандартные, доступен ПОВОРОТНО-ОТКИДНОЙ (2) или
  /// ПОВОРОТНЫЙ (1). 3 и более — только ПОВОРОТНЫЙ, петли УСИЛЕННЫЕ.
  int _doorHinges = 2;
  int _doorMode = 2;

  // ─── БАЛКОННЫЙ БЛОК ───
  /// Зеркало: дверь СЛЕВА (иначе окно слева).
  bool _doorOnLeft = false;

  /// Вид балконной двери: 0 — стекло в пол, 1 — стекло + сэндвич,
  /// 2 — стекло + стекло.
  int _doorKind = 1;

  /// Частей в оконной части: 1 — цельный глухарь, 2 — две части.
  int _winParts = 1;

  /// Обозначение частей окна: 0 — глухарь, 1 — створка.
  List<int> _winCellModes = const [0];
  /// РЕЖИМ БОКОВОЙ ЧАСТИ: 0 — глухое (сэндвич), 1 — створка.
  int _sideLeftMode = 0;
  int _sideRightMode = 0;

  /// Доли ширины частей окна (пусто — поровну).
  List<double> _winSecW = const [];

  /// Соединители между частями окна (длина = частей − 1):
  /// 0 — нет, 1 — планка (Н-образный, 2–3 мм), 2 — кость (2 см).
  List<int> _winJoints = const [];

  static const _doorKindNames = [
    'СТЕКЛО В ПОЛ',
    'СТЕКЛО + СЭНДВИЧ',
    'СТЕКЛО + СТЕКЛО',
  ];

  static const _titles = [
    'ДАННЫЕ КЛИЕНТА',
    'ЧТО ДЕЛАЕМ',
    'РАЗМЕРЫ',
    'ВИЗУАЛЬНЫЙ ЗАМЕР',
    'СМЕТА',
    'ЗАМЕРНЫЙ ЛИСТ',
  ];
  static const _icons = [
    Icons.person_rounded,
    Icons.account_tree_rounded,
    Icons.straighten_rounded,
    Icons.window_rounded,
    Icons.calculate_rounded,
    Icons.receipt_long_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 7000))
      ..repeat();
    _shineT = CurvedAnimation(parent: _shine, curve: Curves.easeInOutSine);
    if (widget.draft != null) _loadDraft();
    if (widget.auto) _runAuto();
  }

  /// ОТКРЫТЬ СОХРАНЁННЫЙ ЗАМЕР: заполняем мастер его данными.
  /// Ничего не выдумываем — показываем ровно то, что было выбрано.
  void _loadDraft() {
    final d = widget.draft!;
    _name.text = d.name;
    _phone.text = d.phone;
    _addr.text = d.addr;
    _flat.text = d.flat;
    _floor.text = d.floor;
    _picked = List<String>.from(d.path);
    _multi = List<String>.from(d.multi);
    _sizes = {
      for (final e in d.sizes.entries) e.key: Map<String, int>.from(e.value),
    };
    _visSizes = Map<String, int>.from(d.visSizes);
    _glassCam = d.glassCam;
    _glassThk = d.glassThk;
    _sashModes = List<int>.from(d.sashIdx);
    _sashManual = d.sashManual;
    _secW = List<double>.from(d.secW);
    _hinges = List<int>.from(d.hinges);
    _doorHinges = d.doorHinges;
    _doorMode = d.doorMode;
    _doorOnLeft = d.doorOnLeft;
    _doorKind = d.doorKind;
    _winParts = d.winParts;
    _winCellModes = List<int>.from(d.winCellModes);
    _winSecW = List<double>.from(d.winSecW);
    _orderNo = d.orderNo;
    // Сразу показываем ЗАМЕРНЫЙ ЛИСТ — весь замер как он был.
    _step = 5;
  }

  /// АВТО-РЕЖИМ (обучение): мастер проходит САМ, шаг за шагом.
  /// Палец-курсор показывает, куда жать, и «нажимает» кнопки;
  /// крупные подсказки объясняют каждый шаг.
  Future<void> _runAuto() async {
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    // ── ШАГ 1 — ДАННЫЕ КЛИЕНТА ──
    _guide('ЗАПОЛНЯЕМ ДАННЫЕ КЛИЕНТА', GuideHintAlign.top);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() {
      _name.text = 'Иванов Иван';
      _phone.text = '+7 900 000-00-00';
      _addr.text = 'ул. Ленина, 12';
      _flat.text = '45';
      _floor.text = '3';
    });
    await Future.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    _guide('НАЖМИТЕ «ДАЛЕЕ»', GuideHintAlign.bottom, _nextKey);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    await _tapKey(_nextKey);
    if (!mounted) return;
    setState(() => _step = 1);

    // ── ШАГ 2 — ДЕРЕВО ИЗДЕЛИЙ ──
    _guide('ВЫБИРАЕМ БАЛКОННЫЙ БЛОК В ДЕРЕВЕ', GuideHintAlign.top);
    await Future.delayed(const Duration(milliseconds: 8200));
    if (!mounted) return;
    _guide('НАЖМИТЕ «ПОДТВЕРДИТЬ»', GuideHintAlign.bottom, _nextKey);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    await _tapKey(_nextKey);
    if (!mounted) return;
    _confirmTree();

    // ── ШАГ 3 — ВИЗУАЛЬНЫЙ ЗАМЕР (чертёж балконного блока) ──
    _guide('ЧЕРТЁЖ БАЛКОННОГО БЛОКА · СВАЙП ПО СТЕКЛУ', GuideHintAlign.top);
    await Future.delayed(const Duration(milliseconds: 2800));
    if (!mounted) return;
    _guide('НАЖМИТЕ «СМЕТА»', GuideHintAlign.bottom, _nextKey);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    await _tapKey(_nextKey);
    if (!mounted) return;
    setState(() => _step = 4);

    // ── ШАГ 4 — СМЕТА ──
    _guide('СМЕТА ГОТОВА · ДАЛЬШЕ ЗАМЕРНЫЙ ЛИСТ', GuideHintAlign.top);
    await Future.delayed(const Duration(milliseconds: 3000));
    if (!mounted) return;
    setState(() => _step = 5);

    // ── ШАГ 5 — ЗАМЕРНЫЙ ЛИСТ ──
    _guide('ЗАМЕРНЫЙ ЛИСТ ГОТОВ · ВОЗВРАТ В МЕНЮ', GuideHintAlign.top);
    await Future.delayed(const Duration(milliseconds: 4200));
    if (!mounted) return;
    _saveRecord();
    widget.onFinish();
  }

  /// Показать подсказку и навести палец на кнопку (или на низ экрана).
  void _guide(String text, GuideHintAlign align, [GlobalKey? key]) {
    final size = MediaQuery.of(context).size;
    final t = key != null ? _keyCenter(key) : null;
    setState(() {
      _guideHint = text;
      _guideAlign = align;
      _guideTarget = t ?? Offset(size.width * 0.62, size.height - 74);
      _guidePress = false;
    });
  }

  /// Палец «нажимает» кнопку: сжимается, пускает волну, отпускает.
  Future<void> _tapKey(GlobalKey key) async {
    final t = _keyCenter(key);
    setState(() {
      if (t != null) _guideTarget = t;
      _guidePress = true;
    });
    await Future.delayed(const Duration(milliseconds: 620));
    if (!mounted) return;
    setState(() => _guidePress = false);
  }

  /// Центр виджета по ключу в глобальных координатах (для пальца).
  Offset? _keyCenter(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  @override
  void dispose() {
    _shine.dispose();
    _name.dispose();
    _phone.dispose();
    _addr.dispose();
    _flat.dispose();
    _floor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppColors.navy900,
      body: Stack(
        children: [
          const Positioned.fill(child: _PremiumBg()),
          SafeArea(
            child: Column(
              children: [
                _header(),
                Expanded(
                  child: _step == 0
                      ? _cardWrap(h, _cardClient())
                      : _step == 1
                          ? _treeStep()
                          : _step == 2
                              ? _sizesStep()
                              : _step == 3
                                  ? _visualStep()
                                  : _step == 4
                                      ? _estimateStep()
                                      : _sheetStep(),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          if (widget.auto)
            Positioned.fill(
              child: GuideLayer(
                visible: _guideHint.isNotEmpty,
                hint: _guideHint,
                hintAlign: _guideAlign,
                target: _guideTarget,
                pressing: _guidePress,
              ),
            ),
        ],
      ),
    );
  }

  // ─────────────────────────── ШАПКА ───────────────────────────
  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 12),
      child: Row(
        children: [
          _RoundButton(
            icon: Icons.arrow_back_rounded,
            onTap: _goBack,
          ),
          const SizedBox(width: 10),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.38),
                  blurRadius: 20,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Icon(_icons[_step], color: AppColors.navy900, size: 23),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'НОВЫЙ ЗАМЕР',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _titles[_step],
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _RoundButton(
            icon: Icons.history_rounded,
            onTap: _openHistory,
          ),
        ],
      ),
    );
  }

  // ───────────────────── ОБЁРТКА КАРТОЧКИ (≤50%) ─────────────────────
  Widget _cardWrap(double screenH, Widget child) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: screenH * 0.50),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF152740), Color(0xFF0B1524)],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.gold.withOpacity(0.30)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.50),
                  blurRadius: 34,
                  offset: const Offset(0, 16),
                ),
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.08),
                  blurRadius: 44,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // Золотая линия сверху
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 2.5,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.gold,
                          AppColors.bronze,
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                // Пробегающий блик
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _shineT,
                      builder: (_, __) => CustomPaint(
                        painter: _ShinePainter(_shineT.value),
                      ),
                    ),
                  ),
                ),
                SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────── КАРТОЧКА: КЛИЕНТ ───────────────────────
  Widget _cardClient() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _cardTitle('ДАННЫЕ КЛИЕНТА', 'Кому считаем окна'),
        const SizedBox(height: 18),
        _PremiumField(
          label: 'ИМЯ КЛИЕНТА',
          hint: 'Например: Иванов Иван',
          icon: Icons.person_rounded,
          controller: _name,
        ),
        const SizedBox(height: 13),
        _PremiumField(
          label: 'НОМЕР ТЕЛЕФОНА',
          hint: '+7 900 000-00-00',
          icon: Icons.phone_rounded,
          controller: _phone,
          kb: TextInputType.phone,
        ),
        const SizedBox(height: 13),
        _PremiumField(
          label: 'АДРЕС ОБЪЕКТА',
          hint: 'Улица, дом',
          icon: Icons.location_on_rounded,
          controller: _addr,
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: _PremiumField(
                label: 'КВАРТИРА',
                hint: '№',
                icon: Icons.door_front_door_rounded,
                controller: _flat,
                kb: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PremiumField(
                label: 'ЭТАЖ',
                hint: '№',
                icon: Icons.stairs_rounded,
                controller: _floor,
                kb: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _GoldButton('ДАЛЕЕ', Icons.arrow_forward_rounded,
            () => setState(() => _step = 1), key: _nextKey),
      ],
    );
  }

  // ─────────────── ШАГ 2: ДЕРЕВО «ЧТО ДЕЛАЕМ» ───────────────
  /// Дерево живёт НА ЭКРАНЕ — без карточки-обёртки, без рамки, от края до края.
  /// Финальный уровень — комплектация: можно отметить один пункт,
  /// несколько или все. Есть отметка → внизу появляется «ПОДТВЕРДИТЬ».
  Widget _treeStep() {
    return Column(
      children: [
        Expanded(
          child: WorkTreeView(
            onPathChanged: (titles) => setState(() => _picked = titles),
            onMultiChanged: (items) => setState(() => _multi = items),
            // АВТО-РЕЖИМ: дерево само проходит путь обучения.
            autoPath: widget.auto ? const [0, 1, 1, 0, 0, 0] : const [],
            autoMulti: widget.auto ? const [1, 2, 3] : const [],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Row(
            children: [
              _GhostButton('НАЗАД', Icons.arrow_back_rounded,
                  () => setState(() => _step = 0)),
              const SizedBox(width: 12),
              Expanded(
                child: _GoldButton('ДАЛЕЕ', Icons.arrow_forward_rounded,
                    _confirmTree, key: _nextKey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// «ПОДТВЕРДИТЬ»: выбор по дереву и по клиенту запоминается,
  /// открывается ввод размеров — по одному экрану на каждый пункт.
  void _confirmTree() {
    _assignOrder();
    setState(() {
      _sizes = const {};
      _sashManual = 0;
      _secW = const [];
      _sashModes = const [];
      _hinges = const [];
      _doorHinges = 2;
      _doorMode = 2;
      _doorOnLeft = false;
      _doorKind = 1;
      // ОСТЕКЛЕНИЕ БАЛКОНА / ЛОДЖИИ: передняя часть по умолчанию из 3 частей
      // (дальше «+ ЧАСТЬ» — сколько нужно). Балконный блок — как было, 1.
      final glaze = _balconyForm.isNotEmpty;
      _winParts = glaze ? 3 : 1;
      _winCellModes = glaze ? const [0, 0, 0] : const [0];
      _winSecW = const [];
      _glassCam = 1;
      _glassThk = 32;
      // У изделий с визуалкой шаг «РАЗМЕРЫ» пропускаем — сразу чертёж.
      // Размеры-заглушки подставляем сразу: замерщик тапает по цифре
      // на чертеже и меняет на свои.
      _visSizes = _hasVisual ? _defaultSizes() : const {};
      _step = _hasVisual ? 3 : 2;
    });
  }

  /// НОМЕР ЗАКАЗА: свой у каждого нового замера («ЗК-0001», «ЗК-0002» …).
  /// Счётчик растёт от 1 вверх, хранится локально (lib/order_number.dart).
  Future<void> _assignOrder() async {
    final no = await OrderNumber.next();
    if (!mounted) return;
    setState(() => _orderNo = no);
  }

  /// Стандартные размеры-заглушки для чертежа (ММ).
  Map<String, int> _defaultSizes() {
    final t = (_picked.length > 1 ? _picked[1] : '').toUpperCase();
    if (t == 'БАЛКОННЫЙ БЛОК') {
      // Общая ширина — ВЕДУЩАЯ. Окно + планка (2 мм) + дверь = всего.
      return const {
        'ШИРИНА': 2000,
        'ШИРИНА ОКНА': 1298,
        'ШИРИНА ДВЕРИ': 700,
        'ВЫСОТА': 2100,
        'ВЫСОТА ОКНА': 1400,
      };
    }
    if (t == 'ДВЕРЬ') return const {'ШИРИНА': 900, 'ВЫСОТА': 2100};
    if (t == 'БАЛКОН' || t == 'ЛОДЖИЯ') {
      return const {'ШИРИНА': 3000, 'ВЫСОТА': 1500};
    }
    if (t == 'ФАСАДНОЕ ОСТЕКЛЕНИЕ') {
      return const {'ШИРИНА': 2000, 'ВЫСОТА': 2000};
    }
    return const {'ШИРИНА': 1300, 'ВЫСОТА': 1400};
  }

  /// Тап по размерному числу на чертеже — ввод своего размера в ММ.
  Future<void> _askDim(String field) async {
    final cur = _mmOf(field);
    final ctrl = TextEditingController(text: cur > 0 ? '$cur' : '');
    final res = await showDialog<int>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.72),
      builder: (_) => _DimDialog(field: field, controller: ctrl),
    );
    if (res != null && res > 0) {
      setState(() {
        final next = {..._visSizes, field: res};
        _visSizes = _isBalcony ? _fixBalcony(next, field) : next;
      });
    }
  }

  /// Пересчёт размеров БАЛКОННОГО БЛОКА.
  /// Между окном и дверью — соединительная планка kBalconyPlankMm.
  /// ОБЩАЯ ШИРИНА — ВЕДУЩАЯ: окно + планка + дверь = всего.
  /// Меняешь дверь — окно пересчитывается, ОБЩАЯ ШИРИНА НЕ МЕНЯЕТСЯ.
  Map<String, int> _fixBalcony(Map<String, int> src, String changed) {
    final out = Map<String, int>.from(src);
    const plank = kBalconyPlankMm;
    var win = out['ШИРИНА ОКНА'] ?? 0;
    var door = out['ШИРИНА ДВЕРИ'] ?? 0;
    var total = out['ШИРИНА'] ?? 0;
    if (total <= 0) total = win + door + plank;
    if (changed == 'ШИРИНА ОКНА') {
      door = total - plank - win;
    } else {
      win = total - plank - door;
    }
    // Ни одна часть не уходит в минус: минимум 100 мм на часть.
    if (win < 100) {
      win = 100;
      door = total - plank - win;
    }
    if (door < 100) {
      door = 100;
      win = total - plank - door;
    }
    out['ШИРИНА'] = total;
    out['ШИРИНА ОКНА'] = win;
    out['ШИРИНА ДВЕРИ'] = door;
    return out;
  }

  /// Есть ли у выбранного изделия визуальный чертёж.
  /// Изделия с визуалкой (окно, балконный блок, балкон, лоджия, дверь,
  /// фасад) идут СРАЗУ на чертёж — размеры вводятся на нём.
  /// Комплектующие (откосы, отлив, подоконники) и работы (монтаж, ремонт,
  /// рекламации) визуалки не имеют — у них шаг «РАЗМЕРЫ» остаётся.
  bool get _hasVisual {
    if (_picked.length < 2) return false;
    if (_picked[0].toUpperCase() != 'ЗАМЕР') return false;
    const visual = {
      'ОКНО',
      'БАЛКОННЫЙ БЛОК',
      'БАЛКОН',
      'ЛОДЖИЯ',
      'ДВЕРЬ',
      'ФАСАДНОЕ ОСТЕКЛЕНИЕ',
    };
    return visual.contains(_picked[1].toUpperCase());
  }

  /// Балконный блок — окно + балконная дверь в ОДНОЙ раме.
  /// Рисуется отдельным чертежом: окно сверху, дверь во всю высоту,
  /// под окном простенок.
  bool get _isBalcony =>
      _picked.any((p) => p.toUpperCase() == 'БАЛКОННЫЙ БЛОК');

  // ─────────── ФОРМА БАЛКОНА / ЛОДЖИИ (ЭТАП 4) ───────────
  /// ФОРМА из дерева: ПРЯМАЯ · П-ОБРАЗНАЯ · Г-ОБРАЗНАЯ · ЭРКЕРНАЯ.
  String get _balconyForm {
    for (final p in _picked) {
      final u = p.toUpperCase();
      if (u == 'ПРЯМАЯ' ||
          u == 'П-ОБРАЗНАЯ' ||
          u == 'Г-ОБРАЗНАЯ' ||
          u == 'ЭРКЕРНАЯ') {
        return u;
      }
    }
    return '';
  }

  /// ПАРАПЕТ из дерева: НА ПАРАПЕТ (новый / старый / укрепить) или БЕЗ ПАРАПЕТА.
  bool get _onParapet => _picked.any((p) => p.toUpperCase() == 'НА ПАРАПЕТ');

  /// КРЫША — галочка в комплектации. Пока только кнопка, визуалка позже.
  bool get _hasRoof => _multi.any((p) => p.toUpperCase() == 'С КРЫШЕЙ');

  /// Сторона Г-образной: 0 — левая, 1 — правая.
  int _sidePick = 0;

  /// Боковые части: П-ОБРАЗНАЯ и ЭРКЕРНАЯ — обе, Г-ОБРАЗНАЯ — одна.
  bool get _sideLeftOn =>
      _balconyForm == 'П-ОБРАЗНАЯ' ||
      _balconyForm == 'ЭРКЕРНАЯ' ||
      (_balconyForm == 'Г-ОБРАЗНАЯ' && _sidePick == 0);

  bool get _sideRightOn =>
      _balconyForm == 'П-ОБРАЗНАЯ' ||
      _balconyForm == 'ЭРКЕРНАЯ' ||
      (_balconyForm == 'Г-ОБРАЗНАЯ' && _sidePick == 1);

  /// Ширина боковой части в ММ. Пусто — берём дефолт 1200.
  int _sideW(bool left) {
    final w = _mmOf(left ? 'ШИРИНА ЛЕВОЙ' : 'ШИРИНА ПРАВОЙ');
    return w > 0 ? w : 1200;
  }

  /// Ширина боковой части ДЛЯ ЧЕРТЕЖА: не шире 0.8 от одной части передней.
  /// Так боковые сужаются вместе с частями — чертёж остаётся равномерным,
  /// а передняя часть видна лучше.
  int _sideDrawMm(bool left) {
    final w = _sideW(left);
    final total = _balconyTotalW;
    if (total <= 0) return w;
    final n = _winParts.clamp(1, kMaxWinParts);
    final cap = (total / n * 0.8).round();
    return cap > 0 && w > cap ? cap : w;
  }

  /// Доля ЛЕВОЙ боковой части от общего габарита (для чертежа).
  double get _sideLeftFrac {
    if (!_sideLeftOn) return 0;
    final l = _sideDrawMm(true);
    final r = _sideRightOn ? _sideDrawMm(false) : 0;
    final total = _balconyTotalW + l + r;
    return total > 0 ? l / total : 0;
  }

  /// Доля ПРАВОЙ боковой части от общего габарита (для чертежа).
  double get _sideRightFrac {
    if (!_sideRightOn) return 0;
    final r = _sideDrawMm(false);
    final l = _sideLeftOn ? _sideDrawMm(true) : 0;
    final total = _balconyTotalW + l + r;
    return total > 0 ? r / total : 0;
  }

  /// Высота боковой части: своя, а если пусто — от передней.
  int _sideH(bool left) {
    final h = _mmOf(left ? 'ВЫСОТА ЛЕВОЙ' : 'ВЫСОТА ПРАВОЙ');
    return h > 0 ? h : _mmOf('ВЫСОТА');
  }

  /// Плашка формы: парапет · форма · крыша · боковые части.
  Widget _formInfo() {
    final parts = <String>[
      _onParapet ? 'НА ПАРАПЕТ' : 'БЕЗ ПАРАПЕТА',
      _balconyForm,
      if (_hasRoof) 'С КРЫШЕЙ',
      if (_sideLeftOn) 'ЛЕВАЯ ${_sideW(true)}×${_sideH(true)}',
      if (_sideRightOn) 'ПРАВАЯ ${_sideW(false)}×${_sideH(false)}',
    ];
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
          const Icon(Icons.polyline_rounded, size: 15, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              parts.join(' · '),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: Colors.white,
              ),
            ),
          ),
          if (_balconyForm == 'Г-ОБРАЗНАЯ')
            TextButton(
              onPressed: () =>
                  setState(() => _sidePick = _sidePick == 0 ? 1 : 0),
              child: Text(
                _sidePick == 0 ? 'ЛЕВАЯ' : 'ПРАВАЯ',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.gold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Панель размеров БОКОВЫХ частей (этап 4.3).
  /// Ширина и высота каждой включённой боковой части. Тап по плашке — ввод.
  Widget _sidePanel() {
    final rows = <Widget>[];
    void addSide(bool left) {
      final name = left ? 'ЛЕВАЯ' : 'ПРАВАЯ';
      final w = _sideW(left);
      final ownH = _mmOf(left ? 'ВЫСОТА ЛЕВОЙ' : 'ВЫСОТА ПРАВОЙ');
      final h = _sideH(left);
      rows.add(
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _OptChip(
              label: '$name · ШИРИНА ${w > 0 ? '$w ММ' : '—'}',
              selected: w > 0,
              onTap: () => _askDim(left ? 'ШИРИНА ЛЕВОЙ' : 'ШИРИНА ПРАВОЙ'),
            ),
            _OptChip(
              label: 'ВЫСОТА ${h > 0 ? '$h ММ' : '—'}',
              selected: ownH > 0,
              onTap: () => _askDim(left ? 'ВЫСОТА ЛЕВОЙ' : 'ВЫСОТА ПРАВОЙ'),
            ),
            _OptChip(
              label: (left ? _sideLeftMode : _sideRightMode) == 0
                  ? 'ГЛУХОЕ'
                  : 'СТВОРКА',
              selected: (left ? _sideLeftMode : _sideRightMode) != 0,
              onTap: () => setState(() {
                if (left) {
                  _sideLeftMode = _sideLeftMode == 0 ? 1 : 0;
                } else {
                  _sideRightMode = _sideRightMode == 0 ? 1 : 0;
                }
              }),
            ),
          ],
        ),
      );
    }

    if (_sideLeftOn) addSide(true);
    if (_sideRightOn) addSide(false);
    if (rows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0A1220),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.gold.withOpacity(0.30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.view_column_rounded,
                    size: 15, color: AppColors.gold),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'БОКОВЫЕ ЧАСТИ',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  '${rows.length} ШТ',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'ТАП ПО ПЛАШКЕ — ВВЕСТИ РАЗМЕР · ВЫСОТА ПО УМОЛЧАНИЮ ОТ ПЕРЕДНЕЙ',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: Color(0xFF7E93AC),
              ),
            ),
            for (var i = 0; i < rows.length; i++) ...[
              const SizedBox(height: 8),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }

  /// ПЕРЕДНЯЯ ЧАСТЬ ОСТЕКЛЕНИЯ (балкон / лоджия): деление на части.
  /// По умолчанию 3 части, дальше «+ ЧАСТЬ» — сколько нужно (до kMaxWinParts).
  Widget _glazingParts() {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0A1220),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.gold.withOpacity(0.30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.view_column_rounded,
                    size: 15, color: AppColors.gold),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'ЧАСТИ ПЕРЕДНЕЙ',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  'ЧАСТЕЙ: $_winParts',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _OptChip(
                  label: '− ЧАСТЬ',
                  selected: false,
                  onTap: () => _bumpWinParts(-1),
                ),
                const SizedBox(width: 6),
                _OptChip(
                  label: '+ ЧАСТЬ',
                  selected: false,
                  onTap: () => _bumpWinParts(1),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'ТАП ПО ЧАСТИ НА ЧЕРТЕЖЕ — СМЕНА СТВОРКИ (ГЛУХАЯ / ПОВОРОТНАЯ / …)',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: Color(0xFF7E93AC),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Тип дома из дерева работ: КИРПИЧКА / ПАНЕЛЬКА / ХРУЩЁВКА / СТАЛИНКА /
  /// ДЕРЕВЯННЫЙ ДОМ / ИЗ БЛОКА. Задаёт глубину подоконника по умолчанию.
  String get _houseType {
    for (final p in _picked) {
      final u = p.toUpperCase();
      if (u.contains('КИРПИЧ') || u.contains('ПАНЕЛЬ')) return p;
    }
    return '';
  }

  /// Толщина профиля (рамы) из дерева: 'ПРОФИЛЬ 60 ММ' / 'ПРОФИЛЬ 70 ММ'.
  /// Выбирается СРАЗУ после изделия (до типа дома) у всех ПВХ-изделий:
  /// окно, балкон, лоджия, балконный блок. Участвует в смете.
  String get _profile {
    for (final p in _picked) {
      if (p.toUpperCase().contains('ПРОФИЛЬ')) return p;
    }
    return '';
  }

  /// Название профиля (марка) из дерева: REHAU, VEKA, KBE и т.п.
  /// Идёт сразу после толщины профиля. Пока заглушка — надбавок нет.
  String get _brand {
    for (final p in _picked) {
      if (brandNames.contains(p.toUpperCase())) return p;
    }
    return '';
  }

  /// Серия профиля из дерева: BLITZ NEW · 60, SOFTLINE 70 и т.п.
  /// Идёт сразу после марки. Пока заглушка — надбавок нет.
  String get _series {
    for (final p in _picked) {
      if (allSeriesNames.contains(p)) return p;
    }
    return '';
  }

  /// АРМИРОВКА профиля — по толщине серии (lib/price_estimate.dart).
  /// 58–60 → П-ОБРАЗНЫЙ 1,2 · 70–74 → ЗАМКНУТЫЙ 1,5 · 75+ → УСИЛЕННЫЙ 2,0.
  String get _armirovka => armirovkaFor(_series, _frameMm);

  /// ТОЛЩИНА РАМЫ в ММ: серия (если выбрана) или кнопка ПРОФИЛЬ 60/70.
  /// По ней считается, какой стеклопакет в эту раму влезает.
  int get _frameMm {
    final s = seriesMm(_series);
    if (s > 0) return s;
    final p = _profile;
    if (p.contains('70')) return 70;
    if (p.contains('60')) return 60;
    return 0;
  }

  /// ДОПУСТИМЫЕ ТОЛЩИНЫ стеклопакета для этой рамы:
  /// 60 мм → только 24 и 32 (40 в такую раму не влезает),
  /// 70 мм и толще → 24 / 32 / 40.
  List<int> get _glassThkList =>
      _frameMm >= 70 ? const [24, 32, 40] : const [24, 32];

  /// Толщина стеклопакета, приведённая к допустимым для рамы.
  int get _glassThkSafe =>
      _glassThkList.contains(_glassThk) ? _glassThk : _glassThkList.last;

  /// Подпись стеклопакета на чертеже: «1-КАМ» или «2-КАМ».
  String get _glassLabel => _glassCam == 0 ? '1-КАМ' : '2-КАМ';

  /// СВАЙП ВВЕРХ по стеклопакету — камерность: 1-КАМ ⇄ 2-КАМ.
  void _glassUp() => setState(() => _glassCam = _glassCam == 0 ? 1 : 0);

  /// СВАЙП ВНИЗ по стеклопакету — толщина по кругу из допустимых.
  void _glassDown() {
    final list = _glassThkList;
    final i = list.indexOf(_glassThkSafe);
    setState(() => _glassThk = list[(i + 1) % list.length]);
  }

  /// Вид изделия из цепочки дерева (ОДНОСТВОРЧАТОЕ, БАЛКОННЫЙ БЛОК и т.п.).
  /// Ищем по смыслу, а не по номеру: после профиля и его названия
  /// номера в цепочке сдвинулись.
  String get _windowType {
    if (_picked.length < 2) return '';
    final p2 = _picked.length > 2 ? _picked[2] : '';
    if (p2.toUpperCase().contains('ПРОФИЛЬ')) return _picked[1];
    return p2;
  }

  /// Простая ДВЕРЬ ПВХ (не балконный блок) — у неё есть кнопка «ПЕТЛИ»
  /// с выпадающим меню: количество 2..4 и режим открывания.
  bool get _isDoor =>
      _picked.length > 1 && _picked[1].toUpperCase() == 'ДВЕРЬ';

  /// Шаг назад: у изделий с визуалкой шаг «РАЗМЕРЫ» пропущен,
  /// поэтому с чертежа возвращаемся сразу к дереву.
  void _goBack() {
    if (_step == 0) {
      widget.onBack?.call();
      return;
    }
    setState(() {
      if (_step == 3 && _hasVisual) {
        _step = 1;
      } else {
        _step -= 1;
      }
    });
  }

  // ─────────────── ШАГ 3: РАЗМЕРЫ ПО ПУНКТАМ ───────────────
  Widget _sizesStep() {
    return MeasureSizesView(
      items: _multi,
      onBack: () => setState(() => _step = 1),
      onDone: (mm) => setState(() {
        _sizes = mm;
        _step = 3;
      }),
    );
  }

  // ──────── ШАГ 4: ВИЗУАЛЬНОЕ ОКНО + ВЫБОР СТЕКЛОПАКЕТА ────────
  Widget _visualStep() => _visualStepOld();

  Widget _visualStepOld() {
    final windowType = _windowType;
    final sashes = _sashCount;
    final arched = windowType.toUpperCase().contains('ФИГУРН');
    // Обозначения створок: если ещё не заданы — все «поворотные».
    // Простая дверь ПВХ: режим задаётся кнопкой «ПЕТЛИ» — 2 петли
    // (стандартные, с выбором режима) или 3+ (только поворотный).
    final modes = _isDoor
        ? List<int>.filled(sashes, _doorHinges >= 3 ? 1 : _doorMode)
        : (_sashModes.length == sashes
            ? _sashModes
            : List<int>.filled(sashes, 1));

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _pickedBar(),
                const SizedBox(height: 12),
                // У балконного блока — свой чертёж и свои кнопки (этап 3),
                // панель створок обычного окна ему не нужна.
                if (_isBalcony) ...[
                  _balconyControls(),
                ] else if (_balconyForm.isEmpty) ...[
                  // Остеклению балкона/лоджии панель створок обычного окна
                  // НЕ нужна: её чипы пишут в _sashManual/_secW, а чертёж
                  // остекления читает _winParts/_winCellModes/_winSecW.
                  _sashControls(sashes),
                ],
                if (_balconyForm.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _formInfo(),
                  _glazingParts(),
                  _sidePanel(),
                ],
                const SizedBox(height: 12),
                WindowVisual(
                  sashes: _isBalcony ? 1 : sashes,
                  arched: arched,
                  parts: _multi,
                  selectedGlass: _glassCam,
                  onGlass: (i) => setState(() => _glassCam = i),
                  sashModes: _isBalcony ? const <int>[1] : modes,
                  widthMm: _isBalcony ? _balconyTotalW : _mmOf('ШИРИНА'),
                  heightMm: _mmOf('ВЫСОТА'),
                  sectionWidths: _secWidths,
                  hingeCounts: _hingeCounts,
                  // ОСТЕКЛЕНИЕ БАЛКОНА/ЛОДЖИИ — своя геометрия: боковые части
                  // в ряд, двери НЕТ (это не балконный блок «окно + дверь»).
                  balcony: _isBalcony || _balconyForm.isNotEmpty,
                  noDoor: _balconyForm.isNotEmpty,
                  doorOnLeft: _doorOnLeft,
                  doorKind: _doorKind,
                  winParts: _winParts,
                  winCellModes: _winCellModes,
                  winSectionWidths: _winSecW,
                  // БОКОВЫЕ ЧАСТИ ЛОДЖИИ (П- / Г-образная, эркер). Доли ширины
                  // от общего габарита: 0 — боковой нет, чертёж не меняется.
                  sideLeftFrac: _sideLeftFrac,
                  sideRightFrac: _sideRightFrac,
                  sideLeftMode: _sideLeftMode,
                  sideRightMode: _sideRightMode,
                  // РАЗМЕРЫ БАЛКОННОГО БЛОКА. Без них чертёж рисовал «?»
                  // вместо чисел: ширина окна, высота окна, ширина двери.
                  winWidthMm: _mmOf('ШИРИНА ОКНА'),
                  winHeightMm: _mmOf('ВЫСОТА ОКНА'),
                  doorWidthMm: _mmOf('ШИРИНА ДВЕРИ'),
                  // СТЕКЛОПАКЕТ: подпись «1-КАМ / 2-КАМ» и толщина рисуются
                  // в углу КАЖДОГО стеклопакета изделия. Один выбор на всё.
                  glassLabel: _glassLabel,
                  glassThk: _glassThkSafe,
                  onGlassSwipeUp: _glassUp,
                  onGlassSwipeDown: _glassDown,
                  onWinTap: () => setState(
                      () => _glassCam = _glassCam == 0 ? 1 : 0),
                  // ТАП ПО ЧАСТИ ОКНА балконного блока — смена обозначения
                  // створки (глухая → поворотная → ПО → откидная), как у окна.
                  onWinCellTap: (i) => setState(() {
                    final m = List<int>.from(_winCellModes);
                    while (m.length < _winParts.clamp(1, kMaxWinParts)) {
                      m.add(0);
                    }
                    m[i] = (m[i] + 1) % kSashModeNames.length;
                    _winCellModes = m;
                  }),
                  onDoorTap: () => setState(
                      () => _doorKind = (_doorKind + 1) % _doorKindNames.length),
                  onDimTap: _askDim,
                  onSashTap: (i) => setState(() {
                    final m = List<int>.from(modes);
                    m[i] = (m[i] + 1) % kSashModeNames.length;
                    _sashModes = m;
                  }),
                ),
                const SizedBox(height: 12),
                // БЛОК ДОПОВ: под чертежом — выбранные пункты комплектации
                // с полями размеров (отлив, подоконник, абрис, ПСУЛ).
                ExtrasBlock(
                  parts: _multi,
                  widthMm: _isBalcony ? _balconyTotalW : _mmOf('ШИРИНА'),
                  winWidthMm: _isBalcony ? _balconyWinMm : 0,
                  heightMm: _mmOf('ВЫСОТА'),
                  initial: _sizes,
                  onChanged: (m) => setState(() {
                    final merged = Map<String, Map<String, int>>.from(_sizes);
                    m.forEach((k, v) => merged[k] = v);
                    _sizes = merged;
                  }),
                  onMeta: (m) => setState(() => _extraMeta = m),
                  onRolls: (r) => setState(() => _extraRolls = r),
                  onRollLen: (r) => setState(() => _extraRollLen = r),
                  houseType: _houseType,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Row(
            children: [
              _GhostButton('НАЗАД', Icons.arrow_back_rounded,
                  () => setState(() => _step = _hasVisual ? 1 : 2)),
              const SizedBox(width: 12),
              Expanded(
                child: _GoldButton('СМЕТА', Icons.calculate_rounded,
                    () => setState(() => _step = 4), key: _nextKey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ──────────── ШАГ 5: СМЕТА (ПРАЙС И ИТОГ) ────────────
  /// Считаем стоимость по площади изделия и комплектации.
  /// Прайс — в lib/price_estimate.dart (класс PriceBook).
  Widget _estimateStep() {
    final glass = glassTypes[_glassCam.clamp(0, glassTypes.length - 1)].title;
    final estimate = buildEstimate(
      widthMm: _isBalcony ? _balconyTotalW : _mmOf('ШИРИНА'),
      heightMm: _mmOf('ВЫСОТА'),
      windowType: _windowType,
      parts: _multi,
      glass: glass,
      profile: _profile,
      brand: _brand,
      series: _series,
      psuRolls: _extraRolls['ПСУЛ'] ?? 0,
      abrisRolls: _extraRolls['АБРИС'] ?? 0,
      psuRollM: _extraRollLen['ПСУЛ'] ?? 6,
      abrisRollM: _extraRollLen['АБРИС'] ?? 21,
      winWidthMm: _isBalcony ? _balconyWinMm : 0,
      ebbLenMm: _sizes['С ОТЛИВОМ']?['ДЛИНА'] ?? 0,
      nashLenMm: _sizes['НАЩЕЛЬНИК']?['ДЛИНА'] ?? 0,
      ebbDepthMm: _sizes['С ОТЛИВОМ']?['ГЛУБИНА'] ?? 200,
      ebbQty: _sizes['С ОТЛИВОМ']?['КОЛ-ВО'] ?? 1,
      sillLenMm: _sizes['С ПОДОКОННИКОМ']?['ДЛИНА'] ?? 0,
      sillDepthMm: _sizes['С ПОДОКОННИКОМ']?['ГЛУБИНА'] ?? 500,
      sillQty: _sizes['С ПОДОКОННИКОМ']?['КОЛ-ВО'] ?? 1,
      ebbSizes: _sizes['С ОТЛИВОМ'],
      sillSizes: _sizes['С ПОДОКОННИКОМ'],
      joints: _winJointsNorm,
      jointLenMm: _isBalcony ? _mmOf('ВЫСОТА ОКНА') : 0,
      sideLeftW: _sideLeftOn ? _sideW(true) : 0,
      sideRightW: _sideRightOn ? _sideW(false) : 0,
      sideH: _sideH(true),
    );
    return EstimateView(
      estimate: estimate,
      onBack: () => setState(() => _step = 3),
      onNext: () => setState(() => _step = 5),
    );
  }

  // ──────────── ШАГ 6: ЗАМЕРНЫЙ ЛИСТ (ОТПРАВКА) ────────────
  /// Итог: клиент + цепочка дерева + комплектация + стеклопакет +
  /// размеры (уже в МИЛЛИМЕТРАХ). Лист копируется или отправляется.
  Widget _sheetStep() {
    final glass = glassTypes[_glassCam.clamp(0, glassTypes.length - 1)].title;
    return MeasureSheetView(
      name: _name.text,
      phone: _phone.text,
      addr: _addr.text,
      flat: _flat.text,
      floor: _floor.text,
      path: _picked,
      multi: _multi,
      sizes: _sizes,
      extraMeta: _extraMeta,
      glass: glass,
      profile: _profile,
      brand: _brand,
      series: _series,
      armirovka: _armirovka,
      glassThk: _glassThkSafe,
      frameMm: _frameMm,
      orderNo: _orderNo,
      widthMm: _isBalcony ? _balconyTotalW : _mmOf('ШИРИНА'),
      visSizes: _visSizes,
      sectionWidths: _secWidths,
      hinges: _hingeCounts,
      sandwich: _isBalcony && _doorKind == 1 ? 1 : 0,
      heightMm: _mmOf('ВЫСОТА'),
      balcony: _isBalcony,
      doorOnLeft: _doorOnLeft,
      doorKind: _doorKind,
      winParts: _winParts,
      winCellModes: _winCellModes,
      winSectionWidths: _winSecW,
      winWidthMm: _mmOf('ШИРИНА ОКНА'),
      winHeightMm: _mmOf('ВЫСОТА ОКНА'),
      doorWidthMm: _mmOf('ШИРИНА ДВЕРИ'),
      joints: _winJointsNorm,
      jointLenMm: _mmOf('ВЫСОТА ОКНА'),
      sideLeftW: _sideLeftOn ? _sideW(true) : 0,
      sideRightW: _sideRightOn ? _sideW(false) : 0,
      sideH: _sideH(true),
      sideLeftFrac: _sideLeftFrac,
      sideRightFrac: _sideRightFrac,
      sideLeftMode: _sideLeftMode,
      sideRightMode: _sideRightMode,
      noDoor: _balconyForm.isNotEmpty,
      winJoints: _winJointsNorm,
      sashModes: [
        for (final m in (_sashModes.length == _sashCount
            ? _sashModes
            : List<int>.filled(_sashCount, 1)))
          kSashModeNames[m.clamp(0, kSashModeNames.length - 1)],
      ],
      onBack: () => setState(() => _step = 4),
      onFinish: () {
        _saveRecord();
        widget.onFinish();
      },
    );
  }

  /// Готовый замер уходит в историю (lib/measure_history.dart).
  Future<void> _saveRecord() async {
    final glass = glassTypes[_glassCam.clamp(0, glassTypes.length - 1)].title;
    final w = _isBalcony ? _balconyTotalW : _mmOf('ШИРИНА');
    final h = _mmOf('ВЫСОТА');
    final est = buildEstimate(
      widthMm: w,
      heightMm: h,
      windowType: _windowType,
      parts: _multi,
      glass: glass,
      profile: _profile,
      brand: _brand,
      series: _series,
      psuRolls: _extraRolls['ПСУЛ'] ?? 0,
      abrisRolls: _extraRolls['АБРИС'] ?? 0,
      psuRollM: _extraRollLen['ПСУЛ'] ?? 6,
      abrisRollM: _extraRollLen['АБРИС'] ?? 21,
      winWidthMm: _isBalcony ? _balconyWinMm : 0,
      ebbLenMm: _sizes['С ОТЛИВОМ']?['ДЛИНА'] ?? 0,
      nashLenMm: _sizes['НАЩЕЛЬНИК']?['ДЛИНА'] ?? 0,
      ebbDepthMm: _sizes['С ОТЛИВОМ']?['ГЛУБИНА'] ?? 200,
      ebbQty: _sizes['С ОТЛИВОМ']?['КОЛ-ВО'] ?? 1,
      sillLenMm: _sizes['С ПОДОКОННИКОМ']?['ДЛИНА'] ?? 0,
      sillDepthMm: _sizes['С ПОДОКОННИКОМ']?['ГЛУБИНА'] ?? 500,
      sillQty: _sizes['С ПОДОКОННИКОМ']?['КОЛ-ВО'] ?? 1,
      ebbSizes: _sizes['С ОТЛИВОМ'],
      sillSizes: _sizes['С ПОДОКОННИКОМ'],
      sideLeftW: _sideLeftOn ? _sideW(true) : 0,
      sideRightW: _sideRightOn ? _sideW(false) : 0,
      sideH: _sideH(true),
    );
    final modes = _sashModes.length == _sashCount
        ? _sashModes
        : List<int>.filled(_sashCount, 1);
    await MeasureHistory.add(MeasureRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      name: _name.text,
      phone: _phone.text,
      addr: _addr.text,
      flat: _flat.text,
      floor: _floor.text,
      path: List<String>.from(_picked),
      multi: List<String>.from(_multi),
      sizes: _sizes,
      extraMeta: _extraMeta,
      glass: glass,
      widthMm: w,
      heightMm: h,
      sashModes: [
        for (final m in modes)
          kSashModeNames[m.clamp(0, kSashModeNames.length - 1)],
      ],
      total: est.total.round(),
      glassCam: _glassCam,
      glassThk: _glassThkSafe,
      sashIdx: List<int>.from(modes),
      sashManual: _sashManual,
      secW: List<double>.from(_secW),
      hinges: List<int>.from(_hinges),
      doorHinges: _doorHinges,
      doorMode: _doorMode,
      doorOnLeft: _doorOnLeft,
      doorKind: _doorKind,
      winParts: _winParts,
      winCellModes: List<int>.from(_winCellModes),
      winSecW: List<double>.from(_winSecW),
      visSizes: Map<String, int>.from(_visSizes),
      orderNo: _orderNo,
      duplicateOf: widget.draft?.id ?? '',
    ));
  }

  /// Открыть историю замеров и базу клиентов.
  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HistoryView(onOpen: _openDraft)),
    );
  }

  /// Открыть сохранённый замер в новом мастере (правки → ДУБЛЬ).
  Future<void> _openDraft(MeasureRecord r) async {
    final nav = Navigator.of(context);
    await nav.push(
      MaterialPageRoute(
        builder: (_) => OnboardingScreen(
          draft: r,
          onBack: () => nav.maybePop(),
          onFinish: () => nav.maybePop(),
        ),
      ),
    );
  }

  /// Сколько створок: ручной выбор замерщика, иначе — по типу изделия.
  int get _sashCount {
    if (_sashManual > 0) return _sashManual;
    final t = (_picked.length > 2 ? _picked[2] : '').toUpperCase();
    if (t.contains('ТРЁХСТВ') || t.contains('ТРЕХСТВ')) return 3;
    if (t.contains('ДВУХСТВ') || t.contains('ДВУСТВ')) return 2;
    return 1;
  }

  /// Доли ширины секций: пусто или не то число — делим поровну.
  List<double> get _secWidths {
    final n = _sashCount;
    if (_secW.length == n) {
      final sum = _secW.fold<double>(0, (a, b) => a + b);
      if (sum > 0) return [for (final w in _secW) w / sum];
    }
    return List<double>.filled(n, 1.0 / n);
  }

  /// Число петель на каждой створке: пусто или не то число — по 2
  /// (верхняя и нижняя). Дополнительные петли замерщик добавляет вручную.
  List<int> get _hingeCounts {
    final n = _sashCount;
    // Простая дверь ПВХ — число петель из кнопки «ПЕТЛИ» (2..4).
    if (_isDoor) return List<int>.filled(n, _doorHinges.clamp(2, 4));
    if (_hinges.length == n) return _hinges;
    return List<int>.filled(n, 2);
  }

  /// Изменить ширину секции i: отдаём/забираем долю у соседа.
  void _bumpSection(int i, int dir) {
    final n = _sashCount;
    if (n < 2) return;
    final ws = List<double>.from(_secWidths);
    if (i < 0 || i >= ws.length) return;
    final j = i == 0 ? 1 : i - 1;
    const d = 0.05;
    if (dir > 0) {
      if (ws[j] - d < 0.10) return;
      ws[i] += d;
      ws[j] -= d;
    } else {
      if (ws[i] - d < 0.10) return;
      ws[i] -= d;
      ws[j] += d;
    }
    setState(() => _secW = ws);
  }

  /// Панель створок: число створок (для ЛЮБОГО изделия) + ширина секций.
  Widget _sashControls(int sashes) {
    final total = _mmOf('ШИРИНА');
    final ws = _secWidths;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1220),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withOpacity(0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.view_column_rounded,
                  size: 15, color: AppColors.gold),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'СТВОРКИ',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: Colors.white,
                  ),
                ),
              ),
              for (var n = 1; n <= 4; n++) ...[
                if (n > 1) const SizedBox(width: 6),
                _SashCountChip(
                  n: n,
                  selected: sashes == n,
                  onTap: () => setState(() {
                    _sashManual = n;
                    _sashModes = List<int>.filled(n, 1);
                    _secW = List<double>.filled(n, 1.0 / n);
                  }),
                ),
              ],
            ],
          ),
          if (sashes > 1) ...[
            const SizedBox(height: 11),
            Row(
              children: [
                const Text(
                  'ШИРИНА СЕКЦИЙ',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Color(0xFF7E93AC),
                  ),
                ),
                const Spacer(),
                Text(
                  total > 0 ? 'ВСЕГО $total ММ' : 'ВВЕДИ ШИРИНУ',
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            for (var i = 0; i < sashes; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              _SectionWidthRow(
                index: i,
                mm: total > 0 ? (total * ws[i]).round() : 0,
                onMinus: () => _bumpSection(i, -1),
                onPlus: () => _bumpSection(i, 1),
              ),
            ],
          ],
          // ── ПЕТЛИ: только у ПРОСТОЙ ДВЕРИ ПВХ ──
          if (_isDoor) ...[
            const SizedBox(height: 12),
            _hingeBox(),
          ],
          const SizedBox(height: 9),
          const Text(
            'ТАП ПО ЦИФРЕ НА ЧЕРТЕЖЕ — ВВОД РАЗМЕРА',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: Color(0xFF7E93AC),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────── ПЕТЛИ ПРОСТОЙ ДВЕРИ ПВХ (кнопка + меню) ───────────
  /// Кнопка с выпадающим меню: количество петель 2..4 и режим открывания.
  /// 2 петли — стандартные (поворотно-откидной или поворотный);
  /// 3 и более — только поворотный, петли усиленные.
  Widget _hingeBox() {
    final modeName = _doorHinges >= 3
        ? 'ПОВОРОТНЫЙ · УСИЛЕННЫЕ'
        : (_doorMode == 2 ? 'ПОВОРОТНО-ОТКИДНОЙ' : 'ПОВОРОТНЫЙ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ПЕТЛИ',
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: Color(0xFF7E93AC),
          ),
        ),
        const SizedBox(height: 7),
        GestureDetector(
          onTap: _pickHinges,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: const Color(0xFF0B1524),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.gold.withOpacity(0.70)),
            ),
            child: Row(
              children: [
                const Icon(Icons.hardware_rounded,
                    size: 15, color: AppColors.gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$_doorHinges ШТ · $modeName',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Icon(Icons.expand_more_rounded,
                    size: 18, color: AppColors.gold),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Выпадающее меню петель: количество 2..4 + режим открывания.
  Future<void> _pickHinges() async {
    final res = await showModalBottomSheet<List<int>>(
      context: context,
      backgroundColor: const Color(0xFF0B1524),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _HingeSheet(count: _doorHinges, mode: _doorMode),
    );
    if (res == null || res.length < 2) return;
    setState(() {
      _doorHinges = res[0].clamp(2, 4);
      // 3 и более — только поворотный (петли усиленные).
      _doorMode = _doorHinges >= 3 ? 1 : res[1].clamp(1, 2);
    });
  }

  // ─────────── ПАНЕЛЬ БАЛКОННОГО БЛОКА (ЭТАП 3) ───────────
  /// Зеркало · вид двери · состав оконной части · ширина частей окна.
  /// Все настройки — кнопками, плюс тап прямо по чертежу.
  Widget _balconyControls() {
    final doorIdx = _doorKind.clamp(0, _doorKindNames.length - 1);
    final preset = _winPreset;
    final ws = _winSecWidthsNorm;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1220),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withOpacity(0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── заголовок + ЗЕРКАЛО ──
          Row(
            children: [
              const Icon(Icons.window_rounded, size: 15, color: AppColors.gold),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'БАЛКОННЫЙ БЛОК',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: Colors.white,
                  ),
                ),
              ),
              _MirrorBtn(
                doorOnLeft: _doorOnLeft,
                onTap: () => setState(() => _doorOnLeft = !_doorOnLeft),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _doorOnLeft ? 'ДВЕРЬ СЛЕВА · ОКНО СПРАВА' : 'ОКНО СЛЕВА · ДВЕРЬ СПРАВА',
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: AppColors.gold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'ПЛАНКА МЕЖДУ ОКНОМ И ДВЕРЬЮ: 2 ММ · '
            'ВСЕГО = ОКНО + ПЛАНКА + ДВЕРЬ',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: Color(0xFF7E93AC),
            ),
          ),
          const SizedBox(height: 12),
          _ctrlLabel('ДВЕРЬ'),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              // Порядок как просил Босс: сэндвич → стекло+стекло → в пол.
              for (final i in const [1, 2, 0])
                _OptChip(
                  label: _doorKindNames[i],
                  selected: doorIdx == i,
                  onTap: () => setState(() => _doorKind = i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _ctrlLabel('ОКОННАЯ ЧАСТЬ'),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < 3; i++)
                _OptChip(
                  label: const [
                    'ГЛУХАРЬ',
                    'ГЛУХАРЬ + СТВОРКА',
                    'СТВОРКА + СТВОРКА',
                  ][i],
                  selected: preset == i,
                  onTap: () => _setWinPreset(i),
                ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              _OptChip(
                label: '− ЧАСТЬ',
                selected: false,
                onTap: () => _bumpWinParts(-1),
              ),
              const SizedBox(width: 6),
              _OptChip(
                label: '+ ЧАСТЬ',
                selected: false,
                onTap: () => _bumpWinParts(1),
              ),
              const Spacer(),
              Text(
                'ЧАСТЕЙ: $_winParts',
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
          if (_winParts > 1) ...[
            const SizedBox(height: 7),
            Row(
              children: [
                _OptChip(
                  label: 'РАЗДЕЛИТЬ',
                  selected: _winJointsNorm.any((j) => j != 0),
                  onTap: _pickWinJoints,
                ),
                const Spacer(),
                Text(
                  'СТЫКОВ: ${_winJointsNorm.where((j) => j != 0).length}',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
          ],
          if (_winParts > 1) ...[
            const SizedBox(height: 11),
            Row(
              children: [
                const Text(
                  'ШИРИНА ЧАСТЕЙ ОКНА',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    color: Color(0xFF7E93AC),
                  ),
                ),
                const Spacer(),
                Text(
                  _balconyWinMm > 0 ? 'ВСЕГО $_balconyWinMm ММ' : 'ВВЕДИ ШИРИНУ',
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            for (var i = 0; i < _winParts; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              _SectionWidthRow(
                index: i,
                mm: _balconyWinMm > 0
                    ? (_balconyWinMm * ws[i]).round()
                    : 0,
                onMinus: () => _bumpWinSection(i, -1),
                onPlus: () => _bumpWinSection(i, 1),
              ),
            ],
          ],
          const SizedBox(height: 10),
          const Text(
            'СВАЙП ВВЕРХ ПО СТЕКЛУ — КАМЕРНОСТЬ · ВНИЗ — ТОЛЩИНА\n'
            'ТАП ПО ЧЕРТЕЖУ: ОКНО — СТЕКЛОПАКЕТ, ДВЕРЬ — ВИД НИЗА, ЦИФРЫ — РАЗМЕР',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: Color(0xFF7E93AC),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ctrlLabel(String s) => Text(
        s,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: Color(0xFF7E93AC),
        ),
      );

  /// Ширина окна балконного блока в ММ (0 — ещё не задана).
  int get _balconyWinMm => _mmOf('ШИРИНА ОКНА');

  /// Общий габарит балконного блока по ширине — ВЕДУЩИЙ размер.
  /// Задаётся сверху; окно + планка + дверь = всего.
  /// Если сверху ещё пусто — считаем из частей.
  int get _balconyTotalW {
    final t = _mmOf('ШИРИНА');
    if (t > 0) return t;
    return _mmOf('ШИРИНА ОКНА') + _mmOf('ШИРИНА ДВЕРИ') + kBalconyPlankMm;
  }

  /// Доли ширины частей окна: пусто или не то число — поровну.
  List<double> get _winSecWidthsNorm {
    final n = _winParts.clamp(1, kMaxWinParts);
    if (_winSecW.length == n) {
      final sum = _winSecW.fold<double>(0, (a, b) => a + b);
      if (sum > 0) return [for (final w in _winSecW) w / sum];
    }
    return List<double>.filled(n, 1.0 / n);
  }

  /// Изменить ширину части окна i: отдаём/забираем долю у соседа.
  void _bumpWinSection(int i, int dir) {
    final n = _winParts.clamp(1, kMaxWinParts);
    if (n < 2) return;
    final ws = List<double>.from(_winSecWidthsNorm);
    if (i < 0 || i >= ws.length) return;
    final j = i == 0 ? 1 : i - 1;
    const d = 0.05;
    if (dir > 0) {
      if (ws[j] - d < 0.15) return;
      ws[i] += d;
      ws[j] -= d;
    } else {
      if (ws[i] - d < 0.15) return;
      ws[i] -= d;
      ws[j] += d;
    }
    setState(() => _winSecW = ws);
  }

  /// Соединители, выровненные по числу частей окна (длина = частей − 1).
  List<int> get _winJointsNorm {
    final n = _winParts.clamp(1, kMaxWinParts);
    final need = n - 1;
    if (need <= 0) return const [];
    if (_winJoints.length == need) return _winJoints;
    final out = List<int>.filled(need, 0);
    for (var i = 0; i < need && i < _winJoints.length; i++) {
      out[i] = _winJoints[i];
    }
    return out;
  }

  /// Выбор соединителей на стыках частей окна: НЕТ / ПЛАНКА / КОСТЬ.
  /// Стыков доступно ровно «частей − 1», на каждом — свой тип.
  Future<void> _pickWinJoints() async {
    final n = _winParts.clamp(1, kMaxWinParts);
    if (n < 2) return;
    final cur = List<int>.from(_winJointsNorm);
    final res = await showModalBottomSheet<List<int>>(
      context: context,
      backgroundColor: const Color(0xFF101820),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'РАЗДЕЛИТЬ ПЕРЕДНЮЮ ЧАСТЬ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'СТЫКОВ ДОСТУПНО: ${n - 1} · ВЫБЕРИ НА КАЖДОМ',
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: Color(0xFF7E93AC),
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < cur.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                Text(
                  'СТЫК ${i + 1}',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: Color(0xFF7E93AC),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var k = 0; k < 3; k++)
                      _OptChip(
                        label: const ['НЕТ', 'ПЛАНКА', 'КОСТЬ'][k],
                        selected: cur[i] == k,
                        onTap: () => setSheet(() => cur[i] = k),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              _OptChip(
                label: 'ГОТОВО',
                selected: true,
                onTap: () => Navigator.pop(ctx, cur),
              ),
            ],
          ),
        ),
      ),
    );
    if (res != null) setState(() => _winJoints = res);
  }

  /// Выбранный состав окна: 0 — цельный глухарь, 1 — глухарь + створка,
  /// 2 — створка + створка.
  int get _winPreset {
    if (_winParts < 2) return 0;
    return _winCellModes.length > 1 && _winCellModes[1] != 0 ? 2 : 1;
  }

  void _setWinPreset(int i) {
    setState(() {
      if (i == 0) {
        _winParts = 1;
        _winCellModes = const [0];
        _winSecW = const [];
      } else if (i == 1) {
        _winParts = 2;
        _winCellModes = const [0, 1];
        _winSecW = const [0.5, 0.5];
      } else {
        _winParts = 2;
        _winCellModes = const [1, 1];
        _winSecW = const [0.5, 0.5];
      }
    });
  }

  /// Добавить/убрать часть оконной части балконного блока.
  /// Новая часть — глухарь, ширины пересчитываются поровну.
  void _bumpWinParts(int dir) {
    setState(() {
      final n = (_winParts + dir).clamp(1, kMaxWinParts);
      if (n == _winParts) return;
      _winParts = n;
      final m = List<int>.from(_winCellModes);
      while (m.length < n) {
        m.add(0);
      }
      while (m.length > n) {
        m.removeLast();
      }
      _winCellModes = m;
      _winSecW = const [];
    });
  }

  /// Габарит в ММ по названию поля: сначала размеры с чертежа (тап по цифре),
  /// затем — размеры по пунктам комплектации.
  int _mmOf(String field) {
    final v = _visSizes[field];
    if (v != null && v > 0) return v;
    for (final e in _sizes.values) {
      final v = e[field];
      if (v != null && v > 0) return v;
    }
    return 0;
  }

  /// Плашка выбранного: вся цепочка дерева без «ЗАМЕР» + комплектация.
  /// ОКНО · ДВУХСТВОРЧАТОЕ · ПРОФИЛЬ 60 ММ · REHAU · КИРПИЧКА · С ОТЛИВОМ
  Widget _pickedBar() {
    final parts = <String>[
      for (var i = 1; i < _picked.length; i++) _picked[i],
      ..._multi,
    ];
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
          const Icon(Icons.window_rounded, size: 16, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              parts.isEmpty ? 'ОКНО' : parts.join('  ·  '),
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

  // ─────────────────────────── ЭЛЕМЕНТЫ ───────────────────────────
  Widget _cardTitle(String title, String sub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 9),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          sub,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF7E93AC),
          ),
        ),
      ],
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ПОЛЕ ВВОДА С ЗОЛОТЫМ СВЕЧЕНИЕМ ПРИ ФОКУСЕ
/// ═══════════════════════════════════════════════════════════════════
class _PremiumField extends StatefulWidget {
  const _PremiumField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.kb,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType? kb;

  @override
  State<_PremiumField> createState() => _PremiumFieldState();
}

class _PremiumFieldState extends State<_PremiumField> {
  final FocusNode _fn = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _fn.addListener(() {
      if (_focused != _fn.hasFocus) setState(() => _focused = _fn.hasFocus);
    });
  }

  @override
  void dispose() {
    _fn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppUi.label(widget.label,
            color: _focused ? AppColors.gold : const Color(0xFF7E93AC),
            size: 9),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            color: const Color(0xFF0A1220),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _focused
                  ? AppColors.gold.withOpacity(0.75)
                  : const Color(0xFF1B2C44),
            ),
            boxShadow: _focused
                ? [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _fn,
            keyboardType: widget.kb,
            cursorColor: AppColors.gold,
            cursorWidth: 1.6,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            decoration: InputDecoration(
              // ВАЖНО: гасим глобальную заливку темы (в светлой теме она белая
              // и «съедала» белый текст). Фон даёт сам контейнер — тёмный.
              filled: false,
              fillColor: Colors.transparent,
              hintText: widget.hint,
              hintStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Color(0xFF7E93AC),
              ),
              prefixIcon: Icon(widget.icon, size: 17, color: AppColors.gold),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ],
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ЗОЛОТАЯ КНОПКА С АНИМАЦИЕЙ НАЖАТИЯ
/// ═══════════════════════════════════════════════════════════════════
class _GoldButton extends StatefulWidget {
  const _GoldButton(this.text, this.icon, this.onTap, {super.key});
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<_GoldButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: () {
        flashScreen(flashOriginOf(context));
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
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
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ПРОЗРАЧНАЯ КНОПКА «НАЗАД» (стеклянная, с золотой рамкой)
/// ═══════════════════════════════════════════════════════════════════
class _GhostButton extends StatefulWidget {
  const _GhostButton(this.text, this.icon, this.onTap);
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_GhostButton> createState() => _GhostButtonState();
}

class _GhostButtonState extends State<_GhostButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: () {
        flashScreen(flashOriginOf(context));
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

/// ═══════════════════════════════════════════════════════════════════
///  КРУГЛАЯ КНОПКА-ИКОНКА (назад на главный экран)
/// ═══════════════════════════════════════════════════════════════════
class _RoundButton extends StatefulWidget {
  const _RoundButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_RoundButton> createState() => _RoundButtonState();
}

class _RoundButtonState extends State<_RoundButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: () {
        flashScreen(flashOriginOf(context));
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _down ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF0A1220),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.gold.withOpacity(0.42)),
          ),
          child: Icon(widget.icon, size: 19, color: AppColors.gold),
        ),
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ПРОБЕГАЮЩИЙ БЛИК ПО КАРТОЧКЕ
/// ═══════════════════════════════════════════════════════════════════
class _ShinePainter extends CustomPainter {
  _ShinePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    // Блик идёт мягко: широкая полоса, слабая яркость, без рывков.
    final x = (t * 1.7 - 0.35) * size.width;
    final w = size.width * 0.34;
    final rect = Rect.fromLTWH(x, 0, w, size.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(x, 0),
          Offset(x + w, size.height),
          [
            Colors.white.withOpacity(0.0),
            Colors.white.withOpacity(0.020),
            Colors.white.withOpacity(0.038),
            Colors.white.withOpacity(0.020),
            Colors.white.withOpacity(0.0),
          ],
          const [0.0, 0.28, 0.5, 0.72, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _ShinePainter old) => old.t != t;
}

/// ═══════════════════════════════════════════════════════════════════
///  ПРЕМИАЛЬНЫЙ ФОН — тёмный градиент, золотые орбы, парящие частицы
/// ═══════════════════════════════════════════════════════════════════
class _PremiumBg extends StatefulWidget {
  const _PremiumBg();

  @override
  State<_PremiumBg> createState() => _PremiumBgState();
}

class _PremiumBgState extends State<_PremiumBg>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(seconds: 22))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(painter: _BgPainter(_c.value)),
      ),
    );
  }
}

class _BgPainter extends CustomPainter {
  _BgPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // База — глубокий графитово-синий
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B1522), Color(0xFF060C16)],
        ).createShader(rect),
    );

    // Три медленно плывущих орба
    _orb(canvas, size, 0.22, 0.18, 0.55, AppColors.gold, 0.16, 0.0);
    _orb(canvas, size, 0.82, 0.72, 0.62, const Color(0xFF2E6FB8), 0.18, 0.33);
    _orb(canvas, size, 0.50, 0.95, 0.48, AppColors.bronze, 0.12, 0.66);

    // Парящие частицы
    final p = Paint();
    for (var i = 0; i < 46; i++) {
      final seed = i * 7.13;
      final bx = (math.sin(seed) * 0.5 + 0.5);
      final by = (math.cos(seed * 1.7) * 0.5 + 0.5);
      final drift = math.sin(t * math.pi * 2 + seed) * 0.035;
      final x = (bx + drift) * size.width;
      final y = ((by - t * 0.06) % 1.0) * size.height;
      final r = 0.7 + (i % 4) * 0.55;
      final a = 0.10 + (i % 5) * 0.055;
      p.color = (i % 3 == 0 ? AppColors.gold : const Color(0xFF9FB0C6))
          .withOpacity(a);
      canvas.drawCircle(Offset(x, y), r, p);
    }
  }

  void _orb(Canvas canvas, Size size, double cx, double cy, double r,
      Color color, double alpha, double phase) {
    final ang = t * math.pi * 2 + phase * math.pi * 2;
    final ox = cx + math.sin(ang) * 0.06;
    final oy = cy + math.cos(ang * 0.8) * 0.05;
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
  bool shouldRepaint(covariant _BgPainter old) => old.t != t;
}

/// ═══════════════════════════════════════════════════════════════════
///  ЧИП ВАРИАНТА (текстовая плашка с золотой рамкой)
/// ═══════════════════════════════════════════════════════════════════
class _OptChip extends StatelessWidget {
  const _OptChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        flashScreen(flashOriginOf(context));
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF12233A) : const Color(0xFF0B1524),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.gold.withOpacity(0.80)
                : const Color(0xFF1B2C44),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: selected ? AppColors.gold : Colors.white,
          ),
        ),
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  КНОПКА «ОТЗЕРКАЛИТЬ» (окно ⇄ дверь)
/// ═══════════════════════════════════════════════════════════════════
class _MirrorBtn extends StatelessWidget {
  const _MirrorBtn({required this.doorOnLeft, required this.onTap});

  final bool doorOnLeft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        flashScreen(flashOriginOf(context));
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF12233A),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.gold.withOpacity(0.70)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.flip(
              flipX: doorOnLeft,
              child: const Icon(Icons.compare_arrows_rounded,
                  size: 14, color: AppColors.gold),
            ),
            const SizedBox(width: 5),
            const Text(
              'ЗЕРКАЛО',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
                color: AppColors.gold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ЧИП ЧИСЛА СТВОРОК (1..4)
/// ═══════════════════════════════════════════════════════════════════
class _SashCountChip extends StatelessWidget {
  const _SashCountChip({
    required this.n,
    required this.selected,
    required this.onTap,
  });

  final int n;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        flashScreen(flashOriginOf(context));
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF12233A) : const Color(0xFF0B1524),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.gold.withOpacity(0.80)
                : const Color(0xFF1B2C44),
          ),
        ),
        child: Text(
          '$n',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: selected ? AppColors.gold : Colors.white,
          ),
        ),
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  СТРОКА ШИРИНЫ СЕКЦИИ: номер · мм · − / +
/// ═══════════════════════════════════════════════════════════════════
class _SectionWidthRow extends StatelessWidget {
  const _SectionWidthRow({
    required this.index,
    required this.mm,
    required this.onMinus,
    required this.onPlus,
  });

  final int index;
  final int mm;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'СЕКЦИЯ ${index + 1}',
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: Color(0xFF7E93AC),
          ),
        ),
        const Spacer(),
        _StepBtn(icon: Icons.remove_rounded, onTap: onMinus),
        SizedBox(
          width: 74,
          child: Text(
            mm > 0 ? '$mm ММ' : '—',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        _StepBtn(icon: Icons.add_rounded, onTap: onPlus),
      ],
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  КНОПКА ШАГА (− / +)
/// ═══════════════════════════════════════════════════════════════════
class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        flashScreen(flashOriginOf(context));
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF0B1524),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: AppColors.gold.withOpacity(0.42)),
        ),
        child: Icon(icon, size: 15, color: AppColors.gold),
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ДИАЛОГ ВВОДА РАЗМЕРА (тап по цифре на чертеже)
///  Замерщик вводит свой размер в ММ — чертёж перерисовывается,
///  авто-зазор пересчитывается сам.
/// ═══════════════════════════════════════════════════════════════════
class _DimDialog extends StatefulWidget {
  const _DimDialog({required this.field, required this.controller});

  final String field;
  final TextEditingController controller;

  @override
  State<_DimDialog> createState() => _DimDialogState();
}

class _DimDialogState extends State<_DimDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0B1524),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.gold.withOpacity(0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 3,
                  height: 15,
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.field,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.3,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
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
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF0A1220),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.gold.withOpacity(0.55)),
              ),
              child: TextField(
                controller: widget.controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                cursorColor: AppColors.gold,
                cursorWidth: 1.6,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
                decoration: const InputDecoration(
                  filled: false,
                  hintText: '0',
                  hintStyle: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3A4C66),
                  ),
                  suffixText: 'ММ',
                  suffixStyle: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.gold,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _GhostButton('ОТМЕНА', Icons.close_rounded,
                      () => Navigator.of(context).pop()),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _GoldButton('ОК', Icons.check_rounded, () {
                    final v =
                        int.tryParse(widget.controller.text.trim()) ?? 0;
                    Navigator.of(context).pop(v);
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ВЫПАДАЮЩЕЕ МЕНЮ ПЕТЕЛЬ (простая дверь ПВХ)
///  Количество 2..4 + режим открывания. Возвращает [кол-во, режим].
///  2 петли — стандартные: поворотно-откидной (2) или поворотный (1).
///  3 и более — только поворотный, петли усиленные.
/// ═══════════════════════════════════════════════════════════════════
class _HingeSheet extends StatefulWidget {
  const _HingeSheet({required this.count, required this.mode});

  final int count;
  final int mode;

  @override
  State<_HingeSheet> createState() => _HingeSheetState();
}

class _HingeSheetState extends State<_HingeSheet> {
  late int _n = widget.count.clamp(2, 4);
  late int _m = widget.mode.clamp(1, 2);

  @override
  Widget build(BuildContext context) {
    final forced = _n >= 3;
    final mode = forced ? 1 : _m;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 3,
                  height: 15,
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'ПЕТЛИ ДВЕРИ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.3,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'КОЛИЧЕСТВО',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Color(0xFF7E93AC),
              ),
            ),
            const SizedBox(height: 7),
            Wrap(
              spacing: 6,
              children: [
                for (var i = 2; i <= 4; i++)
                  _OptChip(
                    label: '$i ШТ',
                    selected: _n == i,
                    onTap: () => setState(() => _n = i),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'РЕЖИМ ОТКРЫВАНИЯ',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Color(0xFF7E93AC),
              ),
            ),
            const SizedBox(height: 7),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _OptChip(
                  label: 'ПОВОРОТНО-ОТКИДНОЙ',
                  selected: mode == 2,
                  onTap: forced ? () {} : () => setState(() => _m = 2),
                ),
                _OptChip(
                  label: 'ПОВОРОТНЫЙ',
                  selected: mode == 1,
                  onTap: () => setState(() => _m = 1),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              forced
                  ? '3 И БОЛЕЕ ПЕТЕЛЬ — ТОЛЬКО ПОВОРОТНЫЙ, ПЕТЛИ УСИЛЕННЫЕ'
                  : '2 ПЕТЛИ — СТАНДАРТНЫЕ, РЕЖИМ НА ВЫБОР',
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: AppColors.gold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _GhostButton('ОТМЕНА', Icons.close_rounded,
                      () => Navigator.of(context).pop()),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _GoldButton('ОК', Icons.check_rounded,
                      () => Navigator.of(context).pop([_n, mode])),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
