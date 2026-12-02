import '../models/unit.dart';

/// Lógica pura de conversão — não depende de Flutter, por isso é
/// trivial de testar com testes unitários.
class Converter {
  const Converter();

  /// Converte [value] de [from] para [to].
  ///
  /// Devolve `null` se as unidades pertencerem a categorias diferentes
  /// (não faz sentido converter metros em quilogramas).
  ///
  /// Estratégia: origem → unidade-base → destino.
  ///   valor_em_base = value × from.toBase
  ///   resultado     = valor_em_base ÷ to.toBase
  double? convert(double value, Unit from, Unit to) {
    if (from.category != to.category) return null;
    if (from == to) return value;
    return value * from.toBase / to.toBase;
  }
}
