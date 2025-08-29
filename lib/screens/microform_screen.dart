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
  String? transientToken, referenceId;
  Map<String, dynamic>? deviceInfo, ddcData;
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
        onMessageReceived: (message) async {
          // Parse the response from Cardinal
          final data = json.decode(message.message) as Map<String, dynamic>;
          if (data.containsKey('ddc')) {
            // ddc received
            // print('DDC Data: ${json.decode(data['ddc'])}');
            ddcData = json.decode(data['ddc']) as Map<String, dynamic>;
          } else if (data.containsKey('deviceInfo')) {
            // deviceInfo received
            // print('Device Info: ${data['deviceInfo']}');
            deviceInfo = data['deviceInfo'] as Map<String, dynamic>;
          }

          print('DDC Data: ${ddcData == null}');
          print('Device Info: ${deviceInfo == null}');

          if (deviceInfo != null && ddcData != null) {
            print('Both DDC and Device Info received:');
            print('DDC Data: $ddcData');
            print('Device Info: $deviceInfo');

            await _doEnrollmentCheck(deviceInfo: deviceInfo!);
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

  // Step 1: Inject Microform configuration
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

  // Step 2: Perform Auth Setup and inject configuration for device data collection
  Future<void> _doAuthSetup() async {
    final decodedTransientResponse = JsonServices.decodeJWT(transientToken!);

    final jti = decodedTransientResponse['payload']['jti'] as String;

    final response = await ApiService().doAuthSetup(jti);

    final deviceDataCollectionUrl =
        response['consumerAuthenticationInformation']['deviceDataCollectionUrl'];
    final accessToken =
        response['consumerAuthenticationInformation']['accessToken'];
    referenceId = response['consumerAuthenticationInformation']['referenceId'];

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

  // Step 3: Perform Enrollment Check
  Future<void> _doEnrollmentCheck({
    required Map<String, dynamic> deviceInfo,
  }) async {
    final response = await ApiService().doEnrollmentCheck(
      deviceInfo: deviceInfo,
      transientToken: transientToken!,
      referenceId: referenceId ?? '',
      amount: 10.0,
    );

    print('Enrollment Check Response: ');
    final keys = response.keys;
    for (var key in keys) {
      print('$key: ${response[key]}');
    }

    final status = response['status'] as String;

    if (status == 'PENDING_AUTHENTICATION') {
      print('Challenge is required. Proceeding with authentication challenge.');

      final authenticationTransactionId =
          response['consumerAuthenticationInformation']['authenticationTransactionId']
              as String;
      final accessToken =
          response['consumerAuthenticationInformation']['accessToken']
              as String;
      final stepUpUrl =
          response['consumerAuthenticationInformation']['stepUpUrl'] as String;
      final pareq =
          response['consumerAuthenticationInformation']['pareq'] as String;
      final veresEnrolled =
          response['consumerAuthenticationInformation']['veresEnrolled']
              as String;

      final message = response['errorInformation']['message'] as String;
      print('Enrollment Check Error: $message');
    } else if (status == 'AUTHORIZED') {
      print(
        'No challenge required. Proceeding without authentication challenge.',
      );

      final eci =
          response['consumerAuthenticationInformation']['eci'] as String;
      final paresState =
          response['consumerAuthenticationInformation']['paresStatus']
              as String;
      final veresEnrolled =
          response['consumerAuthenticationInformation']['veresEnrolled']
              as String;
      final specificationVersion =
          response['consumerAuthenticationInformation']['specificationVersion']
              as String;
      final scheme = response['paymentInformation']['scheme'] as String;
      final accountType =
          response['paymentInformation']['accountType'] as String;
      final binCountry = response['paymentInformation']['binCountry'] as String;
      final responseCode =
          response['processorInformation']['responseCode'] as String;
      final earlyDecision =
          response['riskInformation']['profile']['earlyDecision'] as String;
      final instrumentIdentifierId =
          response['tokenInformation']['instrumentIdentifier']['id'] as String;
      final customerId =
          response['tokenInformation']['customer']['id'] as String;
    } else {
      final message =
          response['errorInformation']['message'] as String? ?? 'Unknown error';
      print('Enrollment Check Error: $message');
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
      body: WebViewWidget(controller: _controller),
    );
  }
}
