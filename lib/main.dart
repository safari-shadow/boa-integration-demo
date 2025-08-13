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
        // '/': (context) => const AddMoneyScreen(),
        CurrencyConverterScreen.routeName: (context) =>
            const CurrencyConverterScreen(),
        // MicroformScreen.routeName
        '/': (context) {
          // final info =
          //     ModalRoute.of(context)?.settings.arguments
          //         as Map<String, dynamic>;

          final captureContext =
              "eyJraWQiOiJ6dSIsImFsZyI6IlJTMjU2In0.eyJmbHgiOnsicGF0aCI6Ii9mbGV4L3YyL3Rva2VucyIsImRhdGEiOiJqYm9USnFmYzhyVndJaFlSYkwxZ1JSQUFFRElIVmdWQnZXWjNSMjl5djREZmMvVHo1cFNXazJYeC9OcDUxYy91S21aVS9NL3U5a1hMVWdESXFGUjhKZ2hmS0N5aERvd1dmV3FwVHhZOHBJT0ttNy9LVXpjWGFyaGorVVFEZXVhNUdWbHJ3REZlYmpySEtFQmlLem5oa2VsbWdmbG1rVGZQRTZGNGpsUGZUTk01SFpRcU5kN3NJbDFLNlEyT296T0FyY054Iiwib3JpZ2luIjoiaHR0cHM6Ly90ZXN0ZmxleC5jeWJlcnNvdXJjZS5jb20iLCJqd2siOnsia3R5IjoiUlNBIiwiZSI6IkFRQUIiLCJ1c2UiOiJlbmMiLCJuIjoic3ZPR09EM1Boc3Y5VFJJRXRKVFRaOEVTVkpPMUhMM2hsVFFCTzFTMjNHVDRCTmZoUzZQTnhyOGRpOFpuUmJMWWl6Rm9PNUJoNTZiZVQ5WGhqVUFTMF9jN29pRFNXNkxHTGw0TkM3OXJGT0FfXzdyMGtXblE4Y043QTAxSnY4OGNveVJVaGt0aXRyZTk2ZzVkWXlHV1hrQUtHTERtaGtHeG1SNURUZHQ5anF5TDBFTWw2ZG04N19BZlRLSnc4V2dLNVd6cWxXRXhpdVBJTjhlZml6R0tKNmxtUGpyZ0FXSFNwZWZ5RnBkSm1iZld3Vlo2VVVyR3Awd2RIWFo5dzFFaEdxb1JibHAyd0luRzlMemFhNFJoczFNbUNpbnBINXNvWl9KcENhM1NEUHVPWHZvNXZaZWM4RzJJQWRJWHJTVndjWjJlbktuaWhsSFdzOWI3SDd5d1R3Iiwia2lkIjoiMDhRUVVlVWhoOGxPMUVwRVJScklha1ZqWXpwbDcwcVIifX0sImN0eCI6W3siZGF0YSI6eyJjbGllbnRMaWJyYXJ5SW50ZWdyaXR5Ijoic2hhMjU2LTRUVUtCZDNWTUlHR05zMVpMemZVNmJHMFlHNGtVU2NTT3RQdTVlYzdZZ29cdTAwM2QiLCJjbGllbnRMaWJyYXJ5IjoiaHR0cHM6Ly90ZXN0ZmxleC5jeWJlcnNvdXJjZS5jb20vbWljcm9mb3JtL2J1bmRsZS92Mi4wLjIvZmxleC1taWNyb2Zvcm0ubWluLmpzIiwiYWxsb3dlZENhcmROZXR3b3JrcyI6WyJWSVNBIl0sInRhcmdldE9yaWdpbnMiOlsiaHR0cDovL2xvY2FsaG9zdDoyNzI3Il0sIm1mT3JpZ2luIjoiaHR0cHM6Ly90ZXN0ZmxleC5jeWJlcnNvdXJjZS5jb20ifSwidHlwZSI6Im1mLTIuMC4wIn1dLCJpc3MiOiJGbGV4IEFQSSIsImV4cCI6MTc1NTA4NTMxOCwiaWF0IjoxNzU1MDg0NDE4LCJqdGkiOiJQVFBvdUFhVkxIUEtXQjJrIn0.NqpN3KfpPNb0Gx5QivQEVXlliVZaMk177HN4JH9sPctDJ1BQnAuAqRV6GKQ9Z93qb_5mclakGwkAFU5ICwazpsuV5T82EqZUeFJ2Zkli0cQpJh44dHMBIfBFPSvMb-sC9Ha_lW3CCzLuEanQ-MviD1v7gy7Bt5xToHvmkaLfMlrR9Xf8_Yly4rjoxBcbcBjSL9vNKJkQrrK8rHhk_-ZOUPZnQnbNsDigg3oMhgegsmqHP4zb3qBRQO8oDpwvfxXnHIHt7Z1f6a49Nnf-Ps49aCzVvJJ4qI2b2oVgOh2d6hcWjl-agBBNbHvCUyq9uzjy-0sIYnacywWKYO_WuzXKCA";
          final clientLibrary =
              "https://testflex.cybersource.com/microform/bundle/v2.0.2/flex-microform.min.js";
          final clientLibraryIntegrity =
              "sha256-4TUKBd3VMIGGNs1ZLzfU6bG0YG4kUScSOtPu5ec7Ygo=";

          return MicroformScreen(
            captureContext: captureContext,
            clientLibrary: clientLibrary,
            clientLibraryIntegrity: clientLibraryIntegrity,
          );
        },
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
