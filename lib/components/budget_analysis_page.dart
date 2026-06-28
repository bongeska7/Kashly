// lib/pages/budget_analysis_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kashly/components/summary_card.dart';
import 'package:kashly/components/spending_chart.dart';
import 'package:kashly/constants/colors.dart';
import 'package:kashly/firestore_service.dart';

class BudgetAnalysisPage extends StatefulWidget {
  const BudgetAnalysisPage({super.key});

  @override
  State<BudgetAnalysisPage> createState() => _BudgetAnalysisPageState();
}

class _BudgetAnalysisPageState extends State<BudgetAnalysisPage> {
  final FirestoreService _svc = FirestoreService();

  // ────────────────────────────────────────────────────────────────────────────
  // NOTE: We only introduce this to read the “dashboardIncome” that was saved
  // on the MainDashboard page. Everything else below remains unchanged.
  double? _dashboardIncome;

  @override
  void initState() {
    super.initState();
    _loadDashboardIncome();
  }

  Future<void> _loadDashboardIncome() async {
    try {
      final saved = await _svc.getDashboardIncome();
      if (mounted) {
        setState(() {
          _dashboardIncome = saved; 
        });
      }
    } catch (_) {
      // Ignore errors
    }
  }
  // ────────────────────────────────────────────────────────────────────────────

  DateTime _startOfMonth(DateTime date) => DateTime(date.year, date.month, 1);
  DateTime _startOfNextMonth(DateTime date) =>
      (date.month < 12)
          ? DateTime(date.year, date.month + 1, 1)
          : DateTime(date.year + 1, 1, 1);

  String _monthName(int month) {
    const names = [
      'January','February','March','April','May','June',
      'July','August','September','October','November','December'
    ];
    return names[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final start = _startOfMonth(now);
    final end = _startOfNextMonth(now);
    final monthLabel = "${_monthName(start.month)} ${start.year}";
    final period = "${start.year}-${start.month.toString().padLeft(2, '0')}";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Budget Analysis"),
        elevation: 0,
        backgroundColor: kPrimaryColor,
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _svc.monthlyTransactionsStream(start: start, end: end),
          builder: (context, txSnapshot) {
            if (txSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (txSnapshot.hasError) {
              return Center(child: Text("Error: ${txSnapshot.error}"));
            }

            final txDocs = txSnapshot.data?.docs ?? [];

            // ───────────── Compute only expenses from transactions ─────────────
            double computedExpenses = 0;
            final Map<String, double> categorySums = {
              'Groceries': 0,
              'Transport': 0,
              'Bills': 0,
              'Other': 0,
            };

            for (var doc in txDocs) {
              final data = doc.data();
              final amt = (data['amount'] as num).toDouble();
              if (amt < 0) {
                computedExpenses += amt; // negative
                final cat = (data['category'] as String?) ?? 'Other';
                if (categorySums.containsKey(cat)) {
                  categorySums[cat] = categorySums[cat]! + amt.abs();
                } else {
                  categorySums['Other'] = categorySums['Other']! + amt.abs();
                }
              }
            }

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _svc.budgetsStream(period: period),
              builder: (context, bdSnapshot) {
                if (bdSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (bdSnapshot.hasError) {
                  return Center(child: Text("Error: ${bdSnapshot.error}"));
                }

                // ───────────── Find saved budget (“Total”) for this period, if any ─────────────
                double? savedBudget;
                for (var doc in bdSnapshot.data?.docs ?? []) {
                  final data = doc.data();
                  if ((data['category'] as String?) == 'Total') {
                    savedBudget = (data['limit'] as num).toDouble();
                    break;
                  }
                }

                // ───────────── Decide which “income” to display: 
                // 1) If user manually set on Dashboard, use _dashboardIncome 
                // 2) Else if saved budget exists (you may have saved it earlier here), use that 
                // 3) Otherwise default to 0.0
                final displayIncome = 
                    _dashboardIncome 
                    ?? savedBudget 
                    ?? 0.0;

                final displayExpenses = computedExpenses.abs();
                final displayNet = displayIncome - displayExpenses;
                // ─────────────────────────────────────────────────────────────────────────

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  children: [
                    // ───────────── Header with Gradient ─────────────
                    Container(
                      width: double.infinity,
                      height: 140, // unchanged
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          colors: [kPrimaryColor, kPrimaryColor.withOpacity(0.7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              monthLabel,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // ───────── “Net” instead of “Balance” ─────────
                            Text(
                              "\$${displayNet.toStringAsFixed(0)} Net",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // ───────── Show income/expenses side by side ─────────
                            Text(
                              "Income: \$${displayIncome.toStringAsFixed(0)}   Expenses: \$${displayExpenses.toStringAsFixed(0)}",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ───────────── Spending Overview ───────────────────
                    const Text(
                      "Spending Overview",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                        child: SizedBox(
                          height: 500, // unchanged
                          child: SpendingChart(
                            categoryData: categorySums,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ───────────── Insights & Tips ────────────────────
                    const Text(
                      "Insights & Tips",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    const Card(
                      margin: EdgeInsets.zero,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(Icons.lightbulb_outline, color: kPrimaryColor),
                            title: Text(
                              "You spent 20% more on groceries than last month.\nConsider meal planning to save.",
                            ),
                          ),
                          Divider(height: 1),
                          ListTile(
                            leading: Icon(Icons.shopping_bag_outlined, color: kPrimaryColor),
                            title: Text(
                              "Your transport costs are down by \$50—keep using public transit.",
                            ),
                          ),
                          Divider(height: 1),
                          ListTile(
                            leading: Icon(Icons.savings, color: kPrimaryColor),
                            title: Text(
                              "Automatic transfers could help you save \$200/month effortlessly.",
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
