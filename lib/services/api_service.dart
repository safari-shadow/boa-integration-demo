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
}
