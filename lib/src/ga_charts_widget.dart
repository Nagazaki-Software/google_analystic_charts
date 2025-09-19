import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// Use conditional import for web chart view implementation.
import 'web_chart_view_stub.dart'
    if (dart.library.html) 'web_chart_view_web.dart' as webview_impl;
// Conditional import for mobile WebView implementation.
import 'mobile_webview_stub.dart'
    if (dart.library.io) 'mobile_webview_impl.dart' as mobile_webview;
// ignore: undefined_hidden_name
import 'dart:ui_web' as ui_web; // platformViewRegistry (web only)

import 'ga_charts_html.dart';

/// See [GaChartType].
export 'ga_charts_html.dart' show GaChartType, GaChartData;

/// A Flutter widget that renders Google Charts using either:
/// - Web: HtmlElementView injecting loader + drawing into a div;
/// - Android/iOS/macOS: WebView via `webview_flutter` loading a standalone HTML.
/// - Other platforms: shows a friendly unsupported placeholder.
class GaChart extends StatefulWidget {
  final GaChartType type;
  final List<List<Object?>> data;
  final Map<String, Object?> options;
  final Color backgroundColor;
  final BorderRadius? borderRadius;

  const GaChart({
    super.key,
    required this.type,
    required this.data,
    this.options = const {},
    this.backgroundColor = Colors.transparent,
    this.borderRadius,
  });

  @override
  State<GaChart> createState() => _GaChartState();
}

class _GaChartState extends State<GaChart> {
  // Unique view type for web HtmlElementView factory registration.
  late final String _viewType = 'ga_charts_view_${identityHashCode(this)}';

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _registerWebFactoryIfNeeded();
    }
  }

  void _registerWebFactoryIfNeeded() {
    // Register a factory that draws the chart into a div using loader.js
    // and inline script. Each instance uses its own view type so multiple
    // charts can coexist without interference.
    // On hot reload, duplicate registrations will throw; wrap in try/catch.
    try {
      // ignore: undefined_prefixed_name
      ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
        final container = html.DivElement()
          ..style.width = '100%'
          ..style.height = '100%'
          ..id = 'ga-chart-$viewId';

        final chartDiv = html.DivElement()
          ..id = 'chart-$viewId'
          ..style.width = '100%'
          ..style.height = '100%';
        container.append(chartDiv);

        final dataJson = widget.data;
        final optionsJson = widget.options;
        final chartClass = _chartClassFor(widget.type);

        final script = html.ScriptElement()
          ..type = 'text/javascript'
          ..text = '''
            (function() {
              const DATA = ${_jsEncode(dataJson)};
              const OPTIONS = ${_jsEncode(optionsJson)};
              const CHART_CLASS = ${_jsEncode(chartClass)};
              const el = document.getElementById('chart-$viewId');

              function draw() {
                const data = google.visualization.arrayToDataTable(DATA);
                let chart;
                switch (CHART_CLASS) {
                  case 'LineChart': chart = new google.visualization.LineChart(el); break;
                  case 'AreaChart': chart = new google.visualization.AreaChart(el); break;
                  case 'BarChart': chart = new google.visualization.BarChart(el); break;
                  case 'ColumnChart': chart = new google.visualization.ColumnChart(el); break;
                  case 'PieChart': chart = new google.visualization.PieChart(el); break;
                  default: chart = new google.visualization.LineChart(el);
                }
                chart.draw(data, OPTIONS || {});
              }

              function init() {
                if (!window.google || !google.charts) return;
                google.charts.load('current', { packages: ['corechart', 'bar', 'line'] });
                google.charts.setOnLoadCallback(() => {
                  draw();
                  window.addEventListener('resize', draw);
                });
              }

              if (!window.google || !google.charts) {
                var s = document.createElement('script');
                s.src = 'https://www.gstatic.com/charts/loader.js';
                s.onload = init;
                document.head.appendChild(s);
              } else {
                init();
              }
            })();
          ''';
        container.append(script);
        return container as html.Element;
      });
    } catch (_) {
      // Ignore duplicate registration errors on hot reload.
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = widget.borderRadius;
    final child = _buildPlatformChart();
    if (borderRadius == null) return child;
    return ClipRRect(borderRadius: borderRadius, child: child);
  }

  Widget _buildPlatformChart() {
    if (kIsWeb) {
      return webview_impl.buildWebChartView(
        viewType: _viewType,
        backgroundColor: widget.backgroundColor,
        type: widget.type,
        data: widget.data,
        options: widget.options,
      );
    }

    // Use WebView on Android/iOS/macOS. Windows/Linux show a placeholder.
    final platform = Theme.of(context).platform;
    final supportsWebView = platform == TargetPlatform.android ||
        platform == TargetPlatform.iOS ||
        platform == TargetPlatform.macOS;

    if (supportsWebView) {
      return mobile_webview.buildMobileWebView(
        html: buildGoogleChartsHtml(
        type: widget.type,
        data: widget.data,
        options: widget.options,
        backgroundColor: '#${widget.backgroundColor.value.toRadixString(16).padLeft(8, '0').substring(2)}',
      ));
    }

    return _UnsupportedPlaceholder();
  }
}

class _UnsupportedPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'Google Charts não suportado nesta plataforma.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// WebView para mobile/desktop é fornecido via import condicional em
// mobile_webview_impl.dart; nesta unidade mantemos o código apenas da lógica comum.

String _chartClassFor(GaChartType type) {
  switch (type) {
    case GaChartType.line:
      return 'LineChart';
    case GaChartType.area:
      return 'AreaChart';
    case GaChartType.bar:
      return 'BarChart';
    case GaChartType.column:
      return 'ColumnChart';
    case GaChartType.pie:
    case GaChartType.donut:
      return 'PieChart';
  }
}

String _jsEncode(Object? o) {
  // Minimal JSON encoding that preserves strings and numbers for inline script.
  return const JsonEncoder().convert(o);
}

// No additional helpers
