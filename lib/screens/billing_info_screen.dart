// import 'package:flutter/material.dart';

// class BillingInfoScreen extends StatefulWidget {
//   final Map<String, dynamic> info;

//   const BillingInfoScreen({super.key, required this.info});

//   @override
//   State<BillingInfoScreen> createState() => _BillingInfoScreenState();
// }

// class _BillingInfoScreenState extends State<BillingInfoScreen> {
//   final _formKey = GlobalKey<FormState>();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Payment Acceptance'),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.of(context).pop(),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'Billing Information',
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               const Text(
//                 '* Required field',
//                 style: TextStyle(color: Colors.red),
//               ),
//               const SizedBox(height: 20),
//               _buildTextFormField('First Name'),
//               _buildTextFormField('Last Name'),
//               _buildTextFormField(
//                 'Email',
//                 keyboardType: TextInputType.emailAddress,
//               ),
//               const SizedBox(height: 20),
//               const Text(
//                 'Payment Details',
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               _buildCardTypeSelector(),
//               _buildTextFormField(
//                 'Card Number',
//                 keyboardType: TextInputType.number,
//               ),
//               Row(
//                 children: [
//                   Expanded(
//                     child: _buildTextFormField(
//                       'Expiration Month',
//                       hint: 'Month',
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: _buildTextFormField('Expiration Year', hint: 'Year'),
//                   ),
//                 ],
//               ),
//               _buildTextFormField('CVN', hint: 'CVV'),
//               const Text(
//                 'This code is a three or four digit number printed on the back or front of credit cards.',
//               ),
//               const SizedBox(height: 20),
//               const Text(
//                 'Your Order',
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               const ListTile(
//                 title: Text('Total amount'),
//                 trailing: Text(
//                   '\$100.00',
//                   style: TextStyle(fontWeight: FontWeight.bold),
//                 ),
//               ),
//               const SizedBox(height: 30),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     if (_formKey.currentState!.validate()) {
//                       // Process data
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(content: Text('Processing Payment')),
//                       );
//                     }
//                   },
//                   style: ElevatedButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     backgroundColor: Colors.blue,
//                   ),
//                   child: const Text(
//                     'Submit',
//                     style: TextStyle(fontSize: 18, color: Colors.white),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextFormField(
//     String label, {
//     String? hint,
//     TextInputType? keyboardType,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextFormField(
//         keyboardType: keyboardType,
//         decoration: InputDecoration(
//           labelText: '$label *',
//           hintText: hint,
//           border: const OutlineInputBorder(),
//         ),
//         validator: (value) {
//           if (value == null || value.isEmpty) {
//             return 'Please enter your $label';
//           }
//           return null;
//         },
//       ),
//     );
//   }

//   Widget _buildCardTypeSelector() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Card Type *',
//             style: TextStyle(fontWeight: FontWeight.bold),
//           ),
//           Row(
//             children: [
//               Radio(value: 'visa', groupValue: 'cardType', onChanged: (v) {}),
//               const Text('Visa'),
//               Radio(
//                 value: 'mastercard',
//                 groupValue: 'cardType',
//                 onChanged: (v) {},
//               ),
//               const Text('Mastercard'),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
