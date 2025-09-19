
library google_analystic_charts;

export 'google_analystic_charts_platform_interface.dart'
    show GoogleAnalysticChartsPlatform;

export 'src/ga_charts_widget.dart'
    show GaChart, GaChartType, GaChartData;
export 'src/ga_charts_html.dart' show buildGoogleChartsHtml;
export 'src/ga4_transform.dart' show ga4ReportToTable;
export 'src/ga4_data_client.dart'
    show Ga4DataClient, Ga4ReportRequest, Ga4DateRange, Ga4TokenProvider, Ga4ServiceAccountTokenProvider, kGa4Scope;
export 'src/ga4_chart.dart' show Ga4Chart, Ga4StaticTokenProvider;
export 'src/ga4_web_gsi_stub.dart'
    if (dart.library.html) 'src/ga4_web_gsi_web.dart'
    show Ga4WebGsiTokenProvider;
