import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../models/conversion_rate.dart';

class ApiService {
  final Dio dio;

  static const String _baseUrl =
      'https://boa-integration-for-remittance.oat.sma2.safaricomet.net/api';
  static const _captureContext = '/payments/capture-context';
  static const _authSetup = '/payments/setup';

  static final ApiService _singleton = ApiService._instance();

  factory ApiService() => _singleton;

  ApiService._instance() : dio = Dio() {
    // to fix some certificate issues encountered during testing
    (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () =>
        HttpClient()
          ..badCertificateCallback =
              (X509Certificate cert, String host, int port) => true;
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
    final response = await dio.post(
      '$_baseUrl$_captureContext',
      data: {
        "targetOrigins": ["http://localhost:3000"],
        "clientVersion": "v2.0",
        "allowedCardNetworks": ["VISA"],
        "allowedPaymentTypes": ["CARD"],
      },
    );

    return response.data;
  }

  /// does basic auth setup
  Future<String> doAuthSetup() async {
    final response = await dio.post(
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
