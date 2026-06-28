// lib/pages/cards_tab.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kashly/constants/colors.dart';
import 'package:kashly/firestore_service.dart';

/// A standalone "Cards" tab widget.
/// Displays a list of cards from Firestore, allows adding a new card, and swipe-to-delete.
/// Also seeds Firestore with default cards on first load if none exist.
class CardsTab extends StatefulWidget {
  CardsTab({super.key});

  @override
  State<CardsTab> createState() => _CardsTabState();
}

class _CardsTabState extends State<CardsTab> {
  final FirestoreService _svc = FirestoreService();

  // Default cards to seed on first load
  final List<Map<String, String>> _defaultCards = [
    {'name': 'Visa Gold', 'number': '**** **** **** 1234'},
    {'name': 'Mastercard Platinum', 'number': '**** **** **** 5678'},
  ];

  // Controllers for the "Add Card" dialog
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // After first frame, seed Firestore if there are no cards yet
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _seedDefaultCardsIfNeeded();
    });
  }

  Future<void> _seedDefaultCardsIfNeeded() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('cards')
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      // No cards in Firestore yet—write defaults
      for (var card in _defaultCards) {
        await _svc.addCard(
          name: card['name']!,
          maskedNumber: card['number']!,
        );
      }
    }
  }

  /// Masks a 16-digit card number as "**** **** **** 1234"
  String _maskNumber(String fullNumber) {
    if (fullNumber.length != 16) return fullNumber;
    return '**** **** **** ${fullNumber.substring(12)}';
  }

  /// Shows a dialog to input a new card's name and number, then writes to Firestore.
  void _showAddCardDialog() {
    _nameController.clear();
    _numberController.clear();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: AlertDialog(
            insetPadding:
                EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            title: Text('Add New Card'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Card Name (e.g. Visa, MasterCard)',
                    prefixIcon: Icon(Icons.credit_card),
                  ),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: _numberController,
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                  decoration: InputDecoration(
                    labelText: 'Card Number (16 digits)',
                    prefixIcon: Icon(Icons.numbers),
                    counterText: '', // hide the 0/16 counter
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Cancel
                },
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final name = _nameController.text.trim();
                  final numberInput = _numberController.text.trim();

                  if (name.isEmpty || numberInput.length != 16) {
                    // Simple validation: both fields required
                    return;
                  }

                  final maskedNumber = _maskNumber(numberInput);

                  // Write to Firestore under users/{uid}/cards
                  await _svc.addCard(
                    name: name,
                    maskedNumber: maskedNumber,
                  );

                  Navigator.of(context).pop(); // Close dialog
                },
                child: Text('Add'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with title + “Add” button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "My Cards",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: _showAddCardDialog,
                icon: Icon(Icons.add_circle_outline, size: 28),
              ),
            ],
          ),
          SizedBox(height: 10),
          // StreamBuilder to listen to Firestore collection "cards"
          Expanded(
            child:
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _svc.cardsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return Center(
                    child: Text(
                      "No cards added yet.\nTap + to add a card.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();
                    final cardName = data['name'] as String;
                    final cardNumber = data['number'] as String;

                    return Dismissible(
                      key: ValueKey(doc.id),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) async {
                        // Delete from Firestore
                        await _svc.deleteCard(doc.id);
                      },
                      background: Container(
                        color: Colors.redAccent,
                        alignment: Alignment.centerRight,
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Icon(Icons.delete, color: Colors.white),
                      ),
                      child: Card(
                        elevation: 2,
                        margin: EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          leading: Icon(Icons.credit_card,
                              color: kPrimaryColor),
                          title: Text(cardName),
                          subtitle: Text(cardNumber),
                          trailing: Icon(Icons.chevron_right),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    "Your $cardName has ____\$ dollars"),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}