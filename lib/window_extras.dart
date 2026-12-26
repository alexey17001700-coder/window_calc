import 'package:flutter/material.dart';

import 'theme.dart';

/// ═══════════════════════════════════════════════════════════════════
///  БЛОК ДОПОВ ПОД ЧЕРТЕЖОМ (визуальный замер)  ·  v3.4.160
///  Показывает ВЫБРАННЫЕ пункты комплектации и даёт ввести их размеры.
///  Значения по умолчанию считаются от габаритов изделия, но замерщик
///  может их скорректировать вручную.
/// ═══════════════════════════════════════════════════════════════════

/// Популярные RAL для отливов.
const List<String> kRalPopular = [
  'RAL 9016 БЕЛЫЙ',
  'RAL 9010',
  'RAL 9003',
  'RAL 9005 ЧЁРНЫЙ',
  'RAL 7016 АНТРАЦИТ',
  'RAL 7021',
  'RAL 7015',
  'RAL 8017 КОРИЧНЕВЫЙ',
  'RAL 8014',
  'RAL 8019',
  'RAL 7011',
  'RAL 7035',
  'RAL 7004',
  'RAL 6005',
  'RAL 6021',
  'RAL 5005',
  'RAL 5010',
  'RAL 3005',
  'RAL 2004',
  'RAL 1015',
];

/// Базовые цвета отлива (без RAL).
const List<String> kBaseColors = ['БЕЛЫЙ', 'КОРИЧНЕВЫЙ', 'СЕРЫЙ'];

/// Расширения ПСУЛ: подпись → метраж рулона (м).
const Map<String, int> kPsulRollM = {'15×30': 6, '10×20': 6};

/// Ширина абриса (мм) — варианты выбора.
const List<int> kAbrisWidths = [100, 150, 200];

/// Ширина нащельника (мм) — варианты выбора (на каждую сторону своя).
const List<int> kNashWidths = [30, 40, 50, 60, 70, 80];

/// Типы нащельника — мягкий пластиковый или металлический.
const List<String> kNashTypes = ['МЯГКИЙ ПЛАСТИКОВЫЙ', 'МЕТАЛЛИЧЕСКИЙ'];

/// Стороны нащельника (низ не считается).
const List<String> kNashSides = ['ВЕРХ', 'ЛЕВО', 'ПРАВО'];

/// Варианты метража бухты абриса, м (по умолчанию первый).
const List<int> kAbrisRollMs = [21, 24];

/// Метраж рулона абриса по умолчанию, м.
const int kAbrisRollM = 21;

/// Варианты метража бухты ПСУЛ, м (по умолчанию первый).
const List<int> kPsulRollMs = [6, 7];

/// Вид допа по названию пункта комплектации (null — доп без блока).
String? extraKindOf(String part) {
  final p = part.toUpperCase();
  if (p.contains('ОТЛИВ')) return 'ОТЛИВ';
  if (p.contains('ПОДОКОННИК')) return 'ПОДОКОННИК';
  if (p.contains('АБРИС')) return 'АБРИС';
  if (p.contains('ПСУЛ')) return 'ПСУЛ';
  if (p.contains('ОТКОС')) return 'ОТКОСЫ';
  if (p.contains('НАЩЕЛЬНИК')) return 'НАЩЕЛЬНИК';
  return null;
}

/// Блок допов под чертежом. Пусто — если выбранных допов нет.
class ExtrasBlock extends StatefulWidget {
  const ExtrasBlock({
    super.key,
    required this.parts,
    required this.widthMm,
    this.winWidthMm = 0,
    required this.heightMm,
    required this.initial,
    required this.onChanged,
    this.onMeta,
    this.onRolls,
    this.onRollLen,
    this.houseType = '',
  });

  /// Выбранная комплектация (например ['С ОТЛИВОМ', 'ПСУЛ']).
  final List<String> parts;

  /// Габариты изделия (ММ) — для расчёта значений по умолчанию.
  final int widthMm;

  /// Ширина ОКОННОЙ части (ММ) — только у балконного блока.
  /// Отлив ставится под окно, а не под всю ширину блока, поэтому его
  /// длина считается от этого размера. 0 — обычное изделие.
  final int winWidthMm;

  final int heightMm;

  /// База для длины отлива: у балконного блока — ширина окна,
  /// у остальных изделий — общая ширина.
  int get _baseW => winWidthMm > 0 ? winWidthMm : widthMm;

  /// Уже введённые размеры (ММ) — чтобы не терять при возврате.
  final Map<String, Map<String, int>> initial;

  /// Отдаёт размеры допов наверх (в замерный лист).
  final ValueChanged<Map<String, Map<String, int>>> onChanged;

  /// Отдаёт ДОПОЛНИТЕЛЬНЫЕ данные допов (цвет/RAL, класс, расширение,
  /// ширина абриса, рулоны, метры) — для замерного листа и истории.
  final ValueChanged<Map<String, Map<String, String>>>? onMeta;

  /// Отдаёт число РУЛОНОВ по допам (ПСУЛ, АБРИС) — для сметы (цена за рулон).
  final ValueChanged<Map<String, int>>? onRolls;

  /// Отдаёт МЕТРАЖ выбранной бухты по допам (ПСУЛ 6/7 м, АБРИС 21/24 м) —
  /// чтобы смета считала рулоны по выбранной бухте.
  final ValueChanged<Map<String, int>>? onRollLen;

  /// Тип дома из дерева работ (КИРПИЧКА / ПАНЕЛЬКА / ...).
  /// Задаёт глубину подоконника по умолчанию: КИРПИЧКА — 550, ПАНЕЛЬКА — 350.
  final String houseType;

  @override
  State<ExtrasBlock> createState() => _ExtrasBlockState();
}

class _ExtrasBlockState extends State<ExtrasBlock> {
  final Map<String, TextEditingController> _c = {};
  final Map<String, String> _color = {};
  final Map<String, String> _psul = {};
  final Map<String, String> _podClass = {};
  final Map<String, int> _abrisW = {};
  final Map<String, int> _abrisRoll = {};
  final Map<String, int> _psulRoll = {};
  final Map<String, String> _nashType = {};
  final Map<String, int> _nashW = {};

  @override
  void initState() {
    super.initState();
    _sync();
    // Дефолтные размеры должны уходить наверх сразу, иначе в Замерном листе
    // будет «РАЗМЕРЫ НЕ ЗАПОЛНЕНЫ», хотя поля уже заполнены авто-значениями.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _report();
    });
  }

  @override
  void didUpdateWidget(covariant ExtrasBlock old) {
    super.didUpdateWidget(old);
    if (!_sameParts(old.parts, widget.parts)) _sync();
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _sameParts(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  List<String> _fieldsOf(String kind) {
    switch (kind) {
      case 'ОТЛИВ':
        if (_isBalcony) {
          return const [
            'ДЛИНА ОКНО',
            'ГЛУБИНА ОКНО',
            'ДЛИНА ДВЕРЬ',
            'ГЛУБИНА ДВЕРЬ',
          ];
        }
        return const ['ГЛУБИНА', 'ДЛИНА', 'КОЛ-ВО'];
      case 'ПОДОКОННИК':
        if (_isBalcony) {
          return const [
            'ДЛИНА ОКНО',
            'ГЛУБИНА ОКНО',
            'ДЛИНА ДВЕРЬ',
            'ГЛУБИНА ДВЕРЬ',
          ];
        }
        return const ['ГЛУБИНА', 'ДЛИНА', 'КОЛ-ВО'];
      case 'АБРИС':
        return const ['ДЛИНА'];
      case 'ОТКОСЫ':
        return const ['ВЕРХНИЙ', 'БОКОВЫЕ'];
      case 'НАЩЕЛЬНИК':
        return const ['ДЛИНА'];
      case 'ПСУЛ':
        return const [];
    }
    return const [];
  }

  /// Балконный блок: ширина оконной части передана (>0).
  bool get _isBalcony => widget.winWidthMm > 0;

  /// Глубина подоконника по типу дома:
  /// КИРПИЧКА — 550 мм, ПАНЕЛЬКА — 350 мм, остальные — 500 мм.
  /// Правится вручную в поле ГЛУБИНА.
  int _sillDepthMm() {
    final h = widget.houseType.toUpperCase();
    if (h.contains('КИРПИЧ')) return 550;
    if (h.contains('ПАНЕЛЬ')) return 350;
    return 500;
  }

  /// Ширина дверной части балконного блока (общая − оконная).
  int get _doorW {
    final d = widget.widthMm - widget.winWidthMm;
    return d > 0 ? d : widget.widthMm;
  }

  int _defaultOf(String kind, String field) {
    switch (kind) {
      case 'ОТЛИВ':
        // ББ: два НАРУЖНЫХ отлива — на окно и на дверь, каждый свой размер.
        if (_isBalcony) {
          if (field == 'ДЛИНА ОКНО') return widget._baseW + 200;
          if (field == 'ДЛИНА ДВЕРЬ') return _doorW + 200;
          if (field == 'ГЛУБИНА ОКНО') return 300;
          if (field == 'ГЛУБИНА ДВЕРЬ') return 300;
          return 0;
        }
        if (field == 'ГЛУБИНА') return 200;
        if (field == 'КОЛ-ВО') return 1;
        // Простое окно: один отлив на оконную часть. Правится вручную.
        return widget._baseW + 200;
      case 'ПОДОКОННИК':
        // ББ: два ВНУТРЕННИХ подоконника — на окно и на дверь, каждый свой.
        if (_isBalcony) {
          if (field == 'ДЛИНА ОКНО') return widget._baseW + 200;
          if (field == 'ДЛИНА ДВЕРЬ') return _doorW + 200;
          if (field == 'ГЛУБИНА ОКНО') return _sillDepthMm();
          if (field == 'ГЛУБИНА ДВЕРЬ') return _sillDepthMm();
          return 0;
        }
        if (field == 'ГЛУБИНА') return _sillDepthMm();
        if (field == 'КОЛ-ВО') return 1;
        return widget._baseW + 200;
      case 'АБРИС':
        return widget.widthMm + 2 * widget.heightMm;
      case 'ОТКОСЫ':
        // ВЕРХНИЙ откос = ширина + 200; БОКОВЫЕ = высота + 200
        // (один размер на оба бока — они одинаковые).
        return field == 'ВЕРХНИЙ'
            ? widget.widthMm + 200
            : widget.heightMm + 200;
      case 'НАЩЕЛЬНИК':
        // Общая длина: верх + левая + правая (низ не считается).
        return widget.widthMm + 2 * widget.heightMm;
      case 'ПСУЛ':
        return 1;
    }
    return 0;
  }

  void _sync() {
    for (final part in widget.parts) {
      final k = extraKindOf(part);
      if (k == null) continue;
      _color.putIfAbsent(k, () => kBaseColors.first);
      _psul.putIfAbsent(k, () => kPsulRollM.keys.first);
      _podClass.putIfAbsent(k, () => 'БЮДЖЕТ');
      _abrisW.putIfAbsent(k, () => kAbrisWidths.first);
      _abrisRoll.putIfAbsent(k, () => kAbrisRollMs.first);
      _psulRoll.putIfAbsent(k, () => kPsulRollMs.first);
      if (k == 'НАЩЕЛЬНИК') {
        _nashType.putIfAbsent(k, () => kNashTypes.first);
        for (final s in kNashSides) {
          _nashW.putIfAbsent('$k|$s', () => kNashWidths.first);
        }
      }
      for (final f in _fieldsOf(k)) {
        final key = '$k|$f';
        if (_c.containsKey(key)) continue;
        final init = widget.initial[part]?[f];
        final val = (init != null && init > 0) ? init : _defaultOf(k, f);
        _c[key] = TextEditingController(text: val > 0 ? '$val' : '');
      }
    }
  }

  void _report() {
    final out = <String, Map<String, int>>{};
    for (final part in widget.parts) {
      final k = extraKindOf(part);
      if (k == null) continue;
      final m = <String, int>{};
      for (final f in _fieldsOf(k)) {
        final v = int.tryParse(_c['$k|$f']?.text.trim() ?? '');
        if (v != null && v > 0) m[f] = v;
      }
      if (k == 'ПСУЛ') m['РУЛОНОВ'] = _psulRolls();
      // Ключ — НАЗВАНИЕ пункта комплектации (напр. 'С ПОДОКОННИКОМ'),
      // а не вид допа: замерный лист ищет размеры по названию пункта.
      if (m.isNotEmpty) out[part] = m;
    }
    widget.onChanged(out);
    _reportMeta();
    _reportRolls();
    _reportRollLen();
  }

  /// Число рулонов по допам: ПСУЛ (шт рулонов) и АБРИС (расчёт из длины).
  void _reportRolls() {
    final cb = widget.onRolls;
    if (cb == null) return;
    final out = <String, int>{};
    for (final part in widget.parts) {
      final k = extraKindOf(part);
      if (k == null) continue;
      if (k == 'ПСУЛ') {
        final r = _psulRolls();
        if (r > 0) out['ПСУЛ'] = r;
      } else if (k == 'АБРИС') {
        final r = _abrisRolls();
        if (r > 0) out['АБРИС'] = r;
      }
    }
    cb(out);
  }

  /// Метраж выбранной бухты по допам: ПСУЛ (6/7 м), АБРИС (21/24 м).
  void _reportRollLen() {
    final cb = widget.onRollLen;
    if (cb == null) return;
    final out = <String, int>{};
    for (final part in widget.parts) {
      final k = extraKindOf(part);
      if (k == null) continue;
      if (k == 'ПСУЛ') out['ПСУЛ'] = _psulRollLen();
      if (k == 'АБРИС') out['АБРИС'] = _abrisRollLen();
    }
    cb(out);
  }

  /// Дополнительные данные допа: цвет/RAL, класс, расширение, ширина,
  /// рулоны, метры. Уходит в замерный лист и историю.
  Map<String, String> _metaOf(String kind) {
    final m = <String, String>{};
    switch (kind) {
      case 'ОТЛИВ':
        m['ЦВЕТ'] = _color[kind] ?? kBaseColors.first;
        break;
      case 'ПОДОКОННИК':
        m['КЛАСС'] = _podClass[kind] ?? 'БЮДЖЕТ';
        break;
      case 'АБРИС':
        m['ШИРИНА'] = '${_abrisW[kind] ?? kAbrisWidths.first} мм';
        m['БУХТА'] = '${_abrisRollLen()} м';
        m['РУЛОНОВ'] = '${_abrisRolls()} шт';
        break;
      case 'ПСУЛ':
        m['РАСШИРЕНИЕ'] = _psul[kind] ?? kPsulRollM.keys.first;
        m['БУХТА'] = '${_psulRollLen()} м';
        m['РУЛОНОВ'] = '${_psulRolls()} шт';
        m['МЕТРОВ'] = '${_psulMeters()} м';
        break;
      case 'НАЩЕЛЬНИК':
        m['ТИП'] = _nashType[kind] ?? kNashTypes.first;
        for (final s in kNashSides) {
          m['ШИРИНА $s'] = '${_nashW['$kind|$s'] ?? kNashWidths.first} мм';
        }
        break;
    }
    return m;
  }

  void _reportMeta() {
    final cb = widget.onMeta;
    if (cb == null) return;
    final out = <String, Map<String, String>>{};
    for (final part in widget.parts) {
      final k = extraKindOf(part);
      if (k == null) continue;
      final m = _metaOf(k);
      // Ключ — название пункта (как в замерном листе и истории).
      if (m.isNotEmpty) out[part] = m;
    }
    cb(out);
  }

  /// Изменить состояние и сразу отдать данные наверх.
  void _touch(VoidCallback fn) {
    setState(fn);
    _report();
  }

  int _intOf(String key) => int.tryParse(_c[key]?.text.trim() ?? '') ?? 0;

  /// Метраж бухты абриса (м) — выбранный или по умолчанию.
  int _abrisRollLen() => _abrisRoll['АБРИС'] ?? kAbrisRollMs.first;

  /// Метраж бухты ПСУЛ (м) — выбранный или по умолчанию.
  int _psulRollLen() => _psulRoll['ПСУЛ'] ?? kPsulRollMs.first;

  /// Рулоны абриса: длина (м) / бухта, округление ВВЕРХ.
  int _abrisRolls() {
    final len = _intOf('АБРИС|ДЛИНА');
    if (len <= 0) return 0;
    final meters = len / 1000.0;
    final rolls = (meters / _abrisRollLen()).ceil();
    return rolls < 1 ? 1 : rolls;
  }

  /// Рулоны ПСУЛ: 3 стороны (ширина + высота × 2) / бухта, округление ВВЕРХ.
  int _psulRolls() {
    final meters = (widget.widthMm / 1000.0) + 2 * (widget.heightMm / 1000.0);
    final rolls = (meters / _psulRollLen()).ceil();
    return rolls < 1 ? 1 : rolls;
  }

  /// Метры ПСУЛ: рулоны × метраж бухты.
  int _psulMeters() => _psulRolls() * _psulRollLen();

  Color _swatch(String name) {
    switch (name) {
      case 'БЕЛЫЙ':
        return Colors.white;
      case 'КОРИЧНЕВЫЙ':
        return const Color(0xFF6B4A2B);
      case 'СЕРЫЙ':
        return const Color(0xFF8A8F94);
    }
    return AppColors.gold;
  }

  IconData _iconOf(String kind) {
    switch (kind) {
      case 'ОТЛИВ':
        return Icons.water_drop_rounded;
      case 'ПОДОКОННИК':
        return Icons.table_bar_rounded;
      case 'АБРИС':
        return Icons.crop_square_rounded;
      case 'ОТКОСЫ':
        return Icons.architecture_rounded;
      case 'ПСУЛ':
        return Icons.linear_scale_rounded;
      case 'НАЩЕЛЬНИК':
        return Icons.view_week_rounded;
    }
    return Icons.build_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final kinds = <String>[];
    for (final p in widget.parts) {
      final k = extraKindOf(p);
      if (k != null && !kinds.contains(k)) kinds.add(k);
    }
    if (kinds.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        for (final k in kinds) ...[
          _card(k),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _card(String kind) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1626),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withOpacity(0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_iconOf(kind), size: 15, color: AppColors.gold),
              const SizedBox(width: 8),
              Text(
                kind,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              if (kind == 'АБРИС')
                Text(
                  'РУЛОНОВ: ${_abrisRolls()}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.goldLight,
                  ),
                ),
              if (kind == 'ПСУЛ')
                Text(
                  '= ${_psulMeters()} М',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.goldLight,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ..._bodyOf(kind),
        ],
      ),
    );
  }

  List<Widget> _bodyOf(String kind) {
    switch (kind) {
      case 'ОТЛИВ':
        if (_isBalcony) {
          return [
            _partHeader('НАРУЖНЫЙ · ОКНО'),
            const SizedBox(height: 6),
            _lenDepthRow('ОТЛИВ', 'ОКНО'),
            const SizedBox(height: 10),
            _partHeader('НАРУЖНЫЙ · ДВЕРЬ'),
            const SizedBox(height: 6),
            _lenDepthRow('ОТЛИВ', 'ДВЕРЬ'),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('ЦВЕТ',
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: Color(0xFF7E93AC))),
                const SizedBox(width: 10),
                _colorChip('ОТЛИВ'),
              ],
            ),
          ];
        }
        return [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _numField('ОТЛИВ|ГЛУБИНА', 'ГЛУБИНА'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Text('×',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF7E93AC))),
              ),
              _numField('ОТЛИВ|ДЛИНА', 'ДЛИНА'),
              const Padding(
                padding: EdgeInsets.only(left: 8, bottom: 10),
                child: Text('ММ',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF7E93AC))),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _numField('ОТЛИВ|КОЛ-ВО', 'КОЛ-ВО, ШТ'),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('ЦВЕТ',
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: Color(0xFF7E93AC))),
              const SizedBox(width: 10),
              _colorChip('ОТЛИВ'),
            ],
          ),
        ];
      case 'ПОДОКОННИК':
        if (_isBalcony) {
          return [
            _partHeader('ВНУТРЕННИЙ · ОКНО'),
            const SizedBox(height: 6),
            _lenDepthRow('ПОДОКОННИК', 'ОКНО'),
            const SizedBox(height: 10),
            _partHeader('ВНУТРЕННИЙ · ДВЕРЬ'),
            const SizedBox(height: 6),
            _lenDepthRow('ПОДОКОННИК', 'ДВЕРЬ'),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final c in const ['БЮДЖЕТ', 'ДОРОГОЙ']) ...[
                  _chip(c, (_podClass['ПОДОКОННИК'] ?? 'БЮДЖЕТ') == c,
                      () => _touch(() => _podClass['ПОДОКОННИК'] = c)),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ];
        }
        return [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _numField('ПОДОКОННИК|ГЛУБИНА', 'ГЛУБИНА'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Text('×',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF7E93AC))),
              ),
              _numField('ПОДОКОННИК|ДЛИНА', 'ДЛИНА'),
              const Padding(
                padding: EdgeInsets.only(left: 8, bottom: 10),
                child: Text('ММ',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF7E93AC))),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _numField('ПОДОКОННИК|КОЛ-ВО', 'КОЛ-ВО, ШТ'),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final c in const ['БЮДЖЕТ', 'ДОРОГОЙ']) ...[
                _chip(c, (_podClass['ПОДОКОННИК'] ?? 'БЮДЖЕТ') == c,
                    () => _touch(() => _podClass['ПОДОКОННИК'] = c)),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ];
      case 'АБРИС':
        return [
          Row(
            children: [
              const Text('ШИРИНА',
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: Color(0xFF7E93AC))),
              const SizedBox(width: 8),
              for (final w in kAbrisWidths) ...[
                _chip('$w', (_abrisW['АБРИС'] ?? kAbrisWidths.first) == w,
                    () => _touch(() => _abrisW['АБРИС'] = w)),
                const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _numField('АБРИС|ДЛИНА', 'ДЛИНА'),
              const Padding(
                padding: EdgeInsets.only(left: 8, bottom: 10),
                child: Text('ММ',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF7E93AC))),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('БУХТА',
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: Color(0xFF7E93AC))),
              const SizedBox(width: 8),
              for (final m in kAbrisRollMs) ...[
                _chip('$m м', _abrisRollLen() == m,
                    () => _touch(() => _abrisRoll['АБРИС'] = m)),
                const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text('РУЛОНОВ: ${_abrisRolls()} шт',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.gold)),
        ];
      case 'НАЩЕЛЬНИК':
        return [
          const Text('ТИП',
              style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: Color(0xFF7E93AC))),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in kNashTypes)
                _chip(t, (_nashType['НАЩЕЛЬНИК'] ?? kNashTypes.first) == t,
                    () => _touch(() => _nashType['НАЩЕЛЬНИК'] = t)),
            ],
          ),
          const SizedBox(height: 10),
          const Text('ШИРИНА ПО СТОРОНАМ, ММ',
              style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: Color(0xFF7E93AC))),
          const SizedBox(height: 6),
          for (final s in kNashSides) ...[
            Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text(s,
                      style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: Color(0xFF7E93AC))),
                ),
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final w in kNashWidths)
                        _chip(
                            '$w',
                            (_nashW['НАЩЕЛЬНИК|$s'] ?? kNashWidths.first) == w,
                            () => _touch(() => _nashW['НАЩЕЛЬНИК|$s'] = w)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _numField('НАЩЕЛЬНИК|ДЛИНА', 'ДЛИНА'),
              const Padding(
                padding: EdgeInsets.only(left: 8, bottom: 10),
                child: Text('ММ',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF7E93AC))),
              ),
            ],
          ),
        ];
      case 'ОТКОСЫ':
        return [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _numField('ОТКОСЫ|ВЕРХНИЙ', 'ВЕРХНИЙ'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Text('×',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF7E93AC))),
              ),
              _numField('ОТКОСЫ|БОКОВЫЕ', 'БОКОВЫЕ'),
              const Padding(
                padding: EdgeInsets.only(left: 8, bottom: 10),
                child: Text('ММ',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF7E93AC))),
              ),
            ],
          ),
        ];
      case 'ПСУЛ':
        return [
          Row(
            children: [
              for (final e in kPsulRollM.keys) ...[
                _chip(e, (_psul['ПСУЛ'] ?? kPsulRollM.keys.first) == e,
                    () => _touch(() => _psul['ПСУЛ'] = e)),
                const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('БУХТА',
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: Color(0xFF7E93AC))),
              const SizedBox(width: 8),
              for (final m in kPsulRollMs) ...[
                _chip('$m м', _psulRollLen() == m,
                    () => _touch(() => _psulRoll['ПСУЛ'] = m)),
                const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text('РУЛОНОВ: ${_psulRolls()} шт · ${_psulMeters()} м',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.gold)),
        ];
    }
    return const [];
  }

  /// Заголовок части допа (для балконного блока: ОКНО / ДВЕРЬ).
  Widget _partHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: AppColors.goldLight,
      ),
    );
  }

  /// Строка «ДЛИНА × ГЛУБИНА, ММ» для одной части балконного блока.
  Widget _lenDepthRow(String kind, String part) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _numField('$kind|ДЛИНА $part', 'ДЛИНА'),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text('×',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF7E93AC))),
        ),
        _numField('$kind|ГЛУБИНА $part', 'ГЛУБИНА'),
        const Padding(
          padding: EdgeInsets.only(left: 8, bottom: 10),
          child: Text('ММ',
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF7E93AC))),
        ),
      ],
    );
  }

  Widget _numField(String key, String label) {
    final c = _c[key]!;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: Color(0xFF7E93AC),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0A1220),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.gold.withOpacity(0.35)),
            ),
            child: Center(
              child: TextField(
                controller: c,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (_) => setState(_report),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.gold.withOpacity(0.18) : const Color(0xFF0A1220),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.gold : AppColors.gold.withOpacity(0.30),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
            color: active ? AppColors.goldLight : const Color(0xFFB9C6D6),
          ),
        ),
      ),
    );
  }

  Widget _colorChip(String kind) {
    final cur = _color[kind] ?? kBaseColors.first;
    return GestureDetector(
      onTap: () => _pickColor(kind),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFF0A1220),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.gold.withOpacity(0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: _swatch(cur),
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: Colors.white24),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              cur,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.expand_more_rounded, size: 16, color: AppColors.gold),
          ],
        ),
      ),
    );
  }

  Future<void> _pickColor(String kind) async {
    final res = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF0E1626),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            const Text(
              'ЦВЕТ ОТЛИВА',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.4,
                color: AppColors.gold,
              ),
            ),
            const SizedBox(height: 10),
            for (final c in kBaseColors)
              ListTile(
                leading: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: _swatch(c),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: Colors.white24),
                  ),
                ),
                title: Text(
                  c,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                onTap: () => Navigator.pop(ctx, c),
              ),
            ListTile(
              leading: const Icon(Icons.palette_rounded, color: AppColors.gold),
              title: const Text(
                'RAL',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.gold,
                ),
              ),
              onTap: () => Navigator.pop(ctx, '__RAL__'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted || res == null) return;
    if (res == '__RAL__') {
      final ral = await _pickRal();
      if (!mounted || ral == null) return;
      _touch(() => _color[kind] = ral);
    } else {
      _touch(() => _color[kind] = res);
    }
  }

  Future<String?> _pickRal() {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF0E1626),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            const Text(
              'ПОПУЛЯРНЫЕ RAL',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.4,
                color: AppColors.gold,
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: kRalPopular.length,
                itemBuilder: (c, i) => ListTile(
                  dense: true,
                  title: Text(
                    kRalPopular[i],
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  onTap: () => Navigator.pop(ctx, kRalPopular[i]),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
