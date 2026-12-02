import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/unit.dart';
import '../util/convert_util.dart';
import '../util/number_format.dart';
import '../widgets/category_selector.dart';
import '../widgets/measure_card.dart';
import '../widgets/result_display.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  static const _converter = Converter();

  final _inputController = TextEditingController(text: '1');

  UnitCategory _category = UnitCategory.length;
  late Unit _from = _category.units[0];
  late Unit _to = _category.units[1];
  double _swapTurns = 0;

  @override
  void dispose() {
    _inputController.dispose(); // controllers têm de ser libertados
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Valores derivados — calculados a partir do estado, nunca guardados.
  // ---------------------------------------------------------------------------

  String get _rawInput => _inputController.text;
  double? get _input => parseNumber(_rawInput);
  bool get _hasError => _rawInput.trim().isNotEmpty && _input == null;

  double? get _result {
    final value = _input;
    return value == null ? null : _converter.convert(value, _from, _to);
  }

  /// Taxa de referência, ex.: "1 km = 1 000 m".
  String get _rateText {
    final rate = _converter.convert(1, _from, _to);
    return rate == null
        ? ''
        : '1 ${_from.symbol} = ${formatNumber(rate)} ${_to.symbol}';
  }

  // ---------------------------------------------------------------------------
  // Acções do utilizador
  // ---------------------------------------------------------------------------

  void _onCategoryChanged(UnitCategory category) {
    setState(() {
      _category = category;
      _from = category.units[0];
      _to = category.units[1];
    });
  }

  void _swapUnits() {
    setState(() {
      final previousFrom = _from;
      _from = _to;
      _to = previousFrom;
      _swapTurns += 0.5; // meia volta na animação
    });
  }

  Future<void> _copyResult() async {
    final result = _result;
    if (result == null) return;
    final text = '${formatNumber(result)} ${_to.symbol}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Copiado: $text')));
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final result = _result;
    final units = _category.units;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversor de Medidas'),
        actions: [
          IconButton(
            tooltip: widget.isDark ? 'Modo claro' : 'Modo escuro',
            icon: Icon(
              widget.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: widget.onToggleTheme,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        // Fecha o teclado ao tocar fora do campo de texto.
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: Center(
            // Em tablets/desktop não deixamos o conteúdo esticar demais.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  Text(
                    'O que queres converter?',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  CategorySelector(
                    selected: _category,
                    onChanged: _onCategoryChanged,
                  ),
                  const SizedBox(height: 24),

                  // ---------------- Cartão de origem ----------------
                  MeasureCard(
                    label: 'De',
                    unit: _from,
                    units: units,
                    onUnitChanged: (unit) => setState(() => _from = unit),
                    child: TextField(
                      key: const Key('input'),
                      controller: _inputController,
                      autofocus: false,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
                      ],
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        hintText: '0',
                        errorText: _hasError ? 'Número inválido' : null,
                        suffixIcon: _rawInput.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Limpar',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () =>
                                    setState(_inputController.clear),
                              ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),

                  // ---------------- Botão trocar ----------------
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: AnimatedRotation(
                        turns: _swapTurns,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutBack,
                        child: IconButton.filled(
                          key: const Key('swap'),
                          tooltip: 'Trocar unidades',
                          iconSize: 28,
                          icon: const Icon(Icons.swap_vert_rounded),
                          onPressed: _swapUnits,
                        ),
                      ),
                    ),
                  ),

                  // ---------------- Cartão de destino ----------------
                  MeasureCard(
                    label: 'Para',
                    highlighted: true,
                    unit: _to,
                    units: units,
                    onUnitChanged: (unit) => setState(() => _to = unit),
                    trailing: IconButton(
                      tooltip: 'Copiar resultado',
                      icon: const Icon(Icons.copy_rounded),
                      color: scheme.onSecondaryContainer,
                      onPressed: result == null ? null : _copyResult,
                    ),
                    child: ResultDisplay(
                      text: result == null ? '—' : formatNumber(result),
                      isPlaceholder: result == null,
                    ),
                  ),

                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _rateText,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
