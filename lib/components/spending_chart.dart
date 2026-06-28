// lib/components/spending_chart.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kashly/constants/colors.dart';

/// A pie chart that displays spending breakdown by category.
/// Expects [categoryData] to be a map from category name → total spent (positive number).
/// Any categories with zero value will be omitted.
class SpendingChart extends StatelessWidget {
  /// Map from category (e.g. "Groceries", "Transport", "Bills", "Other") to a positive value.
  final Map<String, double> categoryData;

  const SpendingChart({super.key, required this.categoryData});

  @override
  Widget build(BuildContext context) {
    // If there's no data, display a placeholder text.
    if (categoryData.isEmpty || categoryData.values.every((v) => v == 0)) {
      return const Center(
        child: Text(
          'No spending data for this month.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    // Build PieChartSectionData for each category
    final sections = _buildChartSections();

    return Padding(
      padding: const EdgeInsets.all(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Spending Breakdown',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 60,
                  startDegreeOffset: -90,
                  sections: sections,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Legends row by row
          for (var entry in categoryData.entries)
            _buildLegendRow(
              _iconForCategory(entry.key),
              entry.key,
              _colorForCategory(entry.key),
            ),
        ],
      ),
    );
  }

  /// Build a section for each category, proportionally using the sum of all values.
  List<PieChartSectionData> _buildChartSections() {
    final total = categoryData.values.fold<double>(0, (sum, v) => sum + v);
    final List<PieChartSectionData> list = [];
    categoryData.forEach((category, value) {
      if (value <= 0) return; // skip zero or negative
      final percentage = (value / total) * 100;
      list.add(
        PieChartSectionData(
          value: value,
          title: '${percentage.toStringAsFixed(0)}%',
          color: _colorForCategory(category),
          radius: 60,
          titleStyle: const TextStyle(color: Colors.white, fontSize: 14),
        ),
      );
    });
    return list;
  }

  /// Returns a consistent color for each category.
  Color _colorForCategory(String category) {
    switch (category) {
      case 'Groceries':
        return Colors.teal;
      case 'Transport':
        return Colors.deepPurple;
      case 'Bills':
        return Colors.orange;
      default:
        return Colors.grey; // “Other” or unknown
    }
  }

  /// Returns a matching icon for each category.
  IconData _iconForCategory(String category) {
    switch (category) {
      case 'Groeries':
        return Icons.fastfood;
      case 'Transport':
        return Icons.directions_car;
      case 'Bills':
        return Icons.home;
      default:
        return Icons.category;
    }
  }

  /// Builds a legend row: icon + label in the category’s color.
  Widget _buildLegendRow(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
