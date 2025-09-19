import 'dart:convert';

/// Types supported by the HTML builder and widget.
enum GaChartType {
  line,
  area,
  bar,
  column,
  pie,
  donut,
}

/// Simple chart data holder compatible with Google Charts arrayToDataTable.
/// The first row must be headers, e.g. ['Day', 'Users'].
class GaChartData {
  final List<List<Object?>> rows;

  const GaChartData(this.rows);

  Map<String, Object?> toJson() => {
        'rows': rows,
      };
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

/// Builds a standalone HTML string that renders a Google Chart.
///
/// - [type]: the type of chart to render.
/// - [data]: arrayToDataTable-compatible rows (first row = headers).
/// - [options]: Google Chart options map (width/height styles are set via CSS).
/// - [backgroundColor]: page background color for WebViews (optional).
String buildGoogleChartsHtml({
  required GaChartType type,
  required List<List<Object?>> data,
  Map<String, Object?> options = const {},
  String backgroundColor = 'transparent',
}) {
  final chartClass = _chartClassFor(type);

  // Add donut option if requested via type.
  final effectiveOptions = Map<String, Object?>.from(options);
  if (type == GaChartType.donut) {
    effectiveOptions['pieHole'] = effectiveOptions['pieHole'] ?? 0.5;
  }

  final dataJson = jsonEncode(data);
  final optionsJson = jsonEncode(effectiveOptions);

  // Responsive, full-size HTML document using loader.js from Google.
  return '''<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    html, body { height:100%; margin:0; background:${_escapeCss(backgroundColor)}; }
    #chart { width:100%; height:100%; }
  </style>
  <script src="https://www.gstatic.com/charts/loader.js"></script>
  <script>
    const DATA = $dataJson;
    const OPTIONS = $optionsJson;
    const CHART_CLASS = '$chartClass';

    function draw() {
      const data = google.visualization.arrayToDataTable(DATA);
      const el = document.getElementById('chart');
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

    window.addEventListener('load', () => {
      if (!window.google || !google.charts) {
        const s = document.createElement('script');
        s.src = 'https://www.gstatic.com/charts/loader.js';
        s.onload = init;
        document.head.appendChild(s);
      } else {
        init();
      }
    });
  </script>
</head>
<body>
  <div id="chart"></div>
</body>
</html>
''';
}

String _escapeCss(String input) {
  // Minimal CSS value escape to avoid breaking styles.
  return input.replaceAll("'", "\\'").replaceAll('"', '\\"');
}

