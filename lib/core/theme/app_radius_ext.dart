import 'package:flutter/widgets.dart';

import 'app_spacing.dart';

/// Ready-made [BorderRadius] values from the radius scale.
abstract final class AppRadii {
  static final BorderRadius sm = BorderRadius.circular(AppRadius.sm);
  static final BorderRadius md = BorderRadius.circular(AppRadius.md);
  static final BorderRadius lg = BorderRadius.circular(AppRadius.lg);
  static final BorderRadius xl = BorderRadius.circular(AppRadius.xl);
  static final BorderRadius pill = BorderRadius.circular(AppRadius.pill);

  /// Top-rounded corners for sheets / modals.
  static const BorderRadius sheetTop = BorderRadius.only(
    topLeft: Radius.circular(AppRadius.xl),
    topRight: Radius.circular(AppRadius.xl),
  );
}
