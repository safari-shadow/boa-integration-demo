import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../models/conversion_rate.dart';

class ApiService {
  final Dio _dio;

  static const microformLink = 'https://safari-shadow.github.io';

  static const _baseUrl = 'https://apisandbox.safaricom.et';
  static const _authToken = '/v1/token/generate?grant_type=client_credentials';
  static const _captureContext = '/api/payments/capture-context';
  static const _authSetup = '/api/payments/setup';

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
      print('Error generating access token: $e');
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
    print('Fetching conversion rate from $from to $to...');

    // Simulate a network delay
    await Future.delayed(const Duration(seconds: 1));

    // Mock response. Replace this with a real API call.
    // For example, if you were fetching GBP to ETB:
    if (from == 'GBP' && to == 'ETB') {
      // This rate is for demonstration purposes only.
      return ConversionRate(
        from: 'GBP',
        to: 'ETB',
        rate: 157.50, // Example rate
      );
    }

    // Return a default/error value if the currency pair is not supported in this mock
    throw Exception('Currency conversion not supported for $from to $to');
  }

  /// Fetches the capture context for payments.
  Future<String> getCaptureContext() async {
    final token = await _generateAccessToken();
    print('Token: $token');

    if (token != null) {
      _addAccessToken(token);
    }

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
  }

  /// does basic auth setup
  Future<String> doAuthSetup() async {
    final response = await _dio.post(
      '$_baseUrl$_authSetup',
      data: {
        "paymentInformation": {
          "card": {
            "type": "001",
            "expirationMonth": "12",
            "expirationYear": "2025",
            "number": "4456530000001096",
          },
        },
      },
    );

    return response.data;
  }
}
