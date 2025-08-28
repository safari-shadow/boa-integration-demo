import 'dart:convert';

import 'package:boa_integration/services/api_service.dart';
import 'package:boa_integration/services/json_services.dart';
import 'package:boa_integration/services/overlay_entry_service.dart';
import 'package:flutter/material.dart';
import 'package:jose/jose.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MicroformScreen extends StatefulWidget {
  static const routeName = '/microform';

  final String clientLibrary;
  final String clientLibraryIntegrity;
  final String captureContext;
  final Map<String, dynamic> jwk;

  const MicroformScreen({
    super.key,
    required this.clientLibrary,
    required this.clientLibraryIntegrity,
    required this.captureContext,
    required this.jwk,
  });

  @override
  State<MicroformScreen> createState() => _MicroformScreenState();
}

class _MicroformScreenState extends State<MicroformScreen> {
  late final WebViewController _controller;
  String? transientToken;
  final overlayEntry = OverlayEntryService();

  @override
  void initState() {
    super.initState();

    final controller = WebViewController();
    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'MicroformHandler',
        onMessageReceived: (message) async {
          final data = json.decode(message.message) as Map<String, dynamic>;
          transientToken = data['token'];
          setState(() {});

          await Future.delayed(const Duration(seconds: 3));

          if (transientToken != null) {
            _validateTransientToken(transientToken!);
            _doAuthSetup();

            if (mounted) overlayEntry.showOverlay(context);
          }
        },
      )
      ..addJavaScriptChannel(
        'AuthSetupHandler',
        onMessageReceived: (message) {
          // Parse the response from Cardinal
          final data = json.decode(message.message) as Map<String, dynamic>;
          if (data.containsKey('ddc')) {
            // ddc received
            print('DDC Data: ${json.decode(data['ddc'])}');
          } else if (data.containsKey('deviceInfo')) {
            // deviceInfo received
            print('Device Info: ${data['deviceInfo']}');
          }

          overlayEntry.removeOverlay();
        },
      )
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
      ..loadRequest(
        Uri.parse('${ApiService.microformLink}/boa-integration-main'),
      );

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

  Future<String?> _validateTransientToken(String token) async {
    try {
      // Parse the JWK
      final jwk = JsonWebKeyStore()..addKey(JsonWebKey.fromJson(widget.jwk));

      // Parse the JWT
      final jwt = JsonWebToken.unverified(token);

      // Verify the signature
      final verified = await jwt.verify(jwk);

      if (verified) {
        return null;
      } else {
        return 'Invalid signature';
      }
    } catch (e) {
      return 'JWT validation error: $e';
    }
  }

  Future<void> _doAuthSetup() async {
    final decodedTransientResponse = JsonServices.decodeJWT(transientToken!);

    final jti = decodedTransientResponse['payload']['jti'] as String;

    final response = await ApiService().doAuthSetup(jti);

    final deviceDataCollectionUrl =
        response['consumerAuthenticationInformation']['deviceDataCollectionUrl'];
    final accessToken =
        response['consumerAuthenticationInformation']['accessToken'];
    final referenceId =
        response['consumerAuthenticationInformation']['referenceId'];

    print({
      'deviceDataCollectionUrl': deviceDataCollectionUrl,
      'accessToken': accessToken,
      'referenceId': referenceId,
    });

    _injectAuthSetupConfiguration(
      url: deviceDataCollectionUrl,
      token: accessToken,
    );
  }

  void _injectAuthSetupConfiguration({
    required String url,
    required String token,
  }) {
    final config = jsonEncode({
      'deviceDataCollectionUrl': url,
      'accessToken': token,
    });

    final js = 'window.receiveDataCollectionConfig($config);';

    _controller.runJavaScript(js).catchError((e) {
      print('Failed to inject device data collection config: $e');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          transientToken == null ? 'Enter Card Information' : 'Transient Token',
        ),
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
