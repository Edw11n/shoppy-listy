import 'package:flutter/material.dart';

/// Proveedor para gestionar el tema (oscuro/claro) de la aplicación.
class ThemeProvider extends ChangeNotifier {
  // Estado interno para saber si el tema es oscuro
  bool _isDark = false;

  /// Devuelve el modo de tema actual
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  /// Cambia entre tema claro y oscuro y notifica a los oyentes
  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }
}
