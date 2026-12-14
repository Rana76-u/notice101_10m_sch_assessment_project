import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

double relativeLuminance(Color color) {
  double channel(double value) {
    final normalized = value / 255;
    return normalized <= 0.03928
        ? normalized / 12.92
        : math.pow((normalized + 0.055) / 1.055, 2.4).toDouble();
  }

  final argb = color.toARGB32();
  final red = (argb >> 16) & 0xff;
  final green = (argb >> 8) & 0xff;
  final blue = argb & 0xff;
  return 0.2126 * channel(red.toDouble()) +
      0.7152 * channel(green.toDouble()) +
      0.0722 * channel(blue.toDouble());
}

double contrastRatio(Color foreground, Color background) {
  final lighter = relativeLuminance(foreground);
  final darker = relativeLuminance(background);
  final light = lighter > darker ? lighter : darker;
  final dark = lighter > darker ? darker : lighter;
  return (light + 0.05) / (dark + 0.05);
}
