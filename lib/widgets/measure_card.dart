import 'package:flutter/material.dart';

import '../models/unit.dart';
import 'unit_selector.dart';

/// Cartão reutilizável com: um rótulo ("De" / "Para"), um conteúdo
/// (campo de texto ou resultado) e o selector de unidade.
///
/// O mesmo widget serve os dois cartões — só muda o que lhe passamos.
class MeasureCard extends StatelessWidget {
  const MeasureCard({
    super.key,
    required this.label,
    required this.child,
    required this.unit,
    required this.units,
    required this.onUnitChanged,
    this.highlighted = false,
    this.trailing,
  });

  final String label;
  final Widget child;
  final Unit unit;
  final List<Unit> units;
  final ValueChanged<Unit> onUnitChanged;

  /// O cartão do resultado usa a cor primária para chamar a atenção.
  final bool highlighted;

  /// Acção opcional ao lado do rótulo (ex.: botão copiar).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelColor = highlighted
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;

    return Card(
      color: highlighted ? scheme.secondaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 40,
              child: Row(
                children: [
                  Text(
                    label.toUpperCase(),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: labelColor,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  ?trailing,
                ],
              ),
            ),
            const SizedBox(height: 4),
            child,
            const SizedBox(height: 16),
            UnitSelector(unit: unit, units: units, onChanged: onUnitChanged),
          ],
        ),
      ),
    );
  }
}
