// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// import 'package:boa_integration/services/api_service.dart';

// class AuthSetupScreen extends StatefulWidget {
//   static const routeName = '/auth-setup';

//   final String jti;
//   final String transientToken;

//   const AuthSetupScreen({
//     super.key,
//     required this.jti,
//     required this.transientToken,
//   });

//   @override
//   State<AuthSetupScreen> createState() => _AuthSetupScreenState();
// }

// class _AuthSetupScreenState extends State<AuthSetupScreen> {
//   late Future<dynamic> _setupFuture;

//   @override
//   void initState() {
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {

//     return Scaffold(
//       body: Center(
//         child: FutureBuilder<dynamic>(
//           future: _setupFuture,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const CircularProgressIndicator();
//             }

//             if (snapshot.hasError) {
//               return Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.error_outline, color: Colors.red, size: 48),
//                   const SizedBox(height: 16),
//                   Text(
//                     '${snapshot.error}',
//                     style: const TextStyle(color: Colors.red),
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               );
//             }

//             return _DeviceDataCollectionScreen(
//               deviceDataCollectionUrl: deviceDataCollectionUrl,
//               accessToken: accessToken,
//               onCollectionComplete: (Map<String, dynamic> data) {
//                 // Handle completion
//                 showDialog(
//                   context: context,
//                   builder: (context) => AlertDialog(
//                     title: const Text('Device Data Collection Complete'),
//                     content: Text('Response: ${jsonEncode(data)}'),
//                     actions: [
//                       TextButton(
//                         onPressed: () => Navigator.of(context).pop(),
//                         child: const Text('OK'),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

// class _DeviceDataCollectionScreen extends StatefulWidget {
//   final String deviceDataCollectionUrl;
//   final String accessToken;
//   final Function(Map<String, dynamic>) onCollectionComplete;

//   const _DeviceDataCollectionScreen({
//     required this.deviceDataCollectionUrl,
//     required this.accessToken,
//     required this.onCollectionComplete,
//   });

//   @override
//   State<_DeviceDataCollectionScreen> createState() =>
//       _DeviceDataCollectionScreenState();
// }

// class _DeviceDataCollectionScreenState
//     extends State<_DeviceDataCollectionScreen> {
//   late final WebViewController _controller;
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();

//     _controller = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onPageFinished: (url) {
//             _injectConfiguration();
//             setState(() => _isLoading = false);
//           },
//           onWebResourceError: (error) {
//             debugPrint('WebView error: ${error.description}');
//           },
//         ),
//       )
//       ..loadRequest(
//         Uri.parse('${ApiService.microformLink}/boa-integration-ddc'),
//       );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Device Data Collection')),
//       body: Stack(
//         children: [
//           WebViewWidget(controller: _controller),
//           if (_isLoading)
//             const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(),
//                   SizedBox(height: 16),
//                   Text('Collecting device data...'),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }
