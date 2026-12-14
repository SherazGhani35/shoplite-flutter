import 'package:material_ui/material_ui.dart';

/// Corner radius scale from DESIGN.md.
///
/// The doubles are for places that need a plain number; the [BorderRadius]
/// values are ready to use in a `BoxDecoration` or a shape.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;

  /// Chips, badges, quantity stepper.
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));

  /// Buttons and text fields.
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));

  /// Cards.
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));

  /// Bottom sheets: only the top corners are rounded.
  static const BorderRadius xlTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}
