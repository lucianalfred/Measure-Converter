import 'package:flutter/material.dart';

/// Mostra o resultado em letra grande, com uma transição suave
/// sempre que o valor muda.
class ResultDisplay extends StatelessWidget {
  const ResultDisplay({
    super.key,
    required this.text,
    this.isPlaceholder = false,
  });

  final String text;

  /// Quando ainda não há resultado mostramos um texto de ajuda, mais discreto.
  final bool isPlaceholder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.displaySmall?.copyWith(
      fontWeight: FontWeight.w700,
      color: isPlaceholder
          ? scheme.onSecondaryContainer.withValues(alpha: 0.45)
          : scheme.onSecondaryContainer,
    );

    return SizedBox(
      height: 56,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.15),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        // A chave diz ao AnimatedSwitcher que "é um widget novo" → anima.
        child: Align(
          key: ValueKey(text),
          alignment: Alignment.centerLeft,
          // FittedBox encolhe números muito compridos em vez de os cortar.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(text, style: style, maxLines: 1),
          ),
        ),
      ),
    );
  }
}
