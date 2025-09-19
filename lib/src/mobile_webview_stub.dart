import 'package:flutter/material.dart';

// Stub para plataformas sem WebView (inclui web). Usado em import condicional.
Widget buildMobileWebView({required String html}) {
  return const Center(
    child: Text('WebView não disponível nesta plataforma.'),
  );
}

