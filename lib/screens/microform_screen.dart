import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

class MicroformScreen extends StatefulWidget {
  static const routeName = '/microform';

  final String clientLibrary;
  final String clientLibraryIntegrity;
  final String captureContext;

  const MicroformScreen({
    super.key,
    required this.clientLibrary,
    required this.clientLibraryIntegrity,
    required this.captureContext,
  });

  @override
  State<MicroformScreen> createState() => _MicroformScreenState();
}

class _MicroformScreenState extends State<MicroformScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    // Set correct platform controller based on OS
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams();
    } else {
      params = AndroidWebViewControllerCreationParams();
    }

    final controller = WebViewController.fromPlatformCreationParams(params);
    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            _injectMicroformConfig();
          },
          onWebResourceError: (error) {
            debugPrint('WebView error: ${error.description}');
          },
        ),
      )
      ..loadFlutterAsset('lib/web/index.html');

    _controller = controller;
  }

  void _injectMicroformConfig() {
    final config = jsonEncode({
      'clientLibrary': widget.clientLibrary,
      'clientLibraryIntegrity': widget.clientLibraryIntegrity,
      'captureContext': widget.captureContext,
    });

    final js = 'window.receiveMicroformConfig($config);';

    _controller.runJavaScript(js).catchError((e) {
      debugPrint('Failed to inject microform config: $e');
    });
  }

  @override
  Widget build(BuildContext context) {
    WebKitJavaScriptChannelParams(
      name: 'Logger',
      onMessageReceived: (message) {
        print('WebView log: ${message.message}');
      },
    );

    return Scaffold(
      appBar: AppBar(title: Text('Enter Card Information')),
      body: WebViewWidget(controller: _controller),
    );
  }
}
