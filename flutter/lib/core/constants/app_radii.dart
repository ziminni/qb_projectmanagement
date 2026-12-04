import 'package:flutter/material.dart';

/// Corner radii on the shadcn/ui scale (`--radius: 0.5rem`).
abstract final class AppRadii {
  /// Small controls: checkboxes, badges in tables, tooltips.
  static const double sm = 6;

  /// Buttons, inputs, menus.
  static const double md = 8;

  /// Cards and panels.
  static const double lg = 10;

  /// Dialogs and sheets.
  static const double xl = 12;
  static const double pill = 999;

  static const smAll = BorderRadius.all(Radius.circular(sm));
  static const mdAll = BorderRadius.all(Radius.circular(md));
  static const lgAll = BorderRadius.all(Radius.circular(lg));
  static const xlAll = BorderRadius.all(Radius.circular(xl));
  static const pillAll = BorderRadius.all(Radius.circular(pill));
}
