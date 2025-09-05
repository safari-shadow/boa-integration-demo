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
  static const microformPageUrl =
      '${ApiService.microformLink}/boa-integration-main/';
  static const stepupPageUrl =
      '${ApiService.microformLink}/boa-integration-ddc/';
  static const challengeResultUrl =
      'https://webhook.site/3b2ad459-ef78-40f8-a0d0-338dca1043d2';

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
            ddcData = json.decode(data['ddc']) as Map<String, dynamic>;
          } else if (data.containsKey('deviceInfo')) {
            // deviceInfo received
            deviceInfo = data['deviceInfo'] as Map<String, dynamic>;
          }

          if (deviceInfo != null && ddcData != null) {
            await _doEnrollmentCheck(deviceInfo: deviceInfo!);
          }
          // else {
          //   overlayEntry.removeOverlay();

          //   _showErrorMessageAndAbortPayment(null);
          // }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            if (url == microformPageUrl) {
              // Inject Microform configuration when the page is loaded
              _injectMicroformConfig();
            }
          },
          onWebResourceError: (error) {
            debugPrint('WebView error: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(microformPageUrl));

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
    Map<String, Map<String, dynamic>> screenSizes = {
      "01": {"width": 250, "height": 400},
      "02": {"width": 390, "height": 400},
      "03": {"width": 500, "height": 600},
      "04": {"width": 600, "height": 400},
      "05": {"width": "100vw", "height": "100vh"},
    };

    final response = await ApiService().doEnrollmentCheck(
      deviceInfo: deviceInfo,
      transientToken: transientToken!,
      referenceId: referenceId ?? '',
      returnUrl: challengeResultUrl,
      amount: 10.0,
    );

    final status = response['status'] as String;

    if (status == 'PENDING_AUTHENTICATION') {
      final authenticationTransactionId =
          response['consumerAuthenticationInformation']['authenticationTransactionId']
              as String;

      // required for stepup challenge
      final accessToken =
          response['consumerAuthenticationInformation']['accessToken']
              as String;
      final stepUpUrl =
          response['consumerAuthenticationInformation']['stepUpUrl'] as String;
      final pareq =
          response['consumerAuthenticationInformation']['pareq'] as String;

      final decodedPareq = JsonServices.decodePareq(pareq);

      final width = screenSizes[decodedPareq['challengeWindowSize']]?['width'];
      final height =
          screenSizes[decodedPareq['challengeWindowSize']]?['height'];

      _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            if (url == stepupPageUrl) {
              // Inject Step-up configuration when the step-up page is loaded
              _injectStepUpConfiguration(
                stepUpUrl: stepUpUrl,
                accessToken: accessToken,
                width: width.toString(),
                height: height.toString(),
                transactionReference: authenticationTransactionId,
              );
            }
          },
          onWebResourceError: (error) {
            debugPrint('WebView error: ${error.description}');
          },
        ),
      );

      // invoke the step up page here
      _controller.loadRequest(Uri.parse(stepupPageUrl));
      overlayEntry.removeOverlay();
    } else if (status == 'AUTHORIZED') {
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

      print({
        'eci: ': eci,
        'paresState: ': paresState,
        'veresEnrolled: ': veresEnrolled,
        'specificationVersion: ': specificationVersion,
        'scheme: ': scheme,
        'accountType: ': accountType,
        'binCountry: ': binCountry,
        'responseCode: ': responseCode,
        'earlyDecision: ': earlyDecision,
        'instrumentIdentifierId: ': instrumentIdentifierId,
        'customerId: ': customerId,
      });

      // TODO: show success message
    } else {
      overlayEntry.removeOverlay();

      final message = response['errorInformation']?['message'] as String?;

      _showErrorMessageAndAbortPayment(message);
    }
  }

  // Step 4: Handle Challenge (if required)
  void _injectStepUpConfiguration({
    required String stepUpUrl,
    required String accessToken,
    required String width,
    required String height,
    required String transactionReference,
  }) {
    _controller.addJavaScriptChannel(
      'StepUpHandler',
      onMessageReceived: (message) async {
        final data = json.decode(message.message) as Map<String, dynamic>;

        // Handle the step-up challenge response here and if verified, do validation
        final verified = data['data']['verified'] as bool;
        if (verified) {
          await _doValidation(transactionReference);
        } else {
          overlayEntry.removeOverlay();

          _showErrorMessageAndAbortPayment('Otp verification failed.');
        }
      },
    );

    final config = jsonEncode({
      'stepUpUrl': stepUpUrl,
      'accessToken': accessToken,
      'width': width,
      'height': height,
      'transactionReference': transactionReference,
    });

    final js = 'window.receiveStepUpConfig($config);';

    _controller.runJavaScript(js).catchError((e) {
      debugPrint('Failed to inject step-up config: $e');
    });
  }

  // Step 5: Receive challenge response and do validation
  Future<void> _doValidation(String transactionReference) async {
    final dummyResponse = {
      "_links": {
        "void": {
          "method": "POST",
          "href": "/pts/v2/payments/7277811605386388904951/voids",
        },
        "self": {
          "method": "GET",
          "href": "/pts/v2/payments/7277811605386388904951",
        },
      },
      "clientReferenceInformation": {"code": "MID_1234"},
      "consumerAuthenticationInformation": {
        "indicator": "vbv",
        "eciRaw": "05",
        "authenticationResult": "0",
        "strongAuthentication": {"OutageExemptionIndicator": "0"},
        "authenticationStatusMsg": "Success",
        "eci": "05",
        "token":
            "Axj//wSTiofs15m3FRv3ABEg3YMXDVo0Yw2MxvKlNJKe/FFVvhgKe/FFVvh6QLoohZwyaSZejFsgHAGA6Tiofs15m3FRv3AAZUAs",
        "paresStatus": "Y",
        "cavv": "AAIBBYNoEwAAACcKhAJkdQAAAAA=",
        "xid": "AAIBBYNoEwAAACcKhAJkdQAAAAA=",
        "directoryServerTransactionId": "e68c8478-2c8b-4d5b-9b42-8b81dde6f7dc",
        "threeDSServerTransactionId": "dde35f45-47ac-4b2d-846f-44b84d301a43",
        "specificationVersion": "2.2.0",
        "acsTransactionId": "f088bb2b-4e95-490f-bd23-cddefd908fd8",
      },
      "id": "7277811605386388904951",
      "orderInformation": {
        "amountDetails": {
          "totalAmount": "13.00",
          "authorizedAmount": "13.00",
          "currency": "USD",
        },
      },
      "paymentAccountInformation": {
        "card": {"type": "001"},
      },
      "paymentInformation": {
        "tokenizedCard": {"type": "001"},
        "scheme": "VISA CREDIT",
        "bin": "400000",
        "accountType": "Visa Traditional",
        "card": {"bin": "400000", "type": "VISA"},
        "issuer": "INTL HDQTRS-CENTER OWNED",
        "binCountry": "US",
      },
      "pointOfSaleInformation": {"terminalId": "111111"},
      "processorInformation": {
        "approvalCode": "888888",
        "networkTransactionId": "123456789619999",
        "transactionId": "123456789619999",
        "responseCode": "100",
        "avs": {"code": "X", "codeRaw": "I1"},
      },
      "reconciliationId": "70185441C1L7JJ4I",
      "riskInformation": {
        "localTime": "12:12:40",
        "score": {
          "result": "62",
          "factorCodes": ["H", "Z"],
          "modelUsed": "default_uk",
        },
        "infoCodes": {
          "address": ["COR-BA", "MM-BIN"],
          "globalVelocity": ["VEL-NAME", "VELI-CC", "VELL-CC", "VELV-CC"],
          "suspicious": ["MUL-EM"],
          "identityChange": [
            "MORPH-B",
            "MORPH-C",
            "MORPH-E",
            "MORPH-P",
            "MORPH-S",
          ],
        },
        "profile": {"earlyDecision": "ACCEPT"},
        "casePriority": "3",
      },
      "status": "AUTHORIZED",
      "submitTimeUtc": "2024-10-01T11:12:41Z",
      "tokenInformation": {
        "instrumentidentifierNew": true,
        "instrumentIdentifier": {
          "state": "ACTIVE",
          "id": "7032100000061582503",
        },
        "shippingAddress": {"id": "23691A65D4D19F94E063AF598E0AEB6A"},
        "paymentInstrument": {"id": "23691A87F22CA004E063AF598E0A4236"},
        "customer": {"id": "23693ABE6C72A001E063AF598E0ACC52"},
      },
    };

    try {
      final response = await ApiService().doValidation(
        deviceInfo: deviceInfo!,
        transientToken: transientToken!,
        authTransactionId: transactionReference,
        amount: 10.0,
      );

      final status = response['status'] as String;

      if (status == 'AUTHORIZED') {
        // TODO: show success message
      } else {
        final message = response['errorInformation']?['message'] as String?;

        _showErrorMessageAndAbortPayment(message);
      }
    } catch (e) {
      overlayEntry.removeOverlay();

      _showErrorMessageAndAbortPayment(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter Card Information')),
      body: WebViewWidget(controller: _controller),
    );
  }

  void _showErrorMessageAndAbortPayment(String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message ?? 'Error Processing Payment.')),
    );

    Navigator.pop(context);
  }
}
