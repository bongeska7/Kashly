// lib/components/account_card.dart

import 'package:flutter/material.dart';
import 'package:kashly/constants/colors.dart';

class AccountCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String amount;

  const AccountCard({
    Key? key,
    required this.icon,
    required this.title,
    required this.amount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1) Title at top, centered
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 12),

            // 2) Icon in the middle
            Icon(icon, size: 32, color: kPrimaryColor),

            const SizedBox(height: 12),

            // 3) Amount at the bottom
            Text(
              amount,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
