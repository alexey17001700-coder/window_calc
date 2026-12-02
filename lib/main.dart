import 'dart:async';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';
import 'screen_flash.dart';
import 'viewer3d.dart';
import 'update_checker.dart';
import 'onboarding.dart';
import 'auto_demo.dart';
import 'guide_layer.dart';
import 'measure_history.dart';
import 'price_editor.dart';

/// Глобальный навигатор: позволяет переключать экраны из колбэков,
/// даже когда контекст исходного экрана уже уничтожен (pushReplacement).
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlmasApp());
}

class AlmasApp extends StatefulWidget {
  const AlmasApp({super.key});

  @override
  State<AlmasApp> createState() => _AlmasAppState();
}

class _AlmasAppState extends State<AlmasApp> {
  ThemeMode _mode = ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final p = await SharedPreferences.getInstance();
    final v = p.getString('theme_mode') ?? 'dark';
    if (!mounted) return;
    setState(() {
      _mode = v == 'light'
          ? ThemeMode.light
          : v == 'system'
              ? ThemeMode.system
              : ThemeMode.dark;
    });
  }

  Future<void> toggleTheme() async {
    final next = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    final p = await SharedPreferences.getInstance();
    await p.setString('theme_mode', next == ThemeMode.dark ? 'dark' : 'light');
    if (!mounted) return;
    setState(() => _mode = next);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Замерщик окон Almas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _mode,
      navigatorKey: appNavigatorKey,
      builder: (context, child) => ScreenFlash(
        key: appFlashKey,
        child: child ?? const SizedBox.shrink(),
      ),
      home: SplashScreen(onToggleTheme: toggleTheme),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  ЗАСТАВКА — ГЛАВНЫЙ ЭКРАН ПРИЛОЖЕНИЯ
//  Отдельной «Панели замерщика» больше НЕТ: после замера и по кнопке
//  «назад» приложение всегда возвращается СЮДА.
// ═══════════════════════════════════════════════════════════════════
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onToggleTheme});
  final Future<void> Function() onToggleTheme;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  final List<String> _log = [];
  final ScrollController _logScroll = ScrollController();
  double _progress = 0;
  bool _ready = false;
  bool _busy = false;
  bool _checking = false;
  String? _updateVersion;

  /// ВЕРСИЯ СБОРКИ — видна на заставке. Нужна, чтобы сразу понять,
  /// какая сборка стоит на телефоне: старая или новая.
  String _appVersion = '';
  int _capIndex = 0;
  Timer? _capTimer;
  final GlobalKey<ScreenFlashState> _flashKey = GlobalKey<ScreenFlashState>();
  final GlobalKey _startBtnKey = GlobalKey();
  final GlobalKey _checkBtnKey = GlobalKey();

  // ─── ОБУЧЕНИЕ: палец-курсор + крупная подсказка на заставке ───
  bool _autoIntro = false;
  String _guideHint = '';
  GuideHintAlign _guideAlign = GuideHintAlign.bottom;
  Offset? _guideTarget;
  bool _guidePress = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..forward();
    _capTimer = Timer.periodic(const Duration(milliseconds: 2200), (_) {
      if (!mounted) return;
      setState(() => _capIndex = (_capIndex + 1) % _caps.length);
    });
    _boot();
  }

  @override
  void dispose() {
    _capTimer?.cancel();
    _c.dispose();
    _logScroll.dispose();
    super.dispose();
  }

  /// Добавить строку в лог и прокрутить панель вниз.
  void _push(String line, double progress, {bool busy = false}) {
    if (!mounted) return;
    setState(() {
      _log.add(line);
      _progress = progress;
      _busy = busy;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_logScroll.hasClients) {
        _logScroll.animateTo(
          _logScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Заменить последнюю строку лога (для «выполняется…» → результат).
  void _replaceLast(String line, double progress) {
    if (!mounted) return;
    setState(() {
      if (_log.isNotEmpty) _log.removeLast();
      _log.add(line);
      _progress = progress;
      _busy = false;
    });
  }

  Future<void> _boot() async {
    const tick = Duration(milliseconds: 240);

    // Версия сборки — на заставку: сразу видно, старая она или новая.
    try {
      final info = await PackageInfo.fromPlatform();
      _appVersion = info.version;
    } catch (_) {}

    _push('ИНИЦИАЛИЗАЦИЯ ЯДРА', 0.10);
    await Future.delayed(tick);
    _push('ЗАГРУЗКА ПРАЙС-ЛИСТА', 0.24);
    await Future.delayed(tick);
    _push('ПОДГОТОВКА ШАБЛОНОВ ОКОН', 0.38);
    await Future.delayed(tick);
    _push('ПРОВЕРКА ЦЕЛОСТНОСТИ ДАННЫХ', 0.52);
    await Future.delayed(tick);

    // ── Реальная проверка обновлений ──
    _push('ПРОВЕРКА ОБНОВЛЕНИЙ...', 0.64, busy: true);
    final res = await UpdateChecker.check();
    if (!mounted) return;
    if (res.error != null) {
      _replaceLast('ОБНОВЛЕНИЯ: НЕ ПРОВЕРЕНО (${res.error})', 0.78);
    } else if (res.hasUpdate) {
      _updateVersion = res.latestVersion;
      _replaceLast('ДОСТУПНО ОБНОВЛЕНИЕ v${res.latestVersion}', 0.78);
    } else {
      _replaceLast('ОБНОВЛЕНИЙ НЕТ · ВЕРСИЯ ${res.currentVersion}', 0.78);
    }

    await Future.delayed(tick);
    _push('СИНХРОНИЗАЦИЯ С СЕРВЕРОМ', 0.90);
    await Future.delayed(tick);
    _push('СИСТЕМА ГОТОВА', 1.00);
    await Future.delayed(const Duration(milliseconds: 320));
    if (!mounted) return;
    setState(() => _ready = true);

    // ИНСТРУКЦИЯ: при первом входе показываем обучение.
    // Смотрел или пропустил — флаг в shared_preferences, второй раз не мешает.
    final introSeen = await AutoDemo.seen();
    if (!mounted) return;
    if (!introSeen) {
      _openIntro();
      return;
    }

    // ДИАЛОГ ОБНОВЛЕНИЯ ПРИ ЗАПУСКЕ — как было, но без «залипания».
    // Показывается ОДИН раз на версию: нажал «Позже» — версия запомнена
    // и больше не всплывает, пока не выйдет следующая. Обновился —
    // версия сравнялась с релизом, диалога нет.
    if (_updateVersion != null) {
      final skipped = await UpdateChecker.isSkipped(_updateVersion!);
      if (!mounted) return;
      if (!skipped) {
        UpdateChecker.showUpdate(context, _updateVersion!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy900,
      body: Stack(
        children: [
          ScreenFlash(
            key: _flashKey,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: FadeTransition(
                        opacity: _c,
                        child: _model3d(),
                      ),
                    ),
                    const SizedBox(height: 22),
                    FadeTransition(
                      opacity: _c,
                      child: Row(
                        children: [
                          _logo(),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ЗАМЕРЩИК ОКОН',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  _appVersion.isEmpty
                                      ? 'ALMAS · ПРОФЕССИОНАЛЬНЫЙ РАСЧЁТ'
                                      : 'ALMAS · СБОРКА $_appVersion',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    _progressBar(),
                    const SizedBox(height: 20),
                    _logPanel(),
                    const SizedBox(height: 16),
                    if (_ready) _startButton(),
                    if (_ready) const SizedBox(height: 10),
                    if (_ready) _introButton(),
                    if (_ready) const SizedBox(height: 10),
                    if (_ready) _toolsRow(),
                    if (_ready) const SizedBox(height: 10),
                    if (_ready) _checkButton(),
                  ],
                ),
              ),
            ),
          ),
          if (_autoIntro)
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

  Widget _model3d() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.navy900,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(child: Viewer3D()),
          Positioned(
            left: 12,
            top: 12,
            right: 12,
            child: _capabilityCard(),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF000000).withOpacity(0.72),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF1B2C44)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.swipe_rounded,
                      size: 12, color: Color(0xFF7E93AC)),
                  const SizedBox(width: 6),
                  AppUi.label('ОКНО 1300 × 1400 ММ',
                      color: const Color(0xFF7E93AC), size: 9),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Карточка «ЧТО УМЕЕТ» — возможности приложения, меняются по кругу.
  Widget _capabilityCard() {
    final c = _caps[_capIndex];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF000000).withOpacity(0.74),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withOpacity(0.45)),
      ),
      child: Row(
        children: [
          Icon(c.icon, size: 16, color: AppColors.gold),
          const SizedBox(width: 9),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 340),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.35),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: Column(
                key: ValueKey<int>(_capIndex),
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    c.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    c.sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                      color: Color(0xFF9FB0C6),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_capIndex + 1}/${_caps.length}',
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _logo() {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.4),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Icon(Icons.window_rounded,
          color: AppColors.navy900, size: 30),
    );
  }

  Widget _progressBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppUi.label(
                _busy
                    ? 'ПРОВЕРКА ОБНОВЛЕНИЙ'
                    : (_log.isEmpty ? 'ЗАГРУЗКА СИСТЕМЫ' : _log.last),
                color: const Color(0xFF7E93AC),
                size: 10.5,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${(_progress * 100).round()}%',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.gold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Stack(
            children: [
              Container(height: 4, color: const Color(0xFF1B2C44)),
              AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOut,
                widthFactor: _progress,
                child: Container(
                  height: 4,
                  decoration: const BoxDecoration(
                    gradient: AppColors.goldGradient,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _logPanel() {
    return Container(
      width: double.infinity,
      height: 144,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF000000),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1B2C44)),
      ),
      child: ListView.builder(
        controller: _logScroll,
        itemCount: _log.length + (_busy ? 1 : 0),
        itemBuilder: (_, i) {
          if (i >= _log.length) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.6,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.gold),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ВЫПОЛНЯЕТСЯ...',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          final last = i == _log.length - 1 && !_busy;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Icon(
                  last ? Icons.check_circle_rounded : Icons.check_rounded,
                  size: 13,
                  color: last ? AppColors.gold : const Color(0xFF3E5A7C),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _log[i],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: last
                          ? AppColors.goldLight
                          : const Color(0xFF6E819A),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _startButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.navy900,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
        key: _startBtnKey,
        onPressed: () => _openOnboarding(flashOriginOfKey(_startBtnKey)),
        child: const Text('НАЧАТЬ РАБОТУ'),
      ),
    );
  }

  /// Открыть мастер замера. Колбэки работают через глобальный навигатор —
  /// контекст этого экрана после pushReplacement уже мёртв.
  void _openOnboarding([Offset? origin]) {
    _flashKey.currentState?.fire(origin);
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    nav.push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, a, __) => FadeTransition(
          opacity: a,
          child: OnboardingScreen(
            onBack: _leaveWizard,
            onFinish: _leaveWizard,
          ),
        ),
      ),
    );
  }

  /// Выход из мастера — ВСЕГДА обратно на заставку.
  /// Отдельного экрана «Панель замерщика» больше нет: он и выкидывал
  /// Босса «в другое приложение» после обучения и по кнопке «назад».
  void _leaveWizard() {
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    if (nav.canPop()) {
      nav.pop();
      return;
    }
    nav.pushAndRemoveUntil(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, a, __) => FadeTransition(
          opacity: a,
          child: SplashScreen(onToggleTheme: widget.onToggleTheme),
        ),
      ),
      (route) => false,
    );
  }

  /// Открыть инструкцию-заставку (первый вход или кнопка «ИНСТРУКЦИЯ»).
  /// Сначала палец показывает и «нажимает» кнопку «НАЧАТЬ РАБОТУ»,
  /// потом открывается реальный мастер в авто-режиме.
  void _openIntro([Offset? origin]) {
    _flashKey.currentState?.fire(origin);
    AutoDemo.markSeen();
    setState(() => _autoIntro = true);
    _runAutoIntro();
  }

  /// Палец на заставке: показывает «НАЧАТЬ РАБОТУ» и нажимает её.
  Future<void> _runAutoIntro() async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() {
      _guideHint = 'НАЖМИТЕ «НАЧАТЬ РАБОТУ»';
      _guideAlign = GuideHintAlign.bottom;
      _guideTarget = _keyCenter(_startBtnKey);
    });
    await Future.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    setState(() => _guidePress = true);
    await Future.delayed(const Duration(milliseconds: 620));
    if (!mounted) return;
    setState(() {
      _guidePress = false;
      _autoIntro = false;
      _guideHint = '';
    });
    _openOnboardingAuto();
  }

  /// Центр виджета по ключу в глобальных координатах (для пальца).
  Offset? _keyCenter(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  /// Мастер замера в АВТО-РЕЖИМЕ (обучение): приложение само проходит
  /// от данных клиента до замерного листа и возвращает на заставку.
  void _openOnboardingAuto() {
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    nav.push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, a, __) => FadeTransition(
          opacity: a,
          child: OnboardingScreen(
            auto: true,
            onBack: _leaveWizard,
            onFinish: _leaveWizard,
          ),
        ),
      ),
    );
  }

  /// Кнопка «ИНСТРУКЦИЯ» — посмотреть обучение повторно.
  Widget _introButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.goldLight,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: AppColors.gold.withOpacity(0.55)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
        onPressed: () => _openIntro(),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.play_circle_fill_rounded, size: 18),
            SizedBox(width: 9),
            Text('ИНСТРУКЦИЯ'),
          ],
        ),
      ),
    );
  }

  /// Две компактные кнопки: архив замеров и прайс.
  /// Раньше это жило в «Панели замерщика» — теперь прямо на заставке.
  Widget _toolsRow() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.gold,
              minimumSize: const Size.fromHeight(46),
              side: BorderSide(color: AppColors.gold.withOpacity(0.45)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            onPressed: _openArchive,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder_rounded, size: 16),
                SizedBox(width: 7),
                Text('АРХИВ'),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.gold,
              minimumSize: const Size.fromHeight(46),
              side: BorderSide(color: AppColors.gold.withOpacity(0.45)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            onPressed: _openPrice,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.tune_rounded, size: 16),
                SizedBox(width: 7),
                Text('ПРАЙС'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Сохранённые замеры (архив) — без промежуточной панели.
  void _openArchive() {
    _flashKey.currentState?.fire();
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    nav.push(MaterialPageRoute(builder: (_) => HistoryView(onOpen: _openDraft)));
  }

  /// Открыть сохранённый замер в мастере. Правки сохраняются как ДУБЛЬ —
  /// оригинальная запись остаётся нетронутой.
  Future<void> _openDraft(MeasureRecord r) async {
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    await nav.push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, a, __) => FadeTransition(
          opacity: a,
          child: OnboardingScreen(
            draft: r,
            onBack: _leaveWizard,
            onFinish: _leaveWizard,
          ),
        ),
      ),
    );
  }

  /// Настройки прайса — без промежуточной панели.
  void _openPrice() {
    _flashKey.currentState?.fire();
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    nav.push(MaterialPageRoute(builder: (_) => const PriceEditorScreen()));
  }

  /// Кнопка ручной проверки обновлений на главном экране.
  Widget _checkButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.gold,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: AppColors.gold.withOpacity(0.55)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
        key: _checkBtnKey,
        onPressed: _checking
            ? null
            : () => _manualCheck(flashOriginOfKey(_checkBtnKey)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_checking)
              const SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
                ),
              )
            else
              const Icon(Icons.system_update_rounded, size: 18),
            const SizedBox(width: 9),
            Text(
              _checking
                  ? 'ПРОВЕРКА...'
                  : (_updateVersion == null
                      ? 'ПРОВЕРИТЬ ОБНОВЛЕНИЕ'
                      : 'ОБНОВЛЕНИЕ v$_updateVersion · НАЖАТЬ'),
            ),
          ],
        ),
      ),
    );
  }

  /// Ручная проверка обновлений: пишет в лог, при находке открывает диалог.
  Future<void> _manualCheck([Offset? origin]) async {
    _flashKey.currentState?.fire(origin);
    setState(() => _checking = true);
    _push('РУЧНАЯ ПРОВЕРКА ОБНОВЛЕНИЙ...',
        _progress < 0.64 ? 0.64 : _progress,
        busy: true);

    final res = await UpdateChecker.check();
    if (!mounted) return;

    if (res.error != null) {
      _replaceLast('ОБНОВЛЕНИЯ: НЕ ПРОВЕРЕНО (${res.error})', _progress);
      setState(() => _checking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось проверить: ${res.error}')),
      );
      return;
    }

    if (res.hasUpdate) {
      _replaceLast('ДОСТУПНО ОБНОВЛЕНИЕ v${res.latestVersion}', _progress);
      setState(() => _checking = false);
      _updateVersion = res.latestVersion;
      UpdateChecker.showUpdate(context, res.latestVersion!);
    } else {
      _replaceLast('ОБНОВЛЕНИЙ НЕТ · ВЕРСИЯ ${res.currentVersion}', _progress);
      setState(() => _checking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Обновлений нет · версия ${res.currentVersion}')),
      );
    }
  }
}

/// Возможность приложения — строка на заставке.
class _Capability {
  const _Capability(this.icon, this.title, this.sub);
  final IconData icon;
  final String title;
  final String sub;
}

/// Что умеет приложение — показывается на заставке по кругу.
const List<_Capability> _caps = [
  _Capability(Icons.view_in_ar_rounded, '3D-ПРОСМОТР ОКНА',
      'Модель вращается пальцем'),
  _Capability(Icons.architecture_rounded, 'ЧЕРТЁЖ ПО ГОСТ',
      'Створки Г · П · ПО · О'),
  _Capability(Icons.account_tree_rounded, 'ДЕРЕВО ИЗДЕЛИЙ',
      'Окно · балкон · дверь · фасад'),
  _Capability(Icons.straighten_rounded, 'РАЗМЕРЫ В ММ И СМ',
      'Проверка допусков'),
  _Capability(Icons.calculate_rounded, 'СМЕТА НА МЕСТЕ',
      'Цена считается сама'),
  _Capability(Icons.history_rounded, 'ИСТОРИЯ И КЛИЕНТЫ',
      'До 300 замеров в памяти'),
  _Capability(Icons.photo_camera_rounded, 'ФОТО И PDF-ЛИСТ',
      'Отправка клиенту'),
  _Capability(Icons.system_update_rounded, 'ОБНОВЛЕНИЕ ПО ВОЗДУХУ',
      'Проверка версии'),
];