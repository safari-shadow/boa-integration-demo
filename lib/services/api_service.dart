import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../models/conversion_rate.dart';

class ApiService {
  final Dio _dio;

  static const microformLink = 'https://safari-shadow.github.io';
  static const _authToken = '/v1/token/generate?grant_type=client_credentials';

  static const _baseUrl = 'https://apisandbox.safaricom.et';
  static const _exchangeRate = '/api/payments/boa/rate/usd';
  static const _captureContext = '/api/payments/capture-context';
  static const _authSetup = '/api/payments/setup';
  static const _enrollmentCheck = '/api/payments/enrollment';
  static const _validation = '/api/payments/validation';

  static final ApiService _singleton = ApiService._instance();

  factory ApiService() => _singleton;

  ApiService._instance() : _dio = Dio() {
    // to fix some certificate issues encountered during testing
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () =>
        HttpClient()
          ..badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
  }

  Future<String?> _generateAccessToken() async {
    try {
      String username = '9TV7yJ1tLQhwAUyOLC4DgzTNqNYTDSzBjEQ3eGh00U50YGzO';
      String password =
          'iGBDT4B00k25OjPSlRYqTCJCUfIRdc24pkRdAKfkMphVhI2vyuiLyuPhXFaBpZom';

      String basicAuth =
          'Basic ${base64Encode(utf8.encode('$username:$password'))}';
      _dio.options.headers['Authorization'] = basicAuth;

      final response = await _dio.get(
        '$_baseUrl$_authToken',
        queryParameters: {'grant_type': 'client_credentials'},
      );

      return response.data['access_token'];
    } catch (e) {
      return null;
    }
  }

  void _addAccessToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
    _dio.options.headers['X-AUTH'] = token;
  }

  /// Fetches the conversion rate from one currency to another.
  ///
  /// This is a mock implementation. In a real application, this method
  /// would make a network request to an actual currency conversion API.
  Future<ConversionRate> getConversionRate(String from, String to) async {
    final token = await _generateAccessToken();

    if (token != null) {
      _addAccessToken(token);
    }

    try {
      final response = await _dio.get('$_baseUrl$_exchangeRate');
      return ConversionRate(
        from: from,
        to: to,
        rate: response.data, // Example rate
      );
    } catch (e) {
      return ConversionRate(
        from: from,
        to: to,
        rate: 157.50, // Example rate
      );
    }
  }

  /// Fetches the capture context for payments.
  Future<String> getCaptureContext() async {
    final token = await _generateAccessToken();

    if (token != null) {
      _addAccessToken(token);
    }

    try {
      final response = await _dio.post(
        '$_baseUrl$_captureContext',
        data: {
          "targetOrigins": [microformLink],
          "clientVersion": "v2.0",
          "allowedCardNetworks": ["VISA"],
          "allowedPaymentTypes": ["CARD"],
        },
      );

      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// does basic auth setup
  Future<dynamic> doAuthSetup(String jti) async {
    final token = await _generateAccessToken();

    if (token != null) {
      _addAccessToken(token);
    }

    try {
      final response = await _dio.post(
        '$_baseUrl$_authSetup',
        data: {
          "clientReferenceInformation": {"code": "AFT_1234"},
          "tokenInformation": {"transientToken": jti},
          "paymentInformation": {
            "card": {"expirationMonth": "12", "expirationYear": "2030"},
          },
        },
      );

      return response.data;
    } on DioException catch (e) {
      if (e.response != null) {
        throw Exception(
          'API Error: ${e.response?.statusCode} ${e.response?.statusMessage} - ${e.response?.data}',
        );
      }

      rethrow;
    }
  }

  Future<dynamic> doEnrollmentCheck({
    required Map<String, dynamic> deviceInfo,
    required String transientToken,
    required String referenceId,
    required double amount,
    required String returnUrl,
    String currency = 'USD',
    List<String> actionList = const ['CONSUMER_AUTHENTICATION'],
    Map<String, dynamic> billTo = const {
      "country": "GB",
      "lastName": "Samy",
      "address2": "Hayes",
      "address1": "12 Station Road",
      "postalCode": "UB34JB",
      "administrativeArea": "",
      "firstName": "Ahmed",
      "phoneNumber": "99998888777",
      "district": "",
      "locality": "Middle",
      "buildingNumber": "12",
      "email": "Visa@cybs.com",
    },
  }) async {
    final token = await _generateAccessToken();

    if (token != null) {
      _addAccessToken(token);
    }

    final response = await _dio.post(
      '$_baseUrl$_enrollmentCheck',
      data: {
        "clientReferenceInformation": {"code": "AFT_1234"},
        "processingInformation": {
          "capture": true,
          "commerceIndicator": "internet",
          "actionList": actionList,
          "authorizationOptions": {
            "initiator": {"type": "customer", "storedCredentialUsed": "true"},
            "aftIndicator": "true",
            "fundingOptions": {
              "initiator": {"type": "S"},
            },
          },
        },
        "orderInformation": {
          "billTo": billTo,
          "amountDetails": {
            "totalAmount": amount.toString(),
            "currency": currency,
          },
        },
        "tokenInformation": {"transientTokenJwt": transientToken},
        "deviceInformation": deviceInfo,
        "consumerAuthenticationInformation": {
          "referenceId": referenceId,
          "returnUrl": returnUrl,
          "deviceChannel": "Browser",
        },
        "acquirerInformation": {"merchantId": "aby_0528_mpessa"},
        "recipientInformation": {
          "accountId": "987654321",
          "accountType": "99",
          "address1": "AlpineEcoRoad",
          "address2": "Address2value",
          "firstName": "recFirstname",
          "lastName": "resLastname",
          "middleName": "recMiddletname",
          "locality": "recipient_city",
          "country": "GBR",
          "postalCode": "571216",
          "streetName": "Alpineecoroad",
          "buildingNumber": "TulipAppartment",
        },
        "senderInformation": {
          "account": {
            "number": "154264765376576126571652675176",
            "fundsSource": "02",
          },
          "firstName": "senderfirstname",
          "middleName": "sendermiddlename",
          "lastName": "senderLastname",
          "postalCode": "654321",
          "phoneNumber": "01234567892",
          "address1": "Colorfulstreet123",
          "locality": "Rotterdam",
          "countryCode": "GBR",
          "identificationNumber": "12345678910111213223",
          "personalIdType": "TXIN",
          "administrativeArea": "KA",
          "type": "B",
          "name": "ThomasSmith",
          "referenceNumber": "15426476537657",
        },
        "merchantInformation": {
          "vatRegistrationNumber": "15426476537657",
          "merchantDescriptor": {
            "name": "test",
            "alternateName": "",
            "contact": "",
            "address1": "",
            "locality": "MountainView",
            "country": "",
            "postalCode": "94044",
            "administrativeArea": "CA",
            "phone": "",
            "url": "",
            "countryOfOrigin": "",
            "storeId": "",
            "storeName": "",
            "customerServicePhoneNumber": "",
          },
        },
        "merchantDefinedInformation": [
          {"key": "1", "value": "test value 1"},
          {"key": "2", "value": "test value 2"},
          {"key": "3", "value": "test value 3"},
        ],
      },
    );

    print(jsonEncode(response.data));

    return response.data;
  }

  Future<dynamic> doValidation({
    required Map<String, dynamic> deviceInfo,
    required String transientToken,
    required String authTransactionId,
    required double amount,
    String currency = 'USD',
    List<String> actionList = const ['CONSUMER_AUTHENTICATION'],
    Map<String, dynamic> billTo = const {
      "country": "GB",
      "lastName": "Samy",
      "address2": "Hayes",
      "address1": "12 Station Road",
      "postalCode": "UB34JB",
      "administrativeArea": "",
      "firstName": "Ahmed",
      "phoneNumber": "99998888777",
      "district": "",
      "locality": "Middle",
      "buildingNumber": "12",
      "email": "Visa@cybs.com",
    },
  }) async {
    final token = await _generateAccessToken();

    if (token != null) {
      _addAccessToken(token);
    }

    final requestBody = {
      "clientReferenceInformation": {"code": "AFT_1234"},
      "processingInformation": {
        "capture": true,
        "actionList": actionList,
        "authorizationOptions": {
          "initiator": {"type": "customer", "storedCredentialUsed": "true"},
          "aftIndicator": "true",
          "fundingOptions": {
            "initiator": {"type": "S"},
          },
        },
      },
      "orderInformation": {
        "billTo": billTo,
        "amountDetails": {
          "totalAmount": amount.toString(),
          "currency": currency,
        },
      },
      "tokenInformation": {"transientTokenJwt": transientToken},
      "deviceInformation": {
        "ipAddress": deviceInfo['ipAddress'],
        "fingerprintSessionId": deviceInfo['fingerprintSessionId'],
      },
      "consumerAuthenticationInformation": {
        "authenticationTransactionId": authTransactionId,
      },
      "acquirerInformation": {"merchantId": "aby_0528_mpessa"},
      "recipientInformation": {
        "accountId": "987654321",
        "accountType": "99",
        "address1": "AlpineEcoRoad",
        "address2": "Address2value",
        "firstName": "recFirstname",
        "lastName": "resLastname",
        "middleName": "recMiddletname",
        "locality": "recipient_city",
        "country": "GBR",
        "postalCode": "571216",
        "streetName": "Alpineecoroad",
        "buildingNumber": "TulipAppartment",
      },
      "senderInformation": {
        "account": {
          "number": "154264765376576126571652675176",
          "fundsSource": "02",
        },
        "firstName": "senderfirstname",
        "middleName": "sendermiddlename",
        "lastName": "senderLastname",
        "postalCode": "654321",
        "phoneNumber": "01234567892",
        "address1": "Colorfulstreet123",
        "locality": "Rotterdam",
        "countryCode": "GBR",
        "identificationNumber": "12345678910111213223",
        "personalIdType": "TXIN",
        "administrativeArea": "KA",
        "type": "B",
        "name": "ThomasSmith",
        "referenceNumber": "15426476537657",
      },
      "merchantInformation": {
        "vatRegistrationNumber": "15426476537657",
        "merchantDescriptor": {
          "name": "test",
          "alternateName": "",
          "contact": "",
          "address1": "",
          "locality": "MountainView",
          "country": "",
          "postalCode": "94044",
          "administrativeArea": "CA",
          "phone": "",
          "url": "",
          "countryOfOrigin": "",
          "storeId": "",
          "storeName": "",
          "customerServicePhoneNumber": "",
        },
      },
      "merchantDefinedInformation": [
        {"key": "1", "value": "test value 1"},
        {"key": "2", "value": "test value 2"},
        {"key": "3", "value": "test value 3"},
      ],
    };

    print(jsonEncode(transientToken));
    print(
      jsonEncode({
        "ipAddress": deviceInfo['ipAddress'],
        "fingerprintSessionId": deviceInfo['fingerprintSessionId'],
      }),
    );
    print(jsonEncode(authTransactionId));

    final response = await _dio.post(
      '$_baseUrl$_validation',
      data: requestBody,
    );

    return response.data;
  }
}
