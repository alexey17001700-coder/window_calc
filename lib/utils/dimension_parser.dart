/// ═══════════════════════════════════════════════════════════════════
///  РАЗБОР ГОЛОСОВОГО ЗАМЕРА  ·  v3.4.153
///  ЧИСТЫЙ DART: ни одного Flutter-импорта — тестируется без движка.
///
///  Пример: «замер ширина один триста» → ШИРИНА = 1300
///  Слово-триггер «замер» ОБЯЗАТЕЛЬНО — без него числа игнорируются.
/// ═══════════════════════════════════════════════════════════════════

/// Поле размера, распознанное из речи.
enum DimField {
  width('ШИРИНА'),
  height('ВЫСОТА'),
  depth('ГЛУБИНА'),
  slope('ОТКОС'),
  sill('ПОДОКОННИК'),
  offset('ВЫНОС'),
  radius('РАДИУС');

  const DimField(this.label);

  /// Подпись поля — совпадает с подписями в measure_sizes.dart.
  final String label;
}

/// Успешный разбор: поле + значение.
class ParsedDimension {
  const ParsedDimension(this.field, this.value);

  final DimField field;
  final int value;

  @override
  String toString() => '${field.label} = $value';

  @override
  bool operator ==(Object other) =>
      other is ParsedDimension && other.field == field && other.value == value;

  @override
  int get hashCode => Object.hash(field, value);
}

/// Неоднозначность: услышано несколько полей — замерщик выбирает вариант.
class ParseAmbiguity {
  const ParseAmbiguity(this.options, this.raw);

  final List<ParsedDimension> options;
  final String raw;

  @override
  String toString() => 'AMBIGUOUS($raw): ${options.join(', ')}';
}

/// Разборщик голосовой фразы замерщика.
class DimensionParser {
  DimensionParser._();

  /// Слово-триггер: числа принимаются ТОЛЬКО после него.
  static const String trigger = 'замер';

  /// Ключевые слова полей (сравнение по началу слова).
  static const Map<String, DimField> _fieldWords = {
    'ширин': DimField.width,
    'высот': DimField.height,
    'глубин': DimField.depth,
    'откос': DimField.slope,
    'подоконник': DimField.sill,
    'вынос': DimField.offset,
    'радиус': DimField.radius,
  };

  /// Числа словами.
  static const Map<String, int> _wordNumbers = {
    'ноль': 0,
    'один': 1,
    'одна': 1,
    'два': 2,
    'две': 2,
    'три': 3,
    'четыре': 4,
    'пять': 5,
    'шесть': 6,
    'семь': 7,
    'восемь': 8,
    'девять': 9,
    'десять': 10,
    'одиннадцать': 11,
    'двенадцать': 12,
    'тринадцать': 13,
    'четырнадцать': 14,
    'пятнадцать': 15,
    'шестнадцать': 16,
    'семнадцать': 17,
    'восемнадцать': 18,
    'девятнадцать': 19,
    'двадцать': 20,
    'тридцать': 30,
    'сорок': 40,
    'пятьдесят': 50,
    'шестьдесят': 60,
    'семьдесят': 70,
    'восемьдесят': 80,
    'девяносто': 90,
    'сто': 100,
    'двести': 200,
    'триста': 300,
    'четыреста': 400,
    'пятьсот': 500,
    'шестьсот': 600,
    'семьсот': 700,
    'восемьсот': 800,
    'девятьсот': 900,
    'тысяча': 1000,
  };

  /// Слова-множители и добавки.
  static const Set<String> _meterWords = {'метр', 'метра', 'метров', 'м'};
  static const Set<String> _halfWords = {'половина', 'половиной', 'половину'};

  /// Главный вход.
  /// Возвращает [ParsedDimension], [ParseAmbiguity] или null.
  static Object? parse(String text) {
    final tokens = _tokenize(text);
    if (tokens.isEmpty) return null;

    // 1. Триггер обязателен.
    final trigIdx = tokens.indexWhere((t) => t.startsWith(trigger));
    if (trigIdx < 0) return null;

    // 2. Собираем названные поля (в любом месте фразы).
    final fields = <DimField>[];
    for (final t in tokens) {
      for (final e in _fieldWords.entries) {
        if (t.startsWith(e.key)) {
          if (!fields.contains(e.value)) fields.add(e.value);
          break;
        }
      }
    }

    // 3. Число — только ПОСЛЕ триггера.
    final value = _readNumber(tokens.sublist(trigIdx + 1));
    if (value == null) return null;

    // 4. Одно поле — прямой результат.
    if (fields.length == 1) return ParsedDimension(fields.first, value);

    // 5. Несколько полей — неоднозначность, замерщик выбирает.
    if (fields.length > 1) {
      return ParseAmbiguity(
        [for (final f in fields) ParsedDimension(f, value)],
        text,
      );
    }

    // 6. Поле не названо — разбирать нечего.
    return null;
  }

  /// Прочитать число из цифр и слов. null — числа нет.
  static int? _readNumber(List<String> tokens) {
    final chunks = <int>[];
    int? pending;
    var meter = false;
    var half = false;

    for (final t in tokens) {
      if (_meterWords.contains(t)) {
        meter = true;
        continue;
      }
      if (_halfWords.contains(t)) {
        half = true;
        continue;
      }

      final n = int.tryParse(t) ?? _wordNumbers[t];
      if (n == null) continue;

      if (pending == null) {
        pending = n;
      } else if (pending >= 1000 && n < 1000) {
        pending = pending + n; // тысяча триста → 1300
      } else if (pending >= 100 && n < 100) {
        pending = pending + n; // сто пятьдесят → 150
      } else if (pending >= 20 && pending <= 90 && n < 10) {
        pending = pending + n; // двадцать пять → 25
      } else {
        chunks.add(pending);
        pending = n;
      }
    }
    if (pending != null) chunks.add(pending);
    if (chunks.isEmpty) return null;

    // Склейка разрядов: [1, 300] → 1300, [1, 25] → 125.
    var value = double.parse(chunks.map((c) => c.toString()).join());

    if (meter) value *= 100; // «метр» → ×100
    if (half) value += 0.5; // «с половиной» → +0.5

    return value.round();
  }

  /// Разбить фразу на слова: строчные буквы и цифры.
  static List<String> _tokenize(String text) {
    final lower = text.toLowerCase().replaceAll('ё', 'е');
    return lower
        .split(RegExp(r'[^а-яa-z0-9]+'))
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
