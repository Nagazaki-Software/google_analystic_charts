import 'ga4_data_client.dart';

// Stub não-web: apenas lança se usado fora do web.
class Ga4WebGsiTokenProvider implements Ga4TokenProvider {
  final String clientId;
  final List<String> scopes;
  Ga4WebGsiTokenProvider({required this.clientId, List<String>? scopes})
      : scopes = scopes ?? const [kGa4Scope];

  @override
  Future<String> getAccessToken() {
    throw UnsupportedError('Ga4WebGsiTokenProvider só está disponível no Flutter Web');
  }
}

