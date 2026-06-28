import 'package:flutter/material.dart';
import 'package:kashly/constants/colors.dart';
import 'package:kashly/components/budget_analysis_page.dart';
import 'package:kashly/components/savings_plan_page.dart';

/// A standalone "Services" tab widget that shows a list of services.
/// When the user taps a service, we push a new page onto the Navigator.
class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Step 1: Define your list of services. Each entry has:
    //   - title: String
    //   - icon: IconData
    //   - page: the Widget (screen) to push on tap
    final List<Map<String, dynamic>> services = [
      {
        'title': 'Budget Analysis',
        'icon': Icons.pie_chart,
        'page': const BudgetAnalysisPage(),
      },
      {
        'title': 'Savings Plan',
        'icon': Icons.show_chart,
        'page': const SavingsPlanPage(),
      },
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView.separated(
        itemCount: services.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final service = services[index];
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListTile(
              leading: Icon(
                service['icon'] as IconData,
                color: Theme.of(context).primaryColor,
                size: 28,
              ),
              title: Text(
                service['title'] as String,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => service['page'] as Widget),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
