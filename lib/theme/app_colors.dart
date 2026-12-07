import 'package:material_ui/material_ui.dart';

class AppColors {
  static const navy = Color(0xFF0B2D6B);
  static const primary = Color(0xFF1A6BDC);
  static const background = Color(0xFFF3F6FB);
  static const border = Color(0xFFDCE3EE);
  static const text = Color(0xFF14254A);
  static const muted = Color(0xFF66738A);
  static const green = Color(0xFF1FA34A);
  static const yellow = Color(0xFFF2B705);
  static const red = Color(0xFFE5484D);
  static const road = Color(0xFFA9B4C6);
  static const warning = Color(0xFFFFF6DB);
  static const warningBorder = Color(0xFFF2C94C);
  static const warningText = Color(0xFF7A5300);

  static Color light(String state) {
    switch (state) {
      case 'VERDE':
        return green;
      case 'AMARELO':
        return yellow;
      default:
        return red;
    }
  }
}
