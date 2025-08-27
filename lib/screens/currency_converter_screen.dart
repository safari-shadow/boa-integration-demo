import 'package:flutter/material.dart';

import '../services/json_services.dart';
import '../../services/api_service.dart';
import '../../models/conversion_rate.dart';
import 'microform_screen.dart';

class CurrencyConverterScreen extends StatefulWidget {
  static const routeName = '/currency-converter';

  const CurrencyConverterScreen({super.key});

  @override
  State<CurrencyConverterScreen> createState() =>
      _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _gbpController = TextEditingController(
    text: '500',
  );
  final TextEditingController _etbController = TextEditingController();

  String _conversionRateText = '1 GBP TO ETB';
  // double _gbpAmount = 500.0;
  double _etbAmount = 0.0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _convertCurrency();
  }

  Future<void> _convertCurrency() async {
    if (_gbpController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final double amount = double.parse(_gbpController.text);
      // In a real app, you would get the rate from the API
      // For now, we'll use a mock rate
      final ConversionRate mockRate = await _apiService.getConversionRate(
        'GBP',
        'ETB',
      );

      setState(() {
        // _gbpAmount = amount;
        _etbAmount = amount * mockRate.rate;
        _etbController.text = _etbAmount.toStringAsFixed(2);
        _conversionRateText = '1 ${mockRate.from} TO ${mockRate.to}';
      });
    } catch (e) {
      // Handle error
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error converting currency: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.grey[100],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder(
        future: apiService.getCaptureContext(),
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (asyncSnapshot.hasError || asyncSnapshot.data == null) {
            print(asyncSnapshot.error);

            return const Center(child: Text('An error occured.'));
          }

          final captureContext = asyncSnapshot.data;
          final decodedData = JsonServices.decodeJWT(captureContext ?? '');

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    _conversionRateText,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 40),
                  _buildCurrencyRow(),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        final clientLibraryIntegrity =
                            decodedData['payload']['ctx'][0]['data']['clientLibraryIntegrity'];
                        final clientLibrary =
                            decodedData['payload']['ctx'][0]['data']['clientLibrary'];
                        final jwk = decodedData['payload']['flx']['jwk'];

                        print('JWK: $jwk');

                        final data = {
                          'captureContext': captureContext,
                          'clientLibraryIntegrity': clientLibraryIntegrity,
                          'clientLibrary': clientLibrary,
                          'jwk': jwk,
                        };

                        Navigator.pushNamed(
                          context,
                          MicroformScreen.routeName,
                          arguments: data,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'TOPUP M-PESA',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, color: Colors.white),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCurrencyRow() {
    return Column(
      children: [
        // From Currency
        Row(
          children: [
            const CircleAvatar(
              backgroundImage: NetworkImage(
                'https://flagcdn.com/w320/gb.png',
              ), // Placeholder for UK flag
              radius: 20,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _gbpController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                decoration: const InputDecoration(border: InputBorder.none),
                onChanged: (value) => _convertCurrency(),
              ),
            ),
            const Text('GBP', style: TextStyle(fontSize: 18)),
          ],
        ),
        const Divider(),
        const SizedBox(height: 10),
        const Align(
          alignment: Alignment.centerLeft,
          child: Icon(Icons.arrow_downward, color: Colors.grey),
        ),
        const SizedBox(height: 10),
        // To Currency
        Row(
          children: [
            const CircleAvatar(
              backgroundImage: NetworkImage(
                'https://flagcdn.com/w320/et.png',
              ), // Placeholder for Ethiopia flag
              radius: 20,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                _etbController.text,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            const Text('ETB', style: TextStyle(fontSize: 18)),
          ],
        ),
      ],
    );
  }
}
