import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

// Implementação real de WebView para Android/iOS/macOS.
Widget buildMobileWebView({required String html}) {
  return _MobileWebView(html: html);
}

class _MobileWebView extends StatefulWidget {
  final String html;
  const _MobileWebView({required this.html});

  @override
  State<_MobileWebView> createState() => _MobileWebViewState();
}

class _MobileWebViewState extends State<_MobileWebView> {
  WebViewController? _controller;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadHtmlString(widget.html);
    setState(() => _controller = controller);
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return WebViewWidget(controller: _controller!);
  }
}

