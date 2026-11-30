import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';

/// ═══════════════════════════════════════════════════════════════════
///  ВИДЕО-ЗАСТАВКА С ИНСТРУКЦИЕЙ  ·  v3.4.117
///  Показывается при входе в приложение: замерщик смотрит короткую
///  анимированную инструкцию и понимает порядок работы.
///  Сторонних пакетов НЕТ — анимация на Flutter, флаг «смотрел» —
///  в shared_preferences (ключ window_calc_intro_seen).
/// ═══════════════════════════════════════════════════════════════════
class IntroGuide {
  static const String _key = 'window_calc_intro_seen';

  /// Смотрел ли замерщик инструкцию (false — показать при входе).
  static Future<bool> seen() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_key) ?? false;
  }

  /// Отметить просмотр (или пропуск) — второй раз не показываем.
  static Future<void> markSeen() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_key, true);
  }

  /// Сбросить флаг — инструкция покажется снова (для проверки).
  static Future<void> reset() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  }
}

/// Один кадр инструкции: иконка, заголовок, подпись и пункты.
class _Slide {
  const _Slide(this.icon, this.title, this.sub, this.bullets);
  final IconData icon;
  final String title;
  final String sub;
  final List<String> bullets;
}

/// Кадры инструкции — по реальным шагам мастера.
const List<_Slide> _slides = [
  _Slide(
    Icons.play_circle_fill_rounded,
    'КАК РАБОТАТЬ',
    'Замерщик окон Almas · короткая инструкция',
    [
      'Приложение ведёт по шагам: от данных клиента до готового замерного листа',
      'Размеры и цена считаются сами — вручную считать не нужно',
      'Инструкцию можно пропустить и посмотреть снова с заставки',
    ],
  ),
  _Slide(
    Icons.person_rounded,
    'ШАГ 1 · ДАННЫЕ КЛИЕНТА',
    'Кому считаем окна',
    [
      'ИМЯ КЛИЕНТА · НОМЕР ТЕЛЕФОНА · АДРЕС ОБЪЕКТА',
      'КВАРТИРА и ЭТАЖ',
      'Дальше — кнопка «ДАЛЕЕ»',
    ],
  ),
  _Slide(
    Icons.account_tree_rounded,
    'ШАГ 2 · ЧТО ДЕЛАЕМ',
    'Дерево изделий прямо на экране',
    [
      'Изделие: ОКНО · БАЛКОННЫЙ БЛОК · БАЛКОН · ЛОДЖИЯ · ДВЕРЬ · ОТКОСЫ · ОТЛИВ · ПОДОКОННИКИ · ФАСАД',
      'Дальше: ПРОФИЛЬ 60/70 → МАРКА → СЕРИЯ → ТИП ДОМА',
      'Внизу — комплектация: можно отметить один пункт, несколько или все',
      'Кнопка «ПОДТВЕРДИТЬ» — замеру присваивается номер заказа',
    ],
  ),
  _Slide(
    Icons.window_rounded,
    'ШАГ 3 · ВИЗУАЛЬНЫЙ ЗАМЕР',
    'Чертёж изделия по ГОСТ',
    [
      'ТАП ПО ЦИФРЕ на чертеже — ввод своего размера в мм',
      'ТАП ПО СТВОРКЕ — тип открывания: Г · П · ПО · О',
      'СВАЙП ВВЕРХ по стеклу — камерность, ВНИЗ — толщина стеклопакета',
      'Кнопки сверху: число створок, ширина секций, петли двери',
    ],
  ),
  _Slide(
    Icons.calculate_rounded,
    'ШАГ 4 · СМЕТА',
    'Цена считается сама',
    [
      'Площадь изделия × цена за м²',
      'Учитываются профиль, марка, серия, стеклопакет и комплектация',
      'Монтаж и доставка — отдельными строками',
    ],
  ),
  _Slide(
    Icons.receipt_long_rounded,
    'ШАГ 5 · ЗАМЕРНЫЙ ЛИСТ',
    'Готовый документ для отправки',
    [
      'Номер заказа: ЗК-0001, ЗК-0002 и дальше',
      'Лист A4: слева чертёж, справа спецификация',
      'Отправка по адресатам: ЗАМЕРЩИК · КЛИЕНТ · ЗАВОД · МОНТАЖНИК',
      'Фото проёма и PDF — в том же листе',
    ],
  ),
  _Slide(
    Icons.folder_rounded,
    'АРХИВ И ПРАЙС',
    'Что ещё есть в приложении',
    [
      'ИСТОРИЯ — кнопка в шапке мастера: замеры и база клиентов',
      'НАСТРОЙКИ ПРАЙСА — свой ценник: себе · клиенту · монтажнику',
      'ПРОВЕРИТЬ ОБНОВЛЕНИЕ — версия и обновления',
    ],
  ),
];

/// ═══════════════════════════════════════════════════════════════════
///  ЭКРАН ИНСТРУКЦИИ (видео-заставка)
/// ═══════════════════════════════════════════════════════════════════
class IntroGuideScreen extends StatefulWidget {
  const IntroGuideScreen({super.key});

  @override
  State<IntroGuideScreen> createState() => _IntroGuideScreenState();
}

class _IntroGuideScreenState extends State<IntroGuideScreen>
    with SingleTickerProviderStateMixin {
  /// Сколько держится один кадр, прежде чем сам перейдёт к следующему.
  static const Duration _slideTime = Duration(seconds: 7);

  late final AnimationController _c;
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: _slideTime)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _next();
      })
      ..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _next() {
    if (_i >= _slides.length - 1) {
      _close();
      return;
    }
    setState(() => _i += 1);
    _c
      ..reset()
      ..forward();
  }

  void _prev() {
    if (_i == 0) return;
    setState(() => _i -= 1);
    _c
      ..reset()
      ..forward();
  }

  /// Закрыть инструкцию: ставим флаг «смотрел» и возвращаемся на заставку.
  Future<void> _close() async {
    await IntroGuide.markSeen();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = _slides[_i];
    return Scaffold(
      backgroundColor: AppColors.navy900,
      body: Stack(
        children: [
          const Positioned.fill(child: _IntroBg()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Column(
                children: [
                  _topBar(),
                  const SizedBox(height: 14),
                  _segments(),
                  const SizedBox(height: 18),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 420),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.06, 0),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: _slideBody(s, key: ValueKey<int>(_i)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _bottomBar(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── ВЕРХ: заголовок + ПРОПУСТИТЬ ──
  Widget _topBar() {
    return Row(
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
        const Expanded(
          child: Text(
            'ИНСТРУКЦИЯ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              color: AppColors.goldLight,
            ),
          ),
        ),
        GestureDetector(
          onTap: _close,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0A1220),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.gold.withOpacity(0.42)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.close_rounded, size: 14, color: AppColors.gold),
                SizedBox(width: 6),
                Text(
                  'ПРОПУСТИТЬ',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── ПОЛОСА КАДРОВ (сколько смотрено / сколько всего) ──
  Widget _segments() {
    return Row(
      children: [
        for (var i = 0; i < _slides.length; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          Expanded(
            child: SizedBox(
              height: 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: Stack(
                  children: [
                    Container(color: const Color(0xFF1B2C44)),
                    AnimatedBuilder(
                      animation: _c,
                      builder: (_, __) {
                        final v = i < _i ? 1.0 : (i == _i ? _c.value : 0.0);
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: v,
                            heightFactor: 1,
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: AppColors.goldGradient,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ── КАДР: «экран» с анимацией + текст ──
  Widget _slideBody(_Slide s, {Key? key}) {
    return SingleChildScrollView(
      key: key,
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _demoScreen(s),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.34),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(s.icon, color: AppColors.navy900, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      s.sub,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF9FB0C6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (final b in s.bullets) ...[
            _bullet(b),
            const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }

  Widget _bullet(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: AppColors.gold.withOpacity(0.16),
            borderRadius: BorderRadius.circular(5),
          ),
          child: const Icon(Icons.check_rounded,
              size: 11, color: AppColors.gold),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: Color(0xFFD7E1EE),
            ),
          ),
        ),
      ],
    );
  }

  /// «Экран видео»: чертёж окна, бегущая золотая полоса, подпись кадра.
  Widget _demoScreen(_Slide s) {
    return Container(
      width: double.infinity,
      height: 196,
      decoration: BoxDecoration(
        color: const Color(0xFF0A1220),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withOpacity(0.34)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.45),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) => CustomPaint(
                painter: _DemoPainter(_c.value, _i),
              ),
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF000000).withOpacity(0.70),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF1B2C44)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.smart_display_rounded,
                      size: 12, color: AppColors.gold),
                  const SizedBox(width: 6),
                  AppUi.label('КАДР ${_i + 1}/${_slides.length}',
                      color: const Color(0xFF9FB0C6), size: 9),
                ],
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Text(
              s.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: AppColors.goldLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── НИЗ: НАЗАД / ДАЛЕЕ ──
  Widget _bottomBar() {
    final last = _i == _slides.length - 1;
    return Row(
      children: [
        if (_i > 0) ...[
          _GhostBtn('НАЗАД', Icons.arrow_back_rounded, _prev),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: _GoldBtn(
            last ? 'НАЧАТЬ РАБОТУ' : 'ДАЛЕЕ',
            last ? Icons.check_rounded : Icons.arrow_forward_rounded,
            _next,
          ),
        ),
      ],
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ЗОЛОТАЯ КНОПКА
/// ═══════════════════════════════════════════════════════════════════
class _GoldBtn extends StatefulWidget {
  const _GoldBtn(this.text, this.icon, this.onTap);
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_GoldBtn> createState() => _GoldBtnState();
}

class _GoldBtnState extends State<_GoldBtn> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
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
///  ПРОЗРАЧНАЯ КНОПКА «НАЗАД»
/// ═══════════════════════════════════════════════════════════════════
class _GhostBtn extends StatefulWidget {
  const _GhostBtn(this.text, this.icon, this.onTap);
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_GhostBtn> createState() => _GhostBtnState();
}

class _GhostBtnState extends State<_GhostBtn> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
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
///  ФОН ЗАСТАВКИ — тёмный градиент, золотые орбы, парящие частицы
/// ═══════════════════════════════════════════════════════════════════
class _IntroBg extends StatefulWidget {
  const _IntroBg();

  @override
  State<_IntroBg> createState() => _IntroBgState();
}

class _IntroBgState extends State<_IntroBg>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(seconds: 20))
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
        builder: (_, __) => CustomPaint(painter: _IntroBgPainter(_c.value)),
      ),
    );
  }
}

class _IntroBgPainter extends CustomPainter {
  _IntroBgPainter(this.t);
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
    _orb(canvas, size, 0.84, 0.78, 0.60, const Color(0xFF2E6FB8), 0.16, 0.33);
    _orb(canvas, size, 0.48, 0.96, 0.46, AppColors.bronze, 0.11, 0.66);

    final p = Paint();
    for (var i = 0; i < 40; i++) {
      final seed = i * 7.13;
      final bx = (math.sin(seed) * 0.5 + 0.5);
      final by = (math.cos(seed * 1.7) * 0.5 + 0.5);
      final drift = math.sin(t * math.pi * 2 + seed) * 0.035;
      final x = (bx + drift) * size.width;
      final y = ((by - t * 0.06) % 1.0) * size.height;
      final r = 0.7 + (i % 4) * 0.5;
      final a = 0.09 + (i % 5) * 0.05;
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
        ..shader = RadialGradient(
          colors: [color.withOpacity(alpha), color.withOpacity(0.0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant _IntroBgPainter old) => old.t != t;
}

/// ═══════════════════════════════════════════════════════════════════
///  АНИМАЦИЯ «ЭКРАНА»: чертёж окна + бегущая золотая полоса
/// ═══════════════════════════════════════════════════════════════════
class _DemoPainter extends CustomPainter {
  _DemoPainter(this.t, this.index);
  final double t;
  final int index;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final frame = Rect.fromLTWH(w * 0.12, h * 0.20, w * 0.76, h * 0.60);

    // стекло
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame, const Radius.circular(8)),
      Paint()..color = const Color(0xFF10233A),
    );

    // створки: вертикальный и горизонтальный импосты
    final line = Paint()
      ..color = const Color(0xFF2A4468)
      ..strokeWidth = 1.6;
    canvas.drawLine(Offset(frame.center.dx, frame.top),
        Offset(frame.center.dx, frame.bottom), line);
    canvas.drawLine(Offset(frame.left, frame.center.dy),
        Offset(frame.right, frame.center.dy), line);

    // плюсики в стекле (как на чертеже)
    final plus = Paint()
      ..color = const Color(0xFF3E5A7C)
      ..strokeWidth = 1.2;
    for (final c in [
      Offset(frame.left + frame.width * 0.25, frame.top + frame.height * 0.25),
      Offset(frame.right - frame.width * 0.25, frame.top + frame.height * 0.25),
      Offset(frame.left + frame.width * 0.25, frame.bottom - frame.height * 0.25),
      Offset(frame.right - frame.width * 0.25, frame.bottom - frame.height * 0.25),
    ]) {
      const d = 5.0;
      canvas.drawLine(Offset(c.dx - d, c.dy), Offset(c.dx + d, c.dy), plus);
      canvas.drawLine(Offset(c.dx, c.dy - d), Offset(c.dx, c.dy + d), plus);
    }

    // бегущая золотая полоса — «кадр видео»
    final x = frame.left + frame.width * t;
    final band = Rect.fromLTWH(x - w * 0.07, frame.top, w * 0.14, frame.height);
    canvas.drawRect(
      band,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppColors.gold.withOpacity(0.0),
            AppColors.gold.withOpacity(0.20),
            AppColors.gold.withOpacity(0.0),
          ],
        ).createShader(band),
    );

    // контур рамы
    canvas.drawRRect(
      RRect.fromRectAndRadius(frame, const Radius.circular(8)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.gold.withOpacity(0.62),
    );

    // размерная линия снизу
    final dimY = frame.bottom + h * 0.10;
    final dim = Paint()
      ..color = const Color(0xFF8FA3BC)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(frame.left, dimY), Offset(frame.right, dimY), dim);
    canvas.drawLine(Offset(frame.left, frame.bottom),
        Offset(frame.left, dimY + 4), dim);
    canvas.drawLine(Offset(frame.right, frame.bottom),
        Offset(frame.right, dimY + 4), dim);

    // пульсирующая точка-«запись»
    final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 2);
    canvas.drawCircle(
      Offset(w * 0.12 + 6, h * 0.20 - 12),
      3 + pulse * 1.6,
      Paint()..color = AppColors.gold.withOpacity(0.35 + pulse * 0.45),
    );
  }

  @override
  bool shouldRepaint(covariant _DemoPainter old) =>
      old.t != t || old.index != index;
}
