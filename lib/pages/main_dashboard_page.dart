import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:kashly/components/account_card.dart';
import 'package:kashly/components/menu_drawer.dart';
import 'package:kashly/components/summary_card.dart';
import 'package:kashly/components/transaction_item.dart';
import 'package:kashly/constants/colors.dart';
import 'package:kashly/components/transaction_history.dart';
import 'package:kashly/pages/cards_tab.dart';
import 'package:kashly/pages/services_tab.dart';
import 'package:kashly/firestore_service.dart';

class MainDashboardPage extends StatefulWidget {
  MainDashboardPage({super.key});

  @override
  State<MainDashboardPage> createState() => _MainDashboardPageState();
}

class _MainDashboardPageState extends State<MainDashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirestoreService _svc = FirestoreService();

  // Local “seed” transactions for first run
  final List<Map<String, dynamic>> _defaultTransactions = [
    {
      'title': 'Groceries',
      'date': DateTime.now().subtract(Duration(days: 7)),
      'amount': -150.0,
      'category': 'Groceries',
    },
    {
      'title': 'Salary',
      'date': DateTime.now().subtract(Duration(days: 10)),
      'amount': 2000.0,
      'category': 'Salary',
    },
    {
      'title': 'Transport',
      'date': DateTime.now().subtract(Duration(days: 12)),
      'amount': -60.0,
      'category': 'Transport',
    },
  ];

  double? _manualIncome;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(() {
        if (!_tabController.indexIsChanging) {
          setState(() {});
        }
      });

    // Seed defaults and load any saved “manual income”
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _seedDefaultTransactionsIfNeeded();
      _loadManualIncome();
    });
  }

  Future<void> _seedDefaultTransactionsIfNeeded() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      for (var tx in _defaultTransactions) {
        await _svc.addTransaction(
          amount: tx['amount'] as double,
          type: (tx['amount'] as double) >= 0 ? 'income' : 'expense',
          category: tx['category'] as String,
          date: tx['date'] as DateTime,
          description: tx['title'] as String,
        );
      }
    }
  }

  Future<void> _loadManualIncome() async {
    try {
      final saved = await _svc.getDashboardIncome();
      if (mounted) {
        setState(() {
          _manualIncome = saved;
        });
      }
    } catch (_) {
      // ignore errors
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _addTransactionDialog() {
    final amountController = TextEditingController();
    String transactionKind = 'Purchase';
    String purchaseCategory = 'Groceries';

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: AlertDialog(
            insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            title: Text('Add Transaction'),
            content: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Radio<String>(
                          value: 'Purchase',
                          groupValue: transactionKind,
                          onChanged: (value) =>
                              setState(() => transactionKind = value!),
                        ),
                        Text('Purchase'),
                        Radio<String>(
                          value: 'Increase',
                          groupValue: transactionKind,
                          onChanged: (value) =>
                              setState(() => transactionKind = value!),
                        ),
                        Text('Increase'),
                      ],
                    ),
                    SizedBox(height: 10),
                    if (transactionKind == 'Purchase') ...[
                      DropdownButtonFormField<String>(
                        value: purchaseCategory,
                        items: ['Groceries', 'Transport', 'Bills', 'Other']
                            .map((type) {
                          return DropdownMenuItem<String>(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (value) =>
                            setState(() => purchaseCategory = value!),
                        decoration: InputDecoration(
                          labelText: 'Purchase Type',
                          prefixIcon: Icon(Icons.category),
                        ),
                      ),
                      SizedBox(height: 10),
                    ],
                    TextFormField(
                      controller: amountController,
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Amount',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                  ],
                );
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(amountController.text);
                  if (amount != null) {
                    String category;
                    double signedAmount;
                    if (transactionKind == 'Purchase') {
                      signedAmount = -amount;
                      category = purchaseCategory;
                    } else {
                      signedAmount = amount;
                      category = 'Income';
                    }
                    await _svc.addTransaction(
                      amount: signedAmount,
                      type: signedAmount >= 0 ? 'income' : 'expense',
                      category: category,
                      date: DateTime.now(),
                      description: category,
                    );
                    Navigator.of(context).pop();
                  }
                },
                child: Text('OK'),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Groceries':
        return Icons.shopping_cart;
      case 'Transport':
        return Icons.directions_car;
      case 'Bills':
        return Icons.receipt;
      default:
        return Icons.category;
    }
  }

  /// Opens a dialog to let the user manually override “income” in Dashboard.
  void _editIncomeDialog(BuildContext context, double computedIncome) {
    final controller = TextEditingController(
      text:
          _manualIncome?.toStringAsFixed(0) ??
          computedIncome.toStringAsFixed(0),
    );

    showDialog<double>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          title: Text('Set Income'),
          content: TextFormField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Monthly Income',
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // cancel
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = double.tryParse(controller.text.trim());
                if (value != null) {
                  Navigator.of(context).pop(value);
                }
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    ).then((entered) {
      if (entered != null) {
        setState(() {
          _manualIncome = entered;
        });
        _svc.setDashboardIncome(entered).catchError((e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to save income: $e")),
          );
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton(
              onPressed: _addTransactionDialog,
              backgroundColor: kPrimaryColor,
              child: Icon(Icons.add, color: Colors.white),
            )
          : null,
      appBar: AppBar(
        centerTitle: true,
        title: Text('Home'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.green,
          labelColor: Colors.green,
          unselectedLabelColor: Colors.grey,
          indicatorWeight: 4,
          tabs: [
            Tab(text: "Person", icon: Icon(Icons.person)),
            Tab(text: "Card", icon: Icon(Icons.card_giftcard)),
            Tab(text: "Services", icon: Icon(Icons.design_services)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ─────────── PERSON TAB ───────────
          SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Summary",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),

                // ── Summary Row with Expanded cards ──
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _svc.transactionsStream(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(
                        'Error loading transactions: ${snapshot.error}',
                        style: TextStyle(color: Colors.red),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }
                    final docs = snapshot.data?.docs ?? [];

                    double computedIncome = 0;
                    double computedExpenses = 0;
                    for (var doc in docs) {
                      final data = doc.data();
                      final amt = (data['amount'] as num).toDouble();
                      if (amt >= 0) {
                        computedIncome += amt;
                      } else {
                        computedExpenses += amt;
                      }
                    }
                    final displayIncome = _manualIncome ?? computedIncome;
                    final displayExpenses = computedExpenses.abs();
                    final displayNet = displayIncome - displayExpenses;

                    return Row(
                      children: [
                        // Make each SummaryCard “flexible” so they can share the width
                        Expanded(
                          child: SummaryCard(
                            title: "Net",
                            value: "\$${displayNet.toStringAsFixed(0)}",
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _editIncomeDialog(context, computedIncome);
                            },
                            child: SummaryCard(
                              title: "Income",
                              value:
                                  "\$${displayIncome.toStringAsFixed(0)}" +
                                      (_manualIncome != null ? " (✎)" : ""),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: SummaryCard(
                            title: "Expenses",
                            value:
                                "\$${displayExpenses.toStringAsFixed(0)}",
                          ),
                        ),
                      ],
                    );
                  },
                ),

                SizedBox(height: 20),

                Text(
                  "Accounts",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),

                // ───────────── Editable Account Cards ─────────────
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _svc.accountsStream(),
                  builder: (context, acctSnapshot) {
                    if (acctSnapshot.hasError) {
                      return Text(
                        'Error loading accounts: ${acctSnapshot.error}',
                        style: TextStyle(color: Colors.red),
                      );
                    }
                    if (acctSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      // While loading, show two placeholders with “—”
                      return Row(
                        children: [
                          Expanded(
                            child: AccountCard(
                              icon: Icons.account_balance_wallet,
                              title: "Wallet",
                              amount: "—",
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: AccountCard(
                              icon: Icons.account_balance,
                              title: "Bank",
                              amount: "—",
                            ),
                          ),
                        ],
                      );
                    }

                    // Build a map: { 'wallet': 3500.0, 'bank': 3000.0, … }
                    final docs = acctSnapshot.data?.docs ?? [];
                    final Map<String, double> balances = {};
                    for (var doc in docs) {
                      final data = doc.data();
                      final bal = (data['balance'] as num).toDouble();
                      balances[doc.id] = bal;
                    }

                    // If no document exists yet for “wallet” or “bank”, default to 0.0
                    final walletBalance = balances['wallet'] ?? 0.0;
                    final bankBalance = balances['bank'] ?? 0.0;

                    return Row(
                      children: [
                        // ───────── EDITABLE “Wallet” ─────────
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _editAccountDialog(
                                context: context,
                                accountName: 'wallet',
                                currentBalance: walletBalance,
                              );
                            },
                            child: AccountCard(
                              icon: Icons.account_balance_wallet,
                              title: "Wallet",
                              amount:
                                  "\$${walletBalance.toStringAsFixed(0)}",
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        // ───────── EDITABLE “Bank” ─────────
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _editAccountDialog(
                                context: context,
                                accountName: 'bank',
                                currentBalance: bankBalance,
                              );
                            },
                            child: AccountCard(
                              icon: Icons.account_balance,
                              title: "Bank",
                              amount:
                                  "\$${bankBalance.toStringAsFixed(0)}",
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Recent Transactions",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => TransactionHistoryPage(),
                          ),
                        );
                      },
                      child: Text('View All'),
                    ),
                  ],
                ),
                SizedBox(height: 10),

                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _svc.transactionsStream(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(
                        'Error loading transactions: ${snapshot.error}',
                        style: TextStyle(color: Colors.red),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }
                    final docs = snapshot.data?.docs ?? [];
                    if (docs.isEmpty) {
                      return Center(child: Text('No transactions yet.'));
                    }
                    final previewDocs = docs.take(3).toList();
                    return Column(
                      children: previewDocs.map((doc) {
                        final data = doc.data();
                        final amount = (data['amount'] as num).toDouble();
                        final date = (data['date'] as Timestamp).toDate();
                        final formattedDate =
                            "${date.month}/${date.day}/${date.year}";
                        final category = data['category'] as String;
                        final icon = _iconForCategory(category);
                        return TransactionItem(
                          title: category,
                          date: formattedDate,
                          amount: (amount >= 0 ? "+" : "-") +
                              "\$${amount.abs().toStringAsFixed(2)}",
                          icon: icon,
                        );
                      }).toList(),
                    );
                  },
                ),

                SizedBox(height: 60),
              ],
            ),
          ),

          // ─────────── CARD TAB ───────────
          CardsTab(),

          // ─────────── SERVICES TAB ───────────
          ServicesTab(),
        ],
      ),
    );
  }

  /// Opens a dialog to edit either “wallet” or “bank” balance.
  void _editAccountDialog({
    required BuildContext context,
    required String accountName, // 'wallet' or 'bank'
    required double currentBalance,
  }) {
    final controller = TextEditingController(
      text: currentBalance.toStringAsFixed(0),
    );

    showDialog<double>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Set ${accountName[0].toUpperCase()}${accountName.substring(1)}  Balance',
          ),
          content: TextFormField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Balance',
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(), // cancel
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final value = double.tryParse(controller.text.trim());
                if (value != null) {
                  Navigator.of(dialogContext).pop(value);
                }
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    ).then((entered) {
      if (entered != null) {
        // Write the new balance back to Firestore
        _svc
            .setAccountBalance(accountName: accountName, balance: entered)
            .catchError((e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to save $accountName: $e")),
          );
        });
      }
    });
  }
}
