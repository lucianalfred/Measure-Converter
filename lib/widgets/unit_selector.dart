import 'package:flutter/material.dart';

import '../models/unit.dart';

/// Botão que mostra a unidade actual e, ao tocar, abre uma folha
/// inferior (bottom sheet) com todas as unidades disponíveis.
class UnitSelector extends StatelessWidget {
  const UnitSelector({
    super.key,
    required this.unit,
    required this.units,
    required this.onChanged,
  });

  final Unit unit;
  final List<Unit> units;
  final ValueChanged<Unit> onChanged;

  Future<void> _openPicker(BuildContext context) async {
    final chosen = await showModalBottomSheet<Unit>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _UnitPickerSheet(units: units, selected: unit),
    );
    // `chosen` é null se o utilizador fechar a folha sem escolher.
    if (chosen != null && chosen != unit) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openPicker(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
          child: Row(
            children: [
              _SymbolBadge(symbol: unit.symbol),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  unit.name,
                  style: Theme.of(context).textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.expand_more_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitPickerSheet extends StatelessWidget {
  const _UnitPickerSheet({required this.units, required this.selected});

  final List<Unit> units;
  final Unit selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Escolhe a unidade',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final unit in units)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      leading: _SymbolBadge(symbol: unit.symbol),
                      title: Text(unit.name),
                      selected: unit == selected,
                      trailing: unit == selected
                          ? Icon(Icons.check_rounded, color: scheme.primary)
                          : null,
                      onTap: () => Navigator.pop(context, unit),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pequena "pastilha" arredondada com o símbolo da unidade (km, kg, L…).
class _SymbolBadge extends StatelessWidget {
  const _SymbolBadge({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Atenção: um Container com `alignment` expande-se para ocupar todo o
    // espaço disponível. Sem `alignment`, ajusta-se ao conteúdo — o que
    // queremos aqui (o ListTile dá-lhe espaço "solto" até à largura toda).
    return Container(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        symbol,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
