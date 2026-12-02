import 'package:flutter/material.dart';

/// As grandezas físicas que a aplicação sabe converter.
///
/// Um "enhanced enum" (Dart 2.17+) pode ter campos e um construtor `const`,
/// o que nos permite guardar o rótulo e o ícone junto de cada valor.
enum UnitCategory {
  length('Comprimento', Icons.straighten_rounded),
  mass('Massa', Icons.scale_rounded),
  volume('Volume', Icons.water_drop_outlined);

  const UnitCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Unidades desta categoria. A primeira é a origem por omissão e a
  /// segunda o destino por omissão.
  List<Unit> get units =>
      Unit.all.where((unit) => unit.category == this).toList(growable: false);
}

/// Uma unidade de medida.
///
/// Cada unidade sabe quanto vale em relação à *unidade-base* da sua
/// categoria (metro, quilograma, litro). Com esse único número
/// ([toBase]) conseguimos converter entre quaisquer duas unidades.
@immutable
class Unit {
  const Unit({
    required this.name,
    required this.symbol,
    required this.category,
    required this.toBase,
  });

  final String name;
  final String symbol;
  final UnitCategory category;

  /// Quantas unidades-base existem em 1 desta unidade.
  /// Ex.: 1 km = 1000 m, logo `toBase` do quilómetro é 1000.
  final double toBase;

  @override
  String toString() => '$name ($symbol)';

  static const List<Unit> all = [
    // Comprimento — base: metro
    Unit(name: 'Metros', symbol: 'm', category: UnitCategory.length, toBase: 1),
    Unit(
      name: 'Quilómetros',
      symbol: 'km',
      category: UnitCategory.length,
      toBase: 1000,
    ),
    Unit(
      name: 'Centímetros',
      symbol: 'cm',
      category: UnitCategory.length,
      toBase: 0.01,
    ),
    Unit(
      name: 'Milímetros',
      symbol: 'mm',
      category: UnitCategory.length,
      toBase: 0.001,
    ),
    Unit(
      name: 'Milhas',
      symbol: 'mi',
      category: UnitCategory.length,
      toBase: 1609.344,
    ),
    Unit(
      name: 'Jardas',
      symbol: 'yd',
      category: UnitCategory.length,
      toBase: 0.9144,
    ),
    Unit(
      name: 'Pés',
      symbol: 'ft',
      category: UnitCategory.length,
      toBase: 0.3048,
    ),
    Unit(
      name: 'Polegadas',
      symbol: 'in',
      category: UnitCategory.length,
      toBase: 0.0254,
    ),

    // Massa — base: quilograma
    Unit(
      name: 'Quilogramas',
      symbol: 'kg',
      category: UnitCategory.mass,
      toBase: 1,
    ),
    Unit(
      name: 'Gramas',
      symbol: 'g',
      category: UnitCategory.mass,
      toBase: 0.001,
    ),
    Unit(
      name: 'Miligramas',
      symbol: 'mg',
      category: UnitCategory.mass,
      toBase: 0.000001,
    ),
    Unit(
      name: 'Toneladas',
      symbol: 't',
      category: UnitCategory.mass,
      toBase: 1000,
    ),
    Unit(
      name: 'Libras',
      symbol: 'lb',
      category: UnitCategory.mass,
      toBase: 0.45359237,
    ),
    Unit(
      name: 'Onças',
      symbol: 'oz',
      category: UnitCategory.mass,
      toBase: 0.028349523125,
    ),

    // Volume — base: litro
    Unit(name: 'Litros', symbol: 'L', category: UnitCategory.volume, toBase: 1),
    Unit(
      name: 'Mililitros',
      symbol: 'mL',
      category: UnitCategory.volume,
      toBase: 0.001,
    ),
    Unit(
      name: 'Metros cúbicos',
      symbol: 'm³',
      category: UnitCategory.volume,
      toBase: 1000,
    ),
    Unit(
      name: 'Galões (EUA)',
      symbol: 'gal',
      category: UnitCategory.volume,
      toBase: 3.785411784,
    ),
    Unit(
      name: 'Onças líquidas (EUA)',
      symbol: 'fl oz',
      category: UnitCategory.volume,
      toBase: 0.0295735295625,
    ),
  ];
}
