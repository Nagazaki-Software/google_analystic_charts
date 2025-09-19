// Flutter Web: provider de token via Google Identity Services (GSI)
// Script: https://accounts.google.com/gsi/client
// Docs: https://developers.google.com/identity/oauth2/web/guides/overview

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:async';
import 'package:js/js.dart';
import 'ga4_data_client.dart';

@JS('google')
external Google get _google;

@JS()
@anonymous
class Google {
  external Accounts get accounts;
}

@JS()
@anonymous
class Accounts {
  external OAuth2 get oauth2;
}

@JS()
@anonymous
class OAuth2 {
  external TokenClient initTokenClient(TokenClientConfig config);
}

@JS()
@anonymous
class TokenClientConfig {
  external String get client_id;
  external String get scope;
  external Function(TokenResponse) get callback;

  external factory TokenClientConfig({
    String client_id,
    String scope,
    Function(TokenResponse) callback,
  });
}

@JS()
@anonymous
class TokenClient {
  external void requestAccessToken();
}

@JS()
@anonymous
class TokenResponse {
  external String? get access_token;
  external String? get error;
}

class Ga4WebGsiTokenProvider implements Ga4TokenProvider {
  final String clientId;
  final List<String> scopes;
  Ga4WebGsiTokenProvider({required this.clientId, List<String>? scopes})
      : scopes = scopes ?? const [kGa4Scope];

  @override
  Future<String> getAccessToken() async {
    await _ensureGsiLoaded();
    final completer = Completer<String>();
    final cfg = TokenClientConfig(
      client_id: clientId,
      scope: scopes.join(' '),
      callback: allowInterop((TokenResponse resp) {
        if (resp.error != null) {
          completer.completeError(StateError('GSI error: ${resp.error}'));
        } else if (resp.access_token != null) {
          completer.complete(resp.access_token!);
        } else {
          completer.completeError(StateError('Token não recebido'));
        }
      }),
    );
    final client = _google.accounts.oauth2.initTokenClient(cfg);
    client.requestAccessToken();
    return completer.future;
  }
}

Future<void> _ensureGsiLoaded() async {
  if (_hasGsi()) return;
  final c = Completer<void>();
  final s = html.ScriptElement()
    ..src = 'https://accounts.google.com/gsi/client'
    ..async = true
    ..onLoad.listen((_) => c.complete())
    ..onError.listen((e) => c.completeError(StateError('Falha ao carregar GSI: $e')));
  html.document.head!.append(s);
  await c.future;
  // pequena espera para inicializar global
  await Future<void>.delayed(const Duration(milliseconds: 50));
}

bool _hasGsi() {
  try {
    // acessa para forçar exceção se indisponível
    // ignore: unnecessary_statements
    _google.accounts.oauth2;
    return true;
  } catch (_) {
    return false;
  }
}

