import 'package:flutter/material.dart';

import 'ga4_data_client.dart';
import 'ga_charts_widget.dart';

/// Widget de conveniência que busca dados direto do GA4 Data API
/// e renderiza com [GaChart]. Você precisa fornecer um access token
/// (ou um [Ga4TokenProvider]).
class Ga4Chart extends StatefulWidget {
  final GaChartType type;
  final String propertyId; // ex: '123456789'
  final List<String> metrics; // ex: ['activeUsers']
  final List<String> dimensions; // ex: ['date']
  final List<Ga4DateRange> dateRanges; // ex: [Ga4DateRange('7daysAgo','today')]
  final Map<String, Object?> options;
  final Color backgroundColor;
  final BorderRadius? borderRadius;

  final Ga4TokenProvider? tokenProvider;
  final String? accessToken;

  const Ga4Chart({
    super.key,
    required this.type,
    required this.propertyId,
    required this.metrics,
    required this.dimensions,
    required this.dateRanges,
    this.options = const {},
    this.backgroundColor = Colors.transparent,
    this.borderRadius,
    this.tokenProvider,
    this.accessToken,
  });

  @override
  State<Ga4Chart> createState() => _Ga4ChartState();
}

class _Ga4ChartState extends State<Ga4Chart> {
  List<List<Object?>>? _table;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final req = Ga4ReportRequest(
        propertyId: widget.propertyId,
        dateRanges: widget.dateRanges,
        metrics: widget.metrics,
        dimensions: widget.dimensions,
      );
      List<List<Object?>> table;
      if (widget.accessToken != null) {
        table = await Ga4DataClient.runReportWithToken(
          accessToken: widget.accessToken!,
          request: req,
        );
      } else if (widget.tokenProvider != null) {
        table = await Ga4DataClient.runReport(
          tokenProvider: widget.tokenProvider!,
          request: req,
        );
      } else {
        throw StateError('Forneça accessToken ou tokenProvider');
      }
      if (!mounted) return;
      setState(() => _table = table);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _ErrorBox(error: _error!);
    }
    final table = _table;
    if (table == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return GaChart(
      type: widget.type,
      data: table,
      options: widget.options,
      backgroundColor: widget.backgroundColor,
      borderRadius: widget.borderRadius,
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final Object error;
  const _ErrorBox({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Theme.of(context).colorScheme.errorContainer,
      child: Text(
        'Erro ao carregar dados do GA4: $error',
        style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
      ),
    );
  }
}

/// Provedor simples que recebe o access token diretamente.
class Ga4StaticTokenProvider implements Ga4TokenProvider {
  final String token;
  Ga4StaticTokenProvider(this.token);
  @override
  Future<String> getAccessToken() async => token;
}

