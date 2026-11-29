import 'package:flutter/widgets.dart';

extension PageControllerValue on PageController {
  double get value {
    if (!hasClients) return initialPage.toDouble();
    final current = position;
    if (!current.hasPixels || !current.hasContentDimensions) {
      return initialPage.toDouble();
    }
    return page ?? initialPage.toDouble();
  }
}
