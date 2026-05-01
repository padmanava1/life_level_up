import 'package:flutter/material.dart';

extension BuildContextX on BuildContext {
  double get screenWidth  => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  // Treat anything under 380dp logical width as a small phone
  bool get isSmallPhone => screenWidth < 380;

  ThemeData get theme    => Theme.of(this);
  TextTheme  get textTheme => Theme.of(this).textTheme;
}
