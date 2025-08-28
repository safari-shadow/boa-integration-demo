// import 'package:boa_integration/screens/auth_setup_screen.dart';
import 'package:flutter/material.dart';

import 'screens/add_money_screen.dart';
import 'screens/currency_converter_screen.dart';
import 'screens/microform_screen.dart';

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

          return MicroformScreen(
            captureContext: captureContext,
            clientLibrary: clientLibrary,
            clientLibraryIntegrity: clientLibraryIntegrity,
            jwk: jwk,
          );
        },
        // AuthSetupScreen.routeName: (context) {
        //   final args =
        //       ModalRoute.of(context)?.settings.arguments
        //           as Map<String, dynamic>;
        //   final jti = args['jti'] as String;
        //   final transientToken = args['transientToken'] as String;

        //   return AuthSetupScreen(jti: jti, transientToken: transientToken);
        // },
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
