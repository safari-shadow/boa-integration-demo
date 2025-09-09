// import 'package:boa_integration/screens/auth_setup_screen.dart';
import 'package:boa_integration/screens/receipt_screen.dart';
import 'package:flutter/material.dart';

import 'screens/add_money_screen.dart';
import 'screens/currency_converter_screen.dart';
import 'screens/microform_screen.dart';
import 'models/transaction_success.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'M-PESA Top-Up',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Roboto',
      ),
      // initialRoute: ReceiptScreen.routeName,
      initialRoute: '/',
      routes: {
        '/': (context) => const AddMoneyScreen(),
        CurrencyConverterScreen.routeName: (context) =>
            const CurrencyConverterScreen(),
        MicroformScreen.routeName: (context) {
          final info =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>;

          final captureContext = info['captureContext'];
          final clientLibrary = info['clientLibrary'];
          final clientLibraryIntegrity = info['clientLibraryIntegrity'];
          final jwk = info['jwk'] as Map<String, dynamic>;
          final phone = info['phone'];
          final amount = info['amount'];

          return MicroformScreen(
            captureContext: captureContext,
            clientLibrary: clientLibrary,
            clientLibraryIntegrity: clientLibraryIntegrity,
            jwk: jwk,
            amount: amount,
            phoneNumber: phone,
          );
        },
        ReceiptScreen.routeName: (ctx) {
          final info =
              ModalRoute.of(context)!.settings.arguments as TransactionSuccess;
          // TransactionSuccess(
          //   amount: '200.00',
          //   transactionId: 'ABC123XYZ',
          //   phoneNumber: '0712345678',
          //   transactionReference: 'REF123456',
          // );

          return ReceiptScreen(info: info);
        },
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
