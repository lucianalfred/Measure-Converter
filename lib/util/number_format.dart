/// Funções para ler e mostrar números no formato português
/// (vírgula decimal, espaço como separador de milhares).
library;

/// Interpreta o texto escrito pelo utilizador.
///
/// Aceita vírgula ou ponto como separador decimal e ignora espaços.
/// Devolve `null` se o texto estiver vazio ou não for um número válido —
/// ao contrário de `double.parse`, nunca lança exceções.
double? parseNumber(String text) {
  final normalized = text.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  return double.tryParse(normalized);
}

const _nbsp = ' '; // espaço não separável: "1 000" nunca parte a linha

/// Formata [value] para leitura humana: no máximo [maxDecimals] casas
/// decimais, sem zeros à direita, com agrupamento de milhares.
/// Números muito grandes ou muito pequenos usam notação científica.
String formatNumber(double value, {int maxDecimals = 6}) {
  if (value.isNaN || value.isInfinite) return '—';
  if (value == 0) return '0';

  final abs = value.abs();
  if (abs >= 1e15 || abs < 1e-6) {
    return value.toStringAsExponential(4).replaceAll('.', ',');
  }

  var text = abs.toStringAsFixed(maxDecimals);
  if (text.contains('.')) {
    text = text
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  final parts = text.split('.');
  final integer = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => _nbsp,
  );
  final formatted = parts.length > 1 ? '$integer,${parts[1]}' : integer;
  return value < 0 ? '-$formatted' : formatted;
}
