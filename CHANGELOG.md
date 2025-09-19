## 0.0.1

- Initial release of `google_analystic_charts`.
- Google Charts widget `GaChart` (line/area/bar/column/pie/donut).
- Rendering:
  - Android/iOS/macOS via `webview_flutter` (responsive HTML).
  - Web via `HtmlElementView` + loader.js injection.
- HTML generator: `buildGoogleChartsHtml(...)`.
- GA4 helpers:
  - `ga4ReportToTable(response)` to map RunReportResponse to table rows.
  - `Ga4DataClient` with `runReportWithToken` and `runReport` (token provider).
  - `Ga4Chart` widget that fetches GA4 and renders automatically.
  - Web-only OAuth: `Ga4WebGsiTokenProvider` (Google Identity Services).
- Example app updated with charts.
- README updated with no-backend usage and OAuth on Web.
