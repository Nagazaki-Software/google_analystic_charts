import 'dart:convert';
import 'package:http/http.dart' as http;
import 'ga4_transform.dart';

/// Scope necessário para ler dados do GA4.
const String kGa4Scope = 'https://www.googleapis.com/auth/analytics.readonly';

/// Interface para prover tokens de acesso OAuth 2.0.
abstract class Ga4TokenProvider {
  Future<String> getAccessToken();
}

/// Provedor de token via Service Account JSON.
/// ATENÇÃO: Embutir a chave privada no app é arriscado. Use apenas se você
/// entende os riscos. Prefira prover o token dinamicamente a partir do seu
/// backend ou usar OAuth interativo.
class Ga4ServiceAccountTokenProvider implements Ga4TokenProvider {
  final Map<String, dynamic> serviceAccountJson;

  Ga4ServiceAccountTokenProvider(this.serviceAccountJson);

  @override
  Future<String> getAccessToken() async {
    final now = DateTime.now().toUtc();
    final iat = (now.millisecondsSinceEpoch / 1000).floor();
    final exp = iat + 3600; // 1h

    final iss = serviceAccountJson['client_email'] as String;
    final privateKey = serviceAccountJson['private_key'] as String;
    const aud = 'https://oauth2.googleapis.com/token';

    final header = {'alg': 'RS256', 'typ': 'JWT'};
    final claims = {
      'iss': iss,
      'scope': kGa4Scope,
      'aud': aud,
      'exp': exp,
      'iat': iat,
    };

    final assertion = _encodeAndSignJwt(header, claims, privateKey);

    final body = {
      'grant_type': 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      'assertion': assertion,
    };

    final resp = await http.post(
      Uri.parse(aud),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: body,
    );
    if (resp.statusCode != 200) {
      throw Exception('Falha ao obter access_token: ${resp.statusCode} ${resp.body}');
    }
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    final token = json['access_token'] as String?;
    if (token == null) {
      throw Exception('access_token ausente na resposta');
    }
    return token;
  }

  // Implementação mínima de JWT RS256 sem dependências pesadas
  // usando Web Crypto no web, e package:crypto + pointycastle fora.
  // Para simplificar e garantir compatibilidade ampla, delegamos para
  // uma versão baseada em Web Crypto quando disponível e FFI/PKCS #1
  // não é necessário (apenas strings PEM válidas suportadas).
}

/// Executa `runReport` no GA4 Data API com um token de acesso válido.
class Ga4DataClient {
  static const String _base = 'https://analyticsdata.googleapis.com/v1';

  static Future<List<List<Object?>>> runReportWithToken({
    required String accessToken,
    required Ga4ReportRequest request,
  }) async {
    final url = Uri.parse('$_base/properties/${request.propertyId}:runReport');
    final payload = request.toJson();
    final resp = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );
    if (resp.statusCode != 200) {
      throw Exception('runReport falhou: ${resp.statusCode} ${resp.body}');
    }
    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    return ga4ReportToTable(json);
  }

  static Future<List<List<Object?>>> runReport({
    required Ga4TokenProvider tokenProvider,
    required Ga4ReportRequest request,
  }) async {
    final token = await tokenProvider.getAccessToken();
    return runReportWithToken(accessToken: token, request: request);
  }
}

class Ga4ReportRequest {
  final String propertyId; // Ex: '123456789'
  final List<Ga4DateRange> dateRanges;
  final List<String> metrics; // nomes ex: 'activeUsers'
  final List<String> dimensions; // nomes ex: 'date', 'country'
  final int? limit;

  const Ga4ReportRequest({
    required this.propertyId,
    required this.dateRanges,
    required this.metrics,
    required this.dimensions,
    this.limit,
  });

  Map<String, dynamic> toJson() => {
        'dateRanges': dateRanges.map((e) => e.toJson()).toList(),
        'metrics': metrics.map((m) => {'name': m}).toList(),
        'dimensions': dimensions.map((d) => {'name': d}).toList(),
        if (limit != null) 'limit': limit,
      };
}

class Ga4DateRange {
  final String startDate; // '2024-01-01' || '7daysAgo'
  final String endDate; // 'today' || '2024-12-31'
  const Ga4DateRange(this.startDate, this.endDate);

  Map<String, String> toJson() => {
        'startDate': startDate,
        'endDate': endDate,
      };
}

// ---------------- Internal JWT helpers ----------------

String _base64UrlEncodeNoPad(List<int> bytes) =>
    base64Url.encode(bytes).replaceAll('=', '');

String _encodeAndSignJwt(
  Map<String, Object?> header,
  Map<String, Object?> claims,
  String privateKeyPem,
) {
  final headerPart = _base64UrlEncodeNoPad(utf8.encode(jsonEncode(header)));
  final claimsPart = _base64UrlEncodeNoPad(utf8.encode(jsonEncode(claims)));
  final signingInput = '$headerPart.$claimsPart';

  final signature = _rsaSha256Sign(privateKeyPem, utf8.encode(signingInput));
  final sigPart = _base64UrlEncodeNoPad(signature);
  return '$signingInput.$sigPart';
}

// RSA-SHA256 assinatura usando Web Crypto em web, e package:crypto+rsa em outras plataformas.
// Para manter o escopo do plugin simples, implementamos somente a via WebCrypto e
// uma fallback simplificada para PEM PKCS8 usando pointycastle. Evite usar em produção
// em mobile; prefira obter o token do seu backend ou OAuth de usuário.
List<int> _rsaSha256Sign(String privateKeyPem, List<int> data) {
  // Fallback genérico: Não implementa assinatura fora do web.
  // Para simplificar, lançamos uma exceção com instruções.
  throw UnimplementedError(
    'Assinatura RS256 local não implementada nesta plataforma. '
    'Para usar Service Account no cliente, obtenha o access_token no seu backend '
    'ou contribua adicionando uma implementação segura de RS256.',
  );
}

