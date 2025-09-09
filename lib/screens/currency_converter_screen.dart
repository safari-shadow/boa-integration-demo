import 'package:boa_integration/models/transaction_failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/json_services.dart';
import '../../services/api_service.dart';
import '../../models/conversion_rate.dart';
import 'microform_screen.dart';
import '../models/transaction_success.dart';

class CurrencyConverterScreen extends StatefulWidget {
  static const routeName = '/currency-converter';

  const CurrencyConverterScreen({super.key});

  @override
  State<CurrencyConverterScreen> createState() =>
      _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _gbpController = TextEditingController(text: '5');
  final TextEditingController _etbController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late Future<String> _captureContextFuture;
  String _conversionRateText = '1 USD TO ETB';
  double _etbAmount = 0.0;
  bool _isLoading = false;

  @override
  void initState() {
    _convertCurrency();
    _captureContextFuture = _apiService.getCaptureContext();

    super.initState();
  }

  @override
  void dispose() {
    _gbpController.dispose();
    _etbController.dispose();
    _phoneController.dispose();
    super.dispose();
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
      final ConversionRate rate = await _apiService.getConversionRate(
        from: 'GBP',
      );

      setState(() {
        _etbAmount = amount * rate.rate;
        _etbController.text = _etbAmount.toStringAsFixed(2);
        _conversionRateText = '1 ${rate.from} TO ${rate.to}';
      });
    } catch (e) {
      // Handle error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error converting currency: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
        future: _captureContextFuture,
        builder: (context, asyncSnapshot) {
          if (asyncSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (asyncSnapshot.hasError || asyncSnapshot.data == null) {
            return const Center(child: Text('An error occured.'));
          }

          final captureContext = asyncSnapshot.data;
          final decodedData = JsonServices.decodeJWT(captureContext ?? '');

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Phone input first for better UX
                    Text(
                      'Recipient phone',
                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(
                            left: 12.0,
                            right: 8.0,
                          ),
                          child: Text('+251', style: TextStyle(fontSize: 16)),
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        ),
                        hintText: '7xxxxxxxx',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(9),
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Phone number is required';
                        }
                        final v = value.trim();
                        final regExp = RegExp(
                          r'^(?:\+251[79]\d{8}|0[79]\d{8}|[79]\d{8})$',
                        );
                        if (!regExp.hasMatch(v)) {
                          return 'Enter a valid phone number (e.g. +251712345678 or 0712345678)';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    Text(
                      _conversionRateText,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    _buildCurrencyRow(),
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : () async {
                                // Validate phone before proceeding
                                if (!_formKey.currentState!.validate()) return;
                                final clientLibraryIntegrity =
                                    decodedData['payload']['ctx'][0]['data']['clientLibraryIntegrity'];
                                final clientLibrary =
                                    decodedData['payload']['ctx'][0]['data']['clientLibrary'];
                                final jwk =
                                    decodedData['payload']['flx']['jwk'];

                                final phone = _phoneController.text.trim();
                                final amount = _etbAmount;

                                final data = {
                                  'captureContext': captureContext,
                                  'clientLibraryIntegrity':
                                      clientLibraryIntegrity,
                                  'clientLibrary': clientLibrary,
                                  'jwk': jwk,
                                  'phone': phone,
                                  'amount': amount.toStringAsFixed(2),
                                };

                                final result = await Navigator.pushNamed(
                                  context,
                                  MicroformScreen.routeName,
                                  arguments: data,
                                );

                                // if the result is null, it means the user canceled the payment
                                if (result == null && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Transaction was canceled'),
                                    ),
                                  );

                                  return;
                                } else if (result is TransactionSuccess &&
                                    context.mounted) {
                                  // if the transaction was successful, pop back to the previous screen
                                  if (context.mounted) {
                                    Navigator.of(context).pop(result);
                                  }
                                } else {
                                  // if the transaction failed, show a snackbar with the error message
                                  final message =
                                      (result as TransactionFailure).message;

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Transaction failed: $message',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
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
                                  Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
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
              backgroundImage: NetworkImage('https://flagcdn.com/w320/us.png'),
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
            const Text('USD', style: TextStyle(fontSize: 18)),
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
              backgroundImage: NetworkImage('https://flagcdn.com/w320/et.png'),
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
