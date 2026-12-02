import 'package:flutter_test/flutter_test.dart';

import 'package:unit_converter/models/unit.dart';
import 'package:unit_converter/util/convert_util.dart';
import 'package:unit_converter/util/number_format.dart';

Unit unit(String symbol) => Unit.all.firstWhere((u) => u.symbol == symbol);

void main() {
  const converter = Converter();

  group('Converter', () {
    test('mesma unidade devolve o próprio valor', () {
      expect(converter.convert(42, unit('m'), unit('m')), 42);
    });

    test('comprimento', () {
      expect(converter.convert(1, unit('km'), unit('m')), 1000);
      expect(
        converter.convert(1, unit('mi'), unit('km')),
        closeTo(1.609344, 1e-9),
      );
      expect(converter.convert(12, unit('in'), unit('ft')), closeTo(1, 1e-9));
    });

    test('massa', () {
      expect(
        converter.convert(1, unit('lb'), unit('g')),
        closeTo(453.59237, 1e-9),
      );
      expect(converter.convert(16, unit('oz'), unit('lb')), closeTo(1, 1e-9));
    });

    test('volume', () {
      expect(converter.convert(1, unit('m³'), unit('L')), 1000);
      expect(
        converter.convert(1, unit('gal'), unit('fl oz')),
        closeTo(128, 1e-9),
      );
    });

    test('categorias diferentes devolvem null', () {
      expect(converter.convert(1, unit('m'), unit('kg')), isNull);
    });
  });

  group('parseNumber', () {
    test('aceita vírgula e ponto', () {
      expect(parseNumber('1,5'), 1.5);
      expect(parseNumber('1.5'), 1.5);
      expect(parseNumber(' 1 000 '), 1000);
    });

    test('devolve null para texto inválido', () {
      expect(parseNumber(''), isNull);
      expect(parseNumber('abc'), isNull);
      expect(parseNumber('1,2,3'), isNull);
    });
  });

  group('formatNumber', () {
    test('formato português', () {
      expect(formatNumber(0), '0');
      expect(formatNumber(1.5), '1,5');
      expect(formatNumber(1234567.25), '1 234 567,25');
      expect(
        formatNumber(0.1 + 0.2),
        '0,3',
      ); // esconde o erro de vírgula flutuante
    });

    test('notação científica nos extremos', () {
      expect(formatNumber(0.0000001), '1,0000e-7');
    });
  });
}
