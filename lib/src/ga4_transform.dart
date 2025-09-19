/// Utilitário simples para transformar a resposta do GA4 (Analytics Data API)
/// `RunReportResponse` em uma tabela compatível com Google Charts
/// (primeira linha com cabeçalhos, demais com valores).
///
/// OBS: Este utilitário não faz a chamada à API do GA4; ele apenas transforma
/// o JSON de resposta em linhas para o widget.
List<List<Object?>> ga4ReportToTable(Map<String, dynamic> response) {
  final dimHeaders = (response['dimensionHeaders'] as List<dynamic>? ?? const [])
      .map((e) => (e as Map)['name'] as String)
      .toList(growable: false);
  final metHeaders = (response['metricHeaders'] as List<dynamic>? ?? const [])
      .map((e) => (e as Map)['name'] as String)
      .toList(growable: false);

  final headers = <Object?>[...dimHeaders, ...metHeaders];
  final rowsOut = <List<Object?>>[headers];

  final rows = response['rows'] as List<dynamic>? ?? const [];
  for (final row in rows) {
    final r = row as Map<String, dynamic>;
    final dims = (r['dimensionValues'] as List<dynamic>? ?? const [])
        .map((v) => ((v as Map)['value'] as String?) ?? '')
        .toList(growable: false);
    final mets = (r['metricValues'] as List<dynamic>? ?? const [])
        .map((v) => _tryParseNum(((v as Map)['value'] as String?) ?? ''))
        .toList(growable: false);
    rowsOut.add(<Object?>[...dims, ...mets]);
  }
  return rowsOut;
}

num? _tryParseNum(String s) {
  final i = int.tryParse(s);
  if (i != null) return i;
  final d = double.tryParse(s);
  if (d != null) return d;
  return null;
}

