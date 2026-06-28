// lib/pages/transaction_history_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kashly/components/transaction_item.dart';
import 'package:kashly/constants/colors.dart';
import 'package:kashly/firestore_service.dart';

class TransactionHistoryPage extends StatelessWidget {
  final FirestoreService _svc = FirestoreService();

  TransactionHistoryPage({super.key});

  /// Simple helper to choose an icon based on category.
  /// Expand this as needed for more categories.
  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'groceries':
        return Icons.shopping_cart;
      case 'salary':
        return Icons.attach_money;
      case 'transport':
        return Icons.directions_car;
      case 'entertainment':
        return Icons.movie;
      case 'rent':
        return Icons.home;
      default:
        return Icons.account_balance_wallet;
    }
  }

  /// Format a [Timestamp] into "MM/DD/YYYY"
  String _formatDate(Timestamp ts) {
    final dt = ts.toDate();
    return '${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        backgroundColor: kPrimaryColor,
      ),
      body: Container(
        color: kBackgroundColor,
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _svc.transactionsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            final docs = snapshot.data!.docs;
            if (docs.isEmpty) {
              return const Center(child: Text('No transactions yet.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data();

                // Ensure required fields exist
                if (data['amount'] == null ||
                    data['category'] == null ||
                    data['date'] == null) {
                  // Skip any malformed document
                  return const SizedBox.shrink();
                }

                final double rawAmount = (data['amount'] as num).toDouble();
                final String category = data['category'] as String;
                final Timestamp ts = data['date'] as Timestamp;

                // Build the four parameters:
                final String title = category;
                final String dateString = _formatDate(ts);
                final String amountString = (rawAmount >= 0 ? '+' : '-') +
                    '\$${rawAmount.abs().toStringAsFixed(2)}';
                final IconData icon = _iconForCategory(category);

                return TransactionItem(
                  title: title,
                  date: dateString,
                  amount: amountString,
                  icon: icon,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
