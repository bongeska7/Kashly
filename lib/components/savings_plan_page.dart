// lib/components/savings_plan_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:kashly/constants/colors.dart';
import 'package:kashly/firestore_service.dart';

/// A StatefulWidget (with its own _SavingsPlanPageState) so we can listen
/// to Firestore in real time.
class SavingsPlanPage extends StatefulWidget {
  const SavingsPlanPage({super.key});

  @override
  State<SavingsPlanPage> createState() => _SavingsPlanPageState();
}

class _SavingsPlanPageState extends State<SavingsPlanPage> {
  @override
  Widget build(BuildContext context) {
    final _svc = FirestoreService();
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Savings Plan"),
        backgroundColor: kPrimaryColor,
        elevation: 0,
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          // 1) Subscribe to the “savingsPlans” collection under the current user
          stream: _svc.savingsPlansStream(),
          builder: (context, snapshot) {
            // 2) If there was an error reading Firestore:
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    "Error loading savings plans:\n${snapshot.error}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              );
            }

            // 3) While Firestore is still loading:
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data?.docs ?? [];

            // 4) If there are no documents in “savingsPlans” → show placeholder
            if (docs.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    "You don’t have a Savings plan yet.\n\n"
                    "Create one in Firestore under:\n"
                    "users/{uid}/savingsPlans → { title, targetAmount, currentAmount, dueDate }\n\n"
                    "Then revisit this page to see your progress.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              );
            }

            // 5) We have at least one document; read the FIRST plan only.
            final docData = docs.first.data();
            final String title = (docData['title'] as String?) ?? "My Plan";
            final double targetAmount =
                (docData['targetAmount'] as num).toDouble();
            final double currentAmount =
                (docData['currentAmount'] as num).toDouble();
            final Timestamp ts = docData['dueDate'] as Timestamp;
            final DateTime dueDate = ts.toDate();

            // 6) Compute progress, days left, and recommended monthly savings:
            final double percentComplete = (currentAmount / targetAmount).clamp(
              0.0,
              1.0,
            );

            final int daysLeft =
                (dueDate.isAfter(now)) ? dueDate.difference(now).inDays : 0;
            final double remaining = (targetAmount - currentAmount).clamp(
              0.0,
              targetAmount,
            );
            final double recommendedDaily =
                (daysLeft > 0) ? (remaining / daysLeft) : 0.0;
            final double recommendedThisMonth = recommendedDaily * daysLeft;

            // 7) Define milestones at 60%, 80%, and 100% of the target:
            final List<double> milestoneTargets = [
              targetAmount * 0.6,
              targetAmount * 0.8,
              targetAmount,
            ];

            // ─────────────────────────────────────────────────────
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                // ─── Circular Progress + “X%” + “Saved” ───────────
                Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 160,
                        height: 160,
                        child: CircularProgressIndicator(
                          value: percentComplete,
                          strokeWidth: 12,
                          backgroundColor: kPrimaryColor.withOpacity(0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            kPrimaryColor,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "${(percentComplete * 100).toStringAsFixed(0)}%",
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Saved",
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ─── “\$current / \$target” ───────────────────────
                Center(
                  child: Text(
                    "\$${currentAmount.toStringAsFixed(0)} / \$${targetAmount.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // ─── Monthly Target Card (“Save \$X this month”) ───
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: kPrimaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: const Icon(
                            Icons.calendar_today,
                            color: kPrimaryColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Monthly Target",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "Save \$${recommendedThisMonth.toStringAsFixed(0)} this month",
                                style: const TextStyle(fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "$daysLeft days left",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ─── Milestones ───────────────────────────────────
                const Text(
                  "Milestones",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children:
                        milestoneTargets.map((target) {
                          final bool reached = currentAmount >= target;
                          return Column(
                            children: [
                              ListTile(
                                leading: Icon(
                                  reached
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color: reached ? Colors.green : Colors.grey,
                                ),
                                title: Text(
                                  "\$${target.toStringAsFixed(0)} Milestone",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color:
                                        reached
                                            ? Colors.black
                                            : Colors.grey[800],
                                  ),
                                ),
                                subtitle:
                                    reached
                                        ? const Text("Reached!")
                                        : Text(
                                          "Need \$${(target - currentAmount).toStringAsFixed(0)} more",
                                        ),
                              ),
                              if (target != milestoneTargets.last)
                                const Divider(height: 1),
                            ],
                          );
                        }).toList(),
                  ),
                ),
                const SizedBox(height: 24),

                // ─── Action Steps (static recommendations) ────────
                const Text(
                  "Action Steps",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                const Card(
                  margin: EdgeInsets.zero,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.check_circle_outline,
                          color: kPrimaryColor,
                        ),
                        title: Text("Automate savings transfer"),
                        subtitle: Text(
                          "Set up automatic transfers each month.",
                        ),
                      ),
                      Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.subscriptions,
                          color: kPrimaryColor,
                        ),
                        title: Text("Review subscriptions"),
                        subtitle: Text(
                          "Cancel or downgrade unused services to save an extra \$50.",
                        ),
                      ),
                      Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.restaurant_menu,
                          color: kPrimaryColor,
                        ),
                        title: Text("Meal prep for the week"),
                        subtitle: Text(
                          "Plan groceries to cut impulsive buying and save ~\$30.",
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}
