import 'package:flutter/material.dart';

import 'ga_charts_html.dart';

Widget buildWebChartView({
  required String viewType,
  required Color backgroundColor,
  required GaChartType type,
  required List<List<Object?>> data,
  required Map<String, Object?> options,
}) {
  // This stub is used on non-web platforms (never executed at runtime
  // because the caller guards with kIsWeb). Keep to satisfy imports.
  return const SizedBox.shrink();
}

