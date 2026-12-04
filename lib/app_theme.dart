import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color primaryGreen = Color(0xFF2E6B4E); // hijau tua Figma
  static const Color background = Color(0xFFF7F8F7); // putih/abu lembut
  static const Color textDark = Color(0xFF1F2937);

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(seedColor: primaryGreen),
  );
}
