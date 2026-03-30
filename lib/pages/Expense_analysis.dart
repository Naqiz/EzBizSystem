import 'package:flutter/material.dart';

import 'package:fl_chart/fl_chart.dart';
import '../models/local_transaction.dart';

class ExpenseAnalysisPage extends StatelessWidget {
  final List<Transaction> transactions;

  const ExpenseAnalysisPage({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final expenses = transactions.where((tx) => tx.type == 'Expenses').toList();
    double totalExpense = expenses.fold(0, (sum, tx) => sum + tx.amount);

    // Grouping logic for the chart and list
    double foodAmount = expenses.where((tx) => tx.category == 'Food').fold(0, (s, tx) => s + tx.amount);
    double billsAmount = expenses.where((tx) => tx.category == 'Bills').fold(0, (s, tx) => s + tx.amount);
    double transportAmount = expenses.where((tx) => tx.category == 'Transport').fold(0, (s, tx) => s + tx.amount);
    double shoppingAmount = expenses.where((tx) => tx.category == 'Shopping').fold(0, (s, tx) => s + tx.amount);

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF8F8F8),
      appBar: AppBar(
        title: Text(
          'Expenses',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Donut Chart
            SizedBox(
              height: 280,
              child: Stack(
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 4,
                      centerSpaceRadius: 85,
                      sections: [
                        PieChartSectionData(
                          color: const Color(0xFFFF5252),
                          value: foodAmount > 0 ? foodAmount : 0.1,
                          radius: 20,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          color: isDark ? Colors.grey.shade800 : const Color(0xFF2D2D2D),
                          value: billsAmount > 0 ? billsAmount : 0.1,
                          radius: 20,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          color: Colors.amber,
                          value: transportAmount > 0 ? transportAmount : 0.1,
                          radius: 20,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          color: Colors.blueAccent,
                          value: shoppingAmount > 0 ? shoppingAmount : 0.1,
                          radius: 20,
                          showTitle: false,
                        ),
                      ],
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Spent So Far',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'RM ${totalExpense.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF2D2D2D),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            // Category List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  _buildCategoryItem(
                    context,
                    icon: Icons.restaurant,
                    label: 'Food',
                    amount: foodAmount,
                    color: const Color(0xFFFF5252),
                  ),
                  _buildCategoryItem(
                    context,
                    icon: Icons.receipt_long,
                    label: 'Bills',
                    amount: billsAmount,
                    color: isDark ? Colors.grey.shade400 : const Color(0xFF2D2D2D),
                  ),
                  _buildCategoryItem(
                    context,
                    icon: Icons.directions_bus,
                    label: 'Transportation',
                    amount: transportAmount,
                    color: Colors.amber,
                  ),
                  _buildCategoryItem(
                    context,
                    icon: Icons.shopping_bag,
                    label: 'Shopping',
                    amount: shoppingAmount,
                    color: Colors.blueAccent,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required double amount,
    required Color color,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.5) : Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF2D2D2D),
              ),
            ),
          ),
          Text(
            'RM ${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF2D2D2D),
            ),
          ),
        ],
      ),
    );
  }
}
