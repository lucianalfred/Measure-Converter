import 'package:flutter/material.dart';

import 'screens/converter_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const UnitConverterApp());

/// Raiz da aplicação. É `StatefulWidget` porque guarda o modo de tema
/// (claro/escuro), que afecta *toda* a árvore de widgets.
class UnitConverterApp extends StatefulWidget {
  const UnitConverterApp({super.key});

  @override
  State<UnitConverterApp> createState() => _UnitConverterAppState();
}

class _UnitConverterAppState extends State<UnitConverterApp> {
  ThemeMode _themeMode = ThemeMode.system;

  bool get _isDark {
    if (_themeMode == ThemeMode.system) {
      final platform = WidgetsBinding.instance.platformDispatcher;
      return platform.platformBrightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  void _toggleTheme() {
    setState(() => _themeMode = _isDark ? ThemeMode.light : ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Conversor de Medidas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: ConverterScreen(isDark: _isDark, onToggleTheme: _toggleTheme),
    );
  }
}
