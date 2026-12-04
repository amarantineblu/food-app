import 'package:material_ui/material_ui.dart';

abstract final class AppConstants {
  static const fontFamily = 'Poppins';
  static const headingFontSize = 30.0;
  static const boldFontWeight = FontWeight.w700;
  static const foodCategories = ['Snacks', 'Drinks', 'Fast Food'];

  static const authInputDecoration = InputDecoration(
    filled: true,
    fillColor: Colors.white,
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.white, width: 2),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.pink, width: 2),
    ),
  );
}
