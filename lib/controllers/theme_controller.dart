import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  bool _isDarkMode = false;
  String _currentCategory = 'Todos';

  bool get isDarkMode => _isDarkMode;
  String get currentCategory => _currentCategory;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setCategory(String category) {
    _currentCategory = category;
    notifyListeners();
  }

  ThemeData get currentTheme {
    final Brightness brightness = _isDarkMode ? Brightness.dark : Brightness.light;
    final Color primaryColor = _getCategoryColor(_currentCategory);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorSchemeSeed: primaryColor,
      scaffoldBackgroundColor: Colors.transparent, // Permite ver el gradiente de fondo
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'electronics':
        return Colors.blue;
      case 'jewelery':
        return Colors.amber;
      case "men's clothing":
        return Colors.teal;
      case "women's clothing":
        return Colors.pink;
      default:
        return Colors.blueAccent;
    }
  }

  LinearGradient get backgroundGradient {
    final color = _getCategoryColor(_currentCategory);
    if (_isDarkMode) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.grey[900]!,
          color.withOpacity(0.2),
        ],
      );
    } else {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white,
          color.withOpacity(0.15),
        ],
      );
    }
  }
}
