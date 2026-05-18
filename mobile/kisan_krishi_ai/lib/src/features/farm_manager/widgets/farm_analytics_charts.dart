import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../models/farm_models.dart';

class ExpensePieChart extends StatelessWidget {
  final Map<String, double> breakdown;
  const ExpensePieChart({super.key, required this.breakdown});

  @override
  Widget build(BuildContext context) {
    if (breakdown.isEmpty) return const Center(child: Text('No data'));

    final colors = [
      AppColors.primaryGreen,
      AppColors.skyBlue,
      AppColors.gold,
      AppColors.soilBrown,
      Colors.purple,
      Colors.orange,
    ];

    return AspectRatio(
      aspectRatio: 1.3,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          sections: breakdown.entries.indexed.map((entry) {
            final index = entry.$1;
            final item = entry.$2;
            return PieChartSectionData(
              color: colors[index % colors.length],
              value: item.value,
              title: item.key,
              radius: 50,
              titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class ProfitTrendChart extends StatelessWidget {
  const ProfitTrendChart({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2.0,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: const [
                FlSpot(0, 10000),
                FlSpot(1, 15000),
                FlSpot(2, 12000),
                FlSpot(3, 22000),
                FlSpot(4, 18000),
                FlSpot(5, 30000),
              ],
              isCurved: true,
              color: AppColors.success,
              barWidth: 4,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: AppColors.success.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
