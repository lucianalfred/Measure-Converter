import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:unit_converter/main.dart';
import 'package:unit_converter/models/unit.dart';

void main() {
  testWidgets('converte metros para quilómetros enquanto se escreve', (
    tester,
  ) async {
    await tester.pumpWidget(const UnitConverterApp());

    // Estado inicial: 1 m → 0,001 km
    expect(find.text('0,001'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('input')), '1500');
    await tester.pumpAndSettle();

    expect(find.text('1,5'), findsOneWidget);
  });

  testWidgets('o botão trocar inverte as unidades', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());
    await tester.enterText(find.byKey(const Key('input')), '2');
    await tester.tap(find.byKey(const Key('swap')));
    await tester.pumpAndSettle();

    // Agora é 2 km → 2 000 m
    expect(find.text('2 000'), findsOneWidget);
  });

  testWidgets('mudar de categoria muda as unidades', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());
    await tester.tap(find.text(UnitCategory.mass.label));
    await tester.pumpAndSettle();

    expect(find.text('Quilogramas'), findsOneWidget);
    expect(find.text('Gramas'), findsOneWidget);
    expect(find.text('1 000'), findsOneWidget); // 1 kg = 1 000 g
  });

  testWidgets('texto inválido mostra erro em vez de rebentar', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());
    await tester.enterText(find.byKey(const Key('input')), '1,2,3');
    await tester.pump();

    expect(find.text('Número inválido'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });
}
