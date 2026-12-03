/// Юнит-тесты разборщика голосового замера.
/// Чистый Dart — Flutter-движок не нужен.
import 'package:flutter_test/flutter_test.dart';
import 'package:window_calc/utils/dimension_parser.dart';

/// Хелпер: успешный разбор.
ParsedDimension ok(String text) {
  final r = DimensionParser.parse(text);
  expect(r, isA<ParsedDimension>(), reason: 'ожидался ParsedDimension: "$text"');
  return r as ParsedDimension;
}

void main() {
  group('1. Числа цифрами', () {
    test('ширина цифрами', () {
      expect(ok('замер ширина 1300'),
          const ParsedDimension(DimField.width, 1300));
    });
    test('высота цифрами', () {
      expect(ok('замер высота 1400'),
          const ParsedDimension(DimField.height, 1400));
    });
    test('глубина цифрами', () {
      expect(ok('замер глубина 300'),
          const ParsedDimension(DimField.depth, 300));
    });
    test('откос цифрами', () {
      expect(ok('замер откос 150'),
          const ParsedDimension(DimField.slope, 150));
    });
    test('подоконник цифрами', () {
      expect(ok('замер подоконник 1400'),
          const ParsedDimension(DimField.sill, 1400));
    });
    test('вынос отлива цифрами', () {
      expect(ok('замер вынос 180'),
          const ParsedDimension(DimField.offset, 180));
    });
    test('радиус цифрами', () {
      expect(ok('замер радиус 600'),
          const ParsedDimension(DimField.radius, 600));
    });
  });

  group('2. Числа словами', () {
    test('один триста → 1300', () {
      expect(ok('замер ширина один триста'),
          const ParsedDimension(DimField.width, 1300));
    });
    test('один двадцать пять → 125', () {
      expect(ok('замер ширина один двадцать пять'),
          const ParsedDimension(DimField.width, 125));
    });
    test('два пятьдесят → 250', () {
      expect(ok('замер высота два пятьдесят'),
          const ParsedDimension(DimField.height, 250));
    });
    test('сто пятьдесят → 150', () {
      expect(ok('замер ширина сто пятьдесят'),
          const ParsedDimension(DimField.width, 150));
    });
    test('тысяча триста → 1300', () {
      expect(ok('замер ширина тысяча триста'),
          const ParsedDimension(DimField.width, 1300));
    });
    test('пятьсот → 500', () {
      expect(ok('замер ширина пятьсот'),
          const ParsedDimension(DimField.width, 500));
    });
    test('девятьсот → 900', () {
      expect(ok('замер ширина девятьсот'),
          const ParsedDimension(DimField.width, 900));
    });
    test('двадцать → 20', () {
      expect(ok('замер ширина двадцать'),
          const ParsedDimension(DimField.width, 20));
    });
    test('тридцать пять → 35', () {
      expect(ok('замер ширина тридцать пять'),
          const ParsedDimension(DimField.width, 35));
    });
    test('ноль → 0', () {
      expect(ok('замер ширина ноль'),
          const ParsedDimension(DimField.width, 0));
    });
    test('цифры по разрядам: 1 300 → 1300', () {
      expect(ok('замер ширина 1 300'),
          const ParsedDimension(DimField.width, 1300));
    });
  });

  group('3. Метр и половина', () {
    test('один метр → ×100', () {
      expect(ok('замер ширина один метр'),
          const ParsedDimension(DimField.width, 100));
    });
    test('два метра → ×100', () {
      expect(ok('замер высота два метра'),
          const ParsedDimension(DimField.height, 200));
    });
    test('сто с половиной → 101', () {
      expect(ok('замер ширина сто с половиной'),
          const ParsedDimension(DimField.width, 101));
    });
    test('1300 с половиной → 1301', () {
      expect(ok('замер ширина 1300 с половиной'),
          const ParsedDimension(DimField.width, 1301));
    });
  });

  group('4. Триггер «замер» обязателен', () {
    test('без триггера — null', () {
      expect(DimensionParser.parse('ширина 1300'), isNull);
    });
    test('без триггера, только число — null', () {
      expect(DimensionParser.parse('1300'), isNull);
    });
    test('пустая строка — null', () {
      expect(DimensionParser.parse(''), isNull);
    });
    test('только мусор — null', () {
      expect(DimensionParser.parse('ааа ббб'), isNull);
    });
    test('триггер есть, поля нет — null', () {
      expect(DimensionParser.parse('замер 1300'), isNull);
    });
    test('триггер есть, числа нет — null', () {
      expect(DimensionParser.parse('замер ширина'), isNull);
    });
  });

  group('5. Формы слова и регистр', () {
    test('верхний регистр', () {
      expect(ok('ЗАМЕР ШИРИНА 1300'),
          const ParsedDimension(DimField.width, 1300));
    });
    test('глагол «замерь»', () {
      expect(ok('Замерь ширину 1300'),
          const ParsedDimension(DimField.width, 1300));
    });
    test('лишние слова в фразе', () {
      expect(ok('замер ширина окна 1300'),
          const ParsedDimension(DimField.width, 1300));
    });
    test('единица «мм» игнорируется', () {
      expect(ok('замер ширина 1300 мм'),
          const ParsedDimension(DimField.width, 1300));
    });
    test('падеж «откоса»', () {
      expect(ok('замер откоса 150'),
          const ParsedDimension(DimField.slope, 150));
    });
    test('поле после числа', () {
      expect(ok('замер 1300 ширина'),
          const ParsedDimension(DimField.width, 1300));
    });
  });

  group('6. Неоднозначность', () {
    test('два поля — ParseAmbiguity', () {
      final r = DimensionParser.parse('замер ширина высота 1300');
      expect(r, isA<ParseAmbiguity>());
      final a = r as ParseAmbiguity;
      expect(a.options.length, 2);
      expect(a.options[0], const ParsedDimension(DimField.width, 1300));
      expect(a.options[1], const ParsedDimension(DimField.height, 1300));
    });
    test('поле до и после числа — ParseAmbiguity', () {
      final r = DimensionParser.parse('замер ширина 1300 высота');
      expect(r, isA<ParseAmbiguity>());
      expect((r as ParseAmbiguity).options.length, 2);
    });
    test('три поля — ParseAmbiguity', () {
      final r = DimensionParser.parse('замер ширина высота глубина 1300');
      expect(r, isA<ParseAmbiguity>());
      expect((r as ParseAmbiguity).options.length, 3);
    });
  });

  group('7. Значения и равенство', () {
    test('value сохраняется', () {
      expect(ok('замер высота 1400').value, 1400);
    });
    test('field сохраняется', () {
      expect(ok('замер глубина 300').field, DimField.depth);
    });
    test('равенство объектов', () {
      expect(const ParsedDimension(DimField.width, 100),
          const ParsedDimension(DimField.width, 100));
    });
    test('неравенство по значению', () {
      expect(const ParsedDimension(DimField.width, 100) ==
          const ParsedDimension(DimField.width, 101), isFalse);
    });
    test('toString читаемый', () {
      expect(const ParsedDimension(DimField.width, 1300).toString(),
          'ШИРИНА = 1300');
    });
  });
}
