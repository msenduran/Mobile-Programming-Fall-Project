import 'package:flutter/material.dart';

abstract final class AppTheme {
  static final dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.teal,
      brightness: Brightness.dark,
    ),
  );

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
  );
}
