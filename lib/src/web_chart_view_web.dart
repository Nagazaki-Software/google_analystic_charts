// Web-only implementation: renders a div and injects Google Charts loader.
import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html show DivElement, ScriptElement, Element, document;
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart' show HtmlElementView;
import 'dart:ui' as ui; // platformViewRegistry (web only)

import 'ga_charts_html.dart';

Widget buildWebChartView({
  required String viewType,
  required Color backgroundColor,
  required GaChartType type,
  required List<List<Object?>> data,
  required Map<String, Object?> options,
}) {
  _registerFactoryOnce(
    viewType: viewType,
    type: type,
    data: data,
    options: options,
  );
  return ColoredBox(
    color: backgroundColor,
    child: HtmlElementView(viewType: viewType),
  );
}

void _registerFactoryOnce({
  required String viewType,
  required GaChartType type,
  required List<List<Object?>> data,
  required Map<String, Object?> options,
}) {
  try {
    ui.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final container = html.DivElement()
        ..style.width = '100%'
        ..style.height = '100%'
        ..id = 'ga-chart-$viewId';

      final chartDiv = html.DivElement()
        ..id = 'chart-$viewId'
        ..style.width = '100%'
        ..style.height = '100%';
      container.append(chartDiv);

      final script = html.ScriptElement()
        ..type = 'text/javascript'
        ..text = _inlineScript(
          viewId: viewId,
          type: type,
          data: data,
          options: options,
        );
      container.append(script);
      return container as html.Element;
    });
  } catch (_) {
    // Ignore duplicate registration on hot reload.
  }
}

String _inlineScript({
  required int viewId,
  required GaChartType type,
  required List<List<Object?>> data,
  required Map<String, Object?> options,
}) {
  final chartClass = _chartClassFor(type);
  final effectiveOptions = Map<String, Object?>.from(options);
  if (type == GaChartType.donut) {
    effectiveOptions['pieHole'] = effectiveOptions['pieHole'] ?? 0.5;
  }
  final dataJson = _jsEncode(data);
  final optionsJson = _jsEncode(effectiveOptions);

  return '''
    (function() {
      const DATA = $dataJson;
      const OPTIONS = $optionsJson;
      const CHART_CLASS = '$chartClass';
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
}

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

String _jsEncode(Object? o) => const JsonEncoder().convert(o);
