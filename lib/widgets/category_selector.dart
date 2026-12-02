import 'package:flutter/material.dart';

import '../models/unit.dart';

/// Escolha da grandeza (Comprimento / Massa / Volume).
///
/// Ao separar as unidades por categoria, o utilizador deixa de conseguir
/// pedir conversões impossíveis — prevenir é melhor que mostrar um erro.
class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final UnitCategory selected;
  final ValueChanged<UnitCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder diz-nos quanto espaço o pai nos dá. Em ecrãs estreitos
    // escondemos os ícones para que "Comprimento" caiba numa só linha.
    return LayoutBuilder(
      builder: (context, constraints) {
        final showIcons = constraints.maxWidth >= 420;

        return SegmentedButton<UnitCategory>(
          showSelectedIcon: false,
          segments: [
            for (final category in UnitCategory.values)
              ButtonSegment(
                value: category,
                icon: showIcons ? Icon(category.icon) : null,
                label: Text(category.label, maxLines: 1, softWrap: false),
              ),
          ],
          selected: {selected},
          onSelectionChanged: (selection) => onChanged(selection.first),
        );
      },
    );
  }
}
