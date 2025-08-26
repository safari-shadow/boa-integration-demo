import 'dart:convert';

import 'package:boa_integration/screens/auth_setup_screen.dart';
import 'package:boa_integration/services/api_service.dart';
import 'package:boa_integration/services/json_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jose/jose.dart';
import 'package:webview_flutter/webview_flutter.dart';
// import 'package:webview_flutter_android/webview_flutter_android.dart';
// import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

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

  @override
  void initState() {
    super.initState();

    final controller = WebViewController();
    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'Logger',
        onMessageReceived: (message) {
          setState(() {
            transientToken = message.message;
          });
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
      ..loadRequest(Uri.parse('${ApiService.microformLink}/boa-integration'));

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          transientToken == null ? 'Enter Card Information' : 'Transient Token',
        ),
      ),
      body: transientToken == null
          ? WebViewWidget(controller: _controller)
          : Builder(
              builder: (context) {
                final showSnackBar = ScaffoldMessenger.of(context).showSnackBar;
                _validateTransientToken(transientToken!).then((value) {
                  if (value != null) {
                    showSnackBar(
                      SnackBar(
                        content: Text('Token validation failed: $value'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  showSnackBar(
                    SnackBar(
                      content: Text('Token is valid!!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                });

                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Transient Token:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SelectableText(
                              transientToken ?? '',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.blueGrey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  icon: Icon(Icons.copy),
                                  label: Text('Copy to Clipboard'),
                                  onPressed: () async {
                                    final showSnackBar = ScaffoldMessenger.of(
                                      context,
                                    ).showSnackBar;

                                    if (transientToken != null) {
                                      await Clipboard.setData(
                                        ClipboardData(text: transientToken!),
                                      );
                                      showSnackBar(
                                        SnackBar(
                                          content: Text('Copied to clipboard!'),
                                        ),
                                      );
                                    }
                                  },
                                ),
                                const Spacer(),
                                ElevatedButton.icon(
                                  icon: Icon(Icons.navigate_next),
                                  label: Text('Do Setup'),
                                  onPressed: () async {
                                    final decodedTransientResponse =
                                        JsonServices.decodeJWT(transientToken!);

                                    print(
                                      'Decoded Transient Token: $decodedTransientResponse',
                                    );

                                    final jti =
                                        decodedTransientResponse['payload']['jti']
                                            as String;

                                    if (context.mounted) {
                                      Navigator.of(context).pushNamed(
                                        AuthSetupScreen.routeName,
                                        arguments: {
                                          'jti': jti,
                                          'transientToken': transientToken,
                                        },
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
