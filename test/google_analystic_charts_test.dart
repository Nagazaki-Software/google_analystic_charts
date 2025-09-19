import 'package:flutter_test/flutter_test.dart';
import 'package:google_analystic_charts/google_analystic_charts.dart';

void main() {
  test('buildGoogleChartsHtml returns HTML with loader', () {
    final html = buildGoogleChartsHtml(
      type: GaChartType.line,
      data: const [
        ['X', 'Y'],
        [1, 2],
      ],
    );
    expect(html.contains('www.gstatic.com/charts/loader.js'), true);
    expect(html.contains('google.charts.load'), true);
  });

  test('ga4ReportToTable maps basic runReport', () {
    final response = {
      'dimensionHeaders': [
        {'name': 'date'},
      ],
      'metricHeaders': [
        {'name': 'activeUsers'},
      ],
      'rows': [
        {
          'dimensionValues': [
            {'value': '20250101'},
          ],
          'metricValues': [
            {'value': '123'},
          ]
        }
      ]
    };
    final table = ga4ReportToTable(response);
    expect(table.first, ['date', 'activeUsers']);
    expect(table[1][0], '20250101');
    expect(table[1][1], 123);
  });
}
