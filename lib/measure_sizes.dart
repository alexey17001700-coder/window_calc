import 'dart:async';

import 'package:flutter/material.dart';

import 'services/voice_input_service.dart';
import 'theme.dart';
import 'screen_flash.dart';
import 'utils/dimension_parser.dart';

/// Запись для отмены последней голосовой вставки.
class _UndoEntry {
  const _UndoEntry(this.item, this.field, this.value);

  final String item;
  final String field;
  final String value;
}

/// ═══════════════════════════════════════════════════════════════════
///  ШАГ «РАЗМЕРЫ»  ·  v3.4.26
///  По одному экрану на КАЖДЫЙ отмеченный пункт комплектации.
///  Единицу (ММ или СМ) замерщик выбирает ЯВНО — тапом по бейджу.
///  Программа больше НЕ угадывает единицу по величине числа.
///  Плюс проверка разумности: размер вне допуска не пропускается.
/// ═══════════════════════════════════════════════════════════════════

/// Описание одного поля размера.
class SizeSpec {
  const SizeSpec(
    this.label,
    this.hint, {
    this.minMm = 100,
    this.maxMm = 6000,
  });

  final String label;
  final String hint;

  /// Разумный минимум в ММ — ниже считаем ошибкой ввода.
  final int minMm;

  /// Разумный максимум в ММ — выше считаем ошибкой ввода.
  final int maxMm;
}

/// Наборы полей по пунктам комплектации.
const Map<String, List<SizeSpec>> sizeSpecs = {
  'ПРОСТО ОКНО': [
    SizeSpec('ШИРИНА', '1300', minMm: 300, maxMm: 4000),
    SizeSpec('ВЫСОТА', '1400', minMm: 300, maxMm: 4000),
  ],
  'С ОТЛИВОМ': [
    SizeSpec('ШИРИНА', '1300', minMm: 300, maxMm: 4000),
    SizeSpec('ВЫСОТА', '1400', minMm: 300, maxMm: 4000),
    SizeSpec('ВЫНОС ОТЛИВА', '180', minMm: 50, maxMm: 600),
  ],
  'С ПОДОКОННИКОМ': [
    SizeSpec('ШИРИНА', '1300', minMm: 300, maxMm: 4000),
    SizeSpec('ВЫСОТА', '1400', minMm: 300, maxMm: 4000),
    SizeSpec('ДЛИНА ПОДОКОННИКА', '1400', minMm: 300, maxMm: 4000),
    SizeSpec('ГЛУБИНА ПОДОКОННИКА', '300', minMm: 100, maxMm: 800),
  ],
  // Откосы: только ГЛУБИНА и ВЫСОТА откоса (боковой и верхний
  // считаются по одной глубине — так и мерят на объекте).
  'С ОТКОСАМИ': [
    SizeSpec('ШИРИНА', '1300', minMm: 300, maxMm: 4000),
    SizeSpec('ВЫСОТА', '1400', minMm: 300, maxMm: 4000),
    SizeSpec('ГЛУБИНА ОТКОСА', '150', minMm: 40, maxMm: 600),
    SizeSpec('ВЫСОТА ОТКОСА', '1400', minMm: 100, maxMm: 4000),
  ],
  'АБРИС': [
    SizeSpec('ШИРИНА', '1300', minMm: 300, maxMm: 4000),
    SizeSpec('ВЫСОТА', '1400', minMm: 300, maxMm: 4000),
    SizeSpec('РАДИУС / УГОЛ', '600', minMm: 100, maxMm: 3000),
  ],
  'ПСУЛ': [
    SizeSpec('ШИРИНА', '1300', minMm: 300, maxMm: 4000),
    SizeSpec('ВЫСОТА', '1400', minMm: 300, maxMm: 4000),
    SizeSpec('ДЛИНА ПСУЛ', '1400', minMm: 300, maxMm: 4000),
  ],
  'ОТМАЗКА': [
    SizeSpec('ШИРИНА', '1300', minMm: 300, maxMm: 4000),
    SizeSpec('ВЫСОТА', '1400', minMm: 300, maxMm: 4000),
  ],
  'ОТМАЗКА С ДВУХ СТОРОН': [
    SizeSpec('ШИРИНА', '1300', minMm: 300, maxMm: 4000),
    SizeSpec('ВЫСОТА', '1400', minMm: 300, maxMm: 4000),
  ],
};

/// Поля по умолчанию, если пункт неизвестен.
const List<SizeSpec> _fallback = [
  SizeSpec('ШИРИНА', '1300', minMm: 300, maxMm: 4000),
  SizeSpec('ВЫСОТА', '1400', minMm: 300, maxMm: 4000),
];

/// Единицы ввода: замерщик выбирает ЯВНО, программа не угадывает.
const String kUnitMm = 'ММ';
const String kUnitCm = 'СМ';

/// Разбор введённого числа → МИЛЛИМЕТРЫ с ЯВНОЙ единицей.
/// null — поле пустое или в нём мусор.
int? mmFrom(String raw, String unit) {
  final t = raw.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  if (v == null || v <= 0) return null;
  final mm = unit == kUnitCm ? v * 10 : v;
  return mm.round();
}

/// Совместимость: разбор без указания единицы считает ввод в ММ.
int? parseToMm(String raw) => mmFrom(raw, kUnitMm);

/// Совместимость: раньше программа угадывала единицу сама.
/// Теперь единицу выбирает замерщик — функция оставлена для совместимости.
String detectedUnit(String raw) => raw.trim().isEmpty ? '' : kUnitMm;

/// Проверка разумности размера. null — всё в порядке,
/// иначе текст ошибки для замерщика.
String? sizeError(int? mm, SizeSpec spec) {
  if (mm == null) return null;
  if (mm < spec.minMm) return 'МАЛО · МИН ${spec.minMm} ММ';
  if (mm > spec.maxMm) return 'МНОГО · МАКС ${spec.maxMm} ММ';
  return null;
}

/// ═══════════════════════════════════════════════════════════════════
///  ЭКРАН ВВОДА РАЗМЕРОВ: пункт за пунктом, каждый — отдельное окно
/// ═══════════════════════════════════════════════════════════════════
class MeasureSizesView extends StatefulWidget {
  const MeasureSizesView({
    super.key,
    required this.items,
    required this.onDone,
    required this.onBack,
  });

  /// Отмеченные пункты комплектации — по одному экрану на каждый.
  final List<String> items;

  /// Готово: размеры по пунктам, уже в МИЛЛИМЕТРАХ.
  final ValueChanged<Map<String, Map<String, int>>> onDone;

  /// Выход назад — к дереву.
  final VoidCallback onBack;

  @override
  State<MeasureSizesView> createState() => _MeasureSizesViewState();
}

class _MeasureSizesViewState extends State<MeasureSizesView> {
  /// Номер текущего пункта.
  int _i = 0;

  /// Контроллеры полей: ключ «пункт|поле».
  final Map<String, TextEditingController> _c = {};

  /// Выбранная единица по полю: ключ «пункт|поле» → ММ или СМ.
  final Map<String, String> _unit = {};

  /// Итог в миллиметрах: пункт → поле → мм.
  final Map<String, Map<String, int>> _mm = {};

  // ─── ГОЛОСОВОЙ ЗАМЕР ───────────────────────────────────────────
  final VoiceInputService _voice = VoiceInputService.instance;
  StreamSubscription<String>? _fragSub;
  StreamSubscription<VoiceEvent>? _evSub;
  bool _listening = false;
  String _heard = '';
  String? _voiceError;
  Object? _pending; // ParsedDimension | ParseAmbiguity
  String? _justInserted;
  Timer? _pulseTimer;
  final List<_UndoEntry> _undo = [];

  List<SizeSpec> _specs(String item) => sizeSpecs[item] ?? _fallback;

  TextEditingController _ctrl(String item, String field) =>
      _c.putIfAbsent('$item|$field', TextEditingController.new);

  /// Текущая единица поля (по умолчанию — ММ).
  String _unitOf(String item, String field) =>
      _unit['$item|$field'] ?? kUnitMm;

  /// Переключить единицу поля: ММ ↔ СМ.
  void _toggleUnit(String item, String field) {
    setState(() {
      final k = '$item|$field';
      _unit[k] = (_unit[k] ?? kUnitMm) == kUnitMm ? kUnitCm : kUnitMm;
    });
  }

  @override
  void initState() {
    super.initState();
    _fragSub = _voice.speechFragments.listen((t) {
      if (!mounted) return;
      setState(() => _heard = t);
      _applyVoice(t);
    });
    _evSub = _voice.voiceEvents.listen((e) {
      if (!mounted) return;
      setState(() {
        _listening = e.state == VoiceState.listening;
        _voiceError = e.state == VoiceState.error ? e.message : null;
      });
    });
  }

  @override
  void dispose() {
    _fragSub?.cancel();
    _evSub?.cancel();
    _pulseTimer?.cancel();
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Собрать текущий пункт в миллиметрах (с учётом выбранной единицы).
  void _collect(int index) {
    final item = widget.items[index];
    final out = <String, int>{};
    for (final s in _specs(item)) {
      final mm = mmFrom(_ctrl(item, s.label).text, _unitOf(item, s.label));
      if (mm != null) out[s.label] = mm;
    }
    _mm[item] = out;
  }

  /// Проверить текущий пункт: нет ли размеров вне допуска.
  /// Возвращает название первого плохого поля или null.
  String? _badField(int index) {
    final item = widget.items[index];
    for (final s in _specs(item)) {
      final mm = mmFrom(_ctrl(item, s.label).text, _unitOf(item, s.label));
      if (sizeError(mm, s) != null) return s.label;
    }
    return null;
  }

  void _next() {
    final bad = _badField(_i);
    if (bad != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF3A1620),
            content: Text(
              'ПРОВЕРЬ «$bad»: РАЗМЕР ВНЕ ДОПУСКА',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        );
      return;
    }
    _collect(_i);
    if (_i < widget.items.length - 1) {
      setState(() => _i += 1);
    } else {
      widget.onDone(_mm);
    }
  }

  void _back() {
    if (_i > 0) {
      setState(() => _i -= 1);
    } else {
      widget.onBack();
    }
  }

  // ═══ ГОЛОСОВОЙ ЗАМЕР: логика ═══════════════════════════════════

  /// Микрофон: старт/стоп прослушивания.
  Future<void> _onVoice() async {
    flashScreen(flashOriginOf(context));
    if (_listening) {
      await _voice.stopListening();
    } else {
      setState(() {
        _heard = '';
        _voiceError = null;
      });
      await _voice.startListening();
    }
  }

  /// Пришёл фрагмент распознавания — разбираем.
  void _applyVoice(String text) {
    final res = DimensionParser.parse(text);
    if (res == null) return;
    setState(() => _pending = res);
    if (res is ParsedDimension) _insert(res);
  }

  /// Вставка значения в поле с анимацией подсветки.
  void _insert(ParsedDimension d) {
    final item = widget.items[_i];
    final spec = _specFor(item, d.field);
    if (spec == null) return;
    final c = _ctrl(item, spec.label);
    if (c.text == d.value.toString()) return; // уже такое — не дублируем
    _undo.add(_UndoEntry(item, spec.label, c.text));
    setState(() {
      c.text = d.value.toString();
      _pending = null;
      _heard = '';
      _justInserted = spec.label;
    });
    _pulseTimer?.cancel();
    _pulseTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _justInserted = null);
    });
  }

  /// Найти поле пункта по распознанному имени.
  SizeSpec? _specFor(String item, DimField f) {
    for (final s in _specs(item)) {
      if (s.label.contains(f.label)) return s;
    }
    return null;
  }

  /// Отменить последнюю голосовую вставку.
  void _undoLast() {
    if (_undo.isEmpty) return;
    final e = _undo.removeLast();
    final c = _ctrl(e.item, e.field);
    setState(() {
      c.text = e.value;
      _pending = null;
    });
  }

  /// Показывать ли карточку распознавания.
  bool _voiceVisible() =>
      _listening ||
      _heard.isNotEmpty ||
      _pending != null ||
      _voiceError != null;

  /// Кнопка-микрофон в шапке карточки.
  Widget _micButton() {
    return GestureDetector(
      onTap: _onVoice,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: _listening ? AppColors.goldGradient : null,
          color: _listening ? null : AppColors.gold.withOpacity(0.14),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.gold.withOpacity(0.50)),
        ),
        child: Icon(
          _listening ? Icons.stop_rounded : Icons.mic_rounded,
          size: 20,
          color: _listening ? AppColors.navy900 : AppColors.gold,
        ),
      ),
    );
  }

  /// Карточка распознавания поверх UI.
  Widget _voiceCard() {
    final amb = _pending is ParseAmbiguity ? _pending as ParseAmbiguity : null;
    final dim = _pending is ParsedDimension ? _pending as ParsedDimension : null;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10233A), Color(0xFF0A1420)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.gold.withOpacity(0.45)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.50),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _listening ? Icons.graphic_eq_rounded : Icons.mic_none_rounded,
                size: 16,
                color: AppColors.gold,
              ),
              const SizedBox(width: 8),
              Text(
                _listening
                    ? 'СЛУШАЮ…'
                    : (_voiceError != null ? 'ОШИБКА' : 'РАСПОЗНАНО'),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
          if (_heard.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              _heard,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
          if (_voiceError != null) ...[
            const SizedBox(height: 6),
            Text(
              _voiceError!,
              style: const TextStyle(fontSize: 11, color: Color(0xFFE06A6A)),
            ),
          ],
          if (dim != null) ...[
            const SizedBox(height: 8),
            Text(
              '${dim.field.label} = ${dim.value}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
          if (amb != null) ...[
            const SizedBox(height: 8),
            const Text(
              'УТОЧНИ ПОЛЕ:',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: Color(0xFF7E93AC),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in amb.options)
                  GestureDetector(
                    onTap: () {
                      flashScreen(flashOriginOf(context));
                      _insert(o);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(9),
                        border:
                            Border.all(color: AppColors.gold.withOpacity(0.50)),
                      ),
                      child: Text(
                        '${o.field.label} ${o.value}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.gold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  flashScreen(flashOriginOf(context));
                  _undoLast();
                },
                child: const Text(
                  'ОТМЕНИТЬ ПОСЛЕДНЕЕ',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: Color(0xFF7E93AC),
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() {
                  _pending = null;
                  _heard = '';
                  _voiceError = null;
                }),
                child: const Text(
                  'СКРЫТЬ',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: Color(0xFF7E93AC),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Column(
        children: [
          const Expanded(
            child: Center(
              child: Text(
                'НИЧЕГО НЕ ВЫБРАНО',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: Color(0xFF7E93AC),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Row(
              children: [
                _SizeGhost(
                    'К ДЕРЕВУ', Icons.arrow_back_rounded, widget.onBack),
                const SizedBox(width: 12),
                Expanded(
                  child: _SizeGold('ДАЛЕЕ', Icons.arrow_forward_rounded,
                      () => widget.onDone(const {})),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final item = widget.items[_i];
    final specs = _specs(item);
    final last = _i == widget.items.length - 1;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _progress(),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF152740), Color(0xFF0B1524)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border:
                        Border.all(color: AppColors.gold.withOpacity(0.30)),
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
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: AppColors.goldGradient,
                              borderRadius: BorderRadius.circular(13),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.gold.withOpacity(0.32),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.straighten_rounded,
                                size: 20, color: AppColors.navy900),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                const Text(
                                  'РАЗМЕРЫ · ТАП ПО ЕДИНИЦЕ',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.3,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      _micButton(),
                      const SizedBox(height: 16),
                      for (var k = 0; k < specs.length; k++) ...[
                        if (k > 0) const SizedBox(height: 12),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 450),
                          curve: Curves.easeOut,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: _justInserted == specs[k].label
                                ? AppColors.gold.withOpacity(0.16)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: _SizeField(
                            spec: specs[k],
                            controller: _ctrl(item, specs[k].label),
                            unit: _unitOf(item, specs[k].label),
                            onToggleUnit: () =>
                                _toggleUnit(item, specs[k].label),
                            onChanged: () => setState(() {}),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_voiceVisible()) _voiceCard(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Row(
            children: [
              _SizeGhost(
                _i > 0 ? 'НАЗАД' : 'К ДЕРЕВУ',
                Icons.arrow_back_rounded,
                _back,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SizeGold(
                  last ? 'ГОТОВО' : 'ДАЛЕЕ',
                  last ? Icons.check_rounded : Icons.arrow_forward_rounded,
                  _next,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Полоса прогресса: пункт N из M.
  Widget _progress() {
    final n = widget.items.length;
    return Row(
      children: [
        for (var k = 0; k < n; k++)
          Expanded(
            child: Container(
              height: 3,
              margin: EdgeInsets.only(right: k == n - 1 ? 0 : 6),
              decoration: BoxDecoration(
                color: k <= _i ? AppColors.gold : const Color(0xFF1B2C44),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        const SizedBox(width: 10),
        Text(
          '${_i + 1} / $n',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
            color: AppColors.gold,
          ),
        ),
      ],
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ПОЛЕ РАЗМЕРА: явный выбор ММ/СМ + живой пересчёт + проверка допуска
/// ═══════════════════════════════════════════════════════════════════
class _SizeField extends StatefulWidget {
  const _SizeField({
    required this.spec,
    required this.controller,
    required this.unit,
    required this.onToggleUnit,
    required this.onChanged,
  });

  final SizeSpec spec;
  final TextEditingController controller;

  /// Текущая единица поля: ММ или СМ.
  final String unit;

  /// Переключить единицу (ММ ↔ СМ).
  final VoidCallback onToggleUnit;

  final VoidCallback onChanged;

  @override
  State<_SizeField> createState() => _SizeFieldState();
}

class _SizeFieldState extends State<_SizeField> {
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
    final raw = widget.controller.text;
    final mm = mmFrom(raw, widget.unit);
    final err = sizeError(mm, widget.spec);
    final bad = err != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.spec.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: bad
                      ? const Color(0xFFE06A6A)
                      : _focused
                          ? AppColors.gold
                          : const Color(0xFF7E93AC),
                ),
              ),
            ),
            // Переключатель единицы: тап меняет ММ ↔ СМ.
            GestureDetector(
              onTap: () {
                flashScreen(flashOriginOf(context));
                widget.onToggleUnit();
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: AppColors.gold.withOpacity(0.40)),
                ),
                child: Row(
                  children: [
                    Text(
                      widget.unit,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.swap_horiz_rounded,
                        size: 11, color: AppColors.gold),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: const Color(0xFF0A1220),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: bad
                  ? const Color(0xFFE06A6A).withOpacity(0.85)
                  : _focused
                      ? AppColors.gold.withOpacity(0.75)
                      : const Color(0xFF1B2C44),
            ),
            boxShadow: bad
                ? [
                    BoxShadow(
                      color: const Color(0xFFE06A6A).withOpacity(0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : _focused
                    ? [
                        BoxShadow(
                          color: AppColors.gold.withOpacity(0.16),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _fn,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            cursorColor: AppColors.gold,
            cursorWidth: 1.6,
            onChanged: (_) {
              setState(() {});
              widget.onChanged();
            },
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            decoration: InputDecoration(
              // Гасим глобальную заливку темы — фон даёт контейнер.
              filled: false,
              fillColor: Colors.transparent,
              hintText: widget.spec.hint,
              hintStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF7E93AC),
              ),
              suffixText: mm == null ? null : '$mm мм',
              suffixStyle: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: bad ? const Color(0xFFE06A6A) : AppColors.gold,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
            ),
          ),
        ),
        if (bad) ...[
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 12, color: Color(0xFFE06A6A)),
              const SizedBox(width: 5),
              Text(
                err!,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: Color(0xFFE06A6A),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// ═══════════════════════════════════════════════════════════════════
///  ЗОЛОТАЯ КНОПКА
/// ═══════════════════════════════════════════════════════════════════
class _SizeGold extends StatefulWidget {
  const _SizeGold(this.text, this.icon, this.onTap);
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_SizeGold> createState() => _SizeGoldState();
}

class _SizeGoldState extends State<_SizeGold> {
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
///  ПРОЗРАЧНАЯ КНОПКА «НАЗАД»
/// ═══════════════════════════════════════════════════════════════════
class _SizeGhost extends StatefulWidget {
  const _SizeGhost(this.text, this.icon, this.onTap);
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  State<_SizeGhost> createState() => _SizeGhostState();
}

class _SizeGhostState extends State<_SizeGhost> {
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
