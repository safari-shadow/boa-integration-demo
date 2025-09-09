import 'package:boa_integration/screens/receipt_screen.dart';
import 'package:flutter/material.dart';

import 'currency_converter_screen.dart';

class AddMoneyScreen extends StatelessWidget {
  const AddMoneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'ADD MONEY',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text(
              'How can you fund your M-PESA account:',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            _buildOptionCard(
              context,
              icon: Icons.account_balance,
              title: 'Transfer from bank',
              subtitle: 'Move funds from your bank to M-PESA instantly.',
              buttonText: 'LEARN HOW',
              onPressed: () {},
            ),
            _buildOptionCard(
              context,
              icon: Icons.credit_card,
              title: 'Use International Card',
              subtitle:
                  'Move funds from your international card to M-PESA instantly.',
              buttonText: 'USE CARD',
              onPressed: () async {
                final result = await Navigator.pushNamed(
                  context,
                  CurrencyConverterScreen.routeName,
                );

                print(result);

                // go to receipt screen if result is not null
                if (result != null && context.mounted) {
                  Navigator.of(
                    context,
                  ).pushNamed(ReceiptScreen.routeName, arguments: result);
                } else {
                  // Handle the case where result is null (e.g., user canceled)
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Transaction was canceled')),
                    );
                  }
                }
              },
            ),
            _buildOptionCard(
              context,
              icon: Icons.store,
              title: 'Deposit at Agent',
              subtitle: 'Deposit cash at any M-PESA Agent near you.',
              buttonText: 'FIND AN AGENT',
              onPressed: () {},
            ),
            _buildOptionCard(
              context,
              icon: Icons.person_add,
              title: 'Ask a friend',
              subtitle: 'Request money from a friend with just a tap.',
              buttonText: 'REQUEST MONEY',
              onPressed: () {},
            ),
            _buildOptionCard(
              context,
              icon: Icons.public,
              title: 'Receive from abroad',
              subtitle: '',
              buttonText: '',
              onPressed: () {},
              showButton: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onPressed,
    bool showButton = true,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: Colors.green, size: 30),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (subtitle.isNotEmpty) const SizedBox(height: 4),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            if (showButton)
              ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade100,
                  foregroundColor: Colors.green,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(buttonText),
              ),
          ],
        ),
      ),
    );
  }
}
