import 'package:material_ui/material_ui.dart';

abstract final class AppTypography {
  static const balance = TextStyle(
    fontSize: 44,
    fontWeight: FontWeight.w700,
    letterSpacing: -2.5,
    height: 1.15,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const heading = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -1,
  );

  static const title = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static const subtitle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

  static const body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  static const caption = TextStyle(fontSize: 12, fontWeight: FontWeight.w500);

  static const label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
  );

  static const amount = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
