import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';

class MoistureCircularGauge extends StatelessWidget {
  final double moisture; // 0.0 to 1.0
  const MoistureCircularGauge({super.key, required this.moisture});

  @override
  Widget build(BuildContext context) {
    final pct = (moisture * 100).clamp(0, 100);
    Color color = AppColors.skyBlue;
    if (moisture < 0.2) color = AppColors.danger;
    else if (moisture > 0.45) color = AppColors.warning;

    return AspectRatio(
      aspectRatio: 1.0,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 0,
              centerSpaceRadius: 50,
              sections: [
                PieChartSectionData(
                  color: color,
                  value: pct.toDouble(),
                  radius: 12,
                  showTitle: false,
                ),
                PieChartSectionData(
                  color: color.withValues(alpha: 0.1),
                  value: 100 - pct.toDouble(),
                  radius: 12,
                  showTitle: false,
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${pct.round()}%',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
              ),
              const Text('Moisture', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

class WaterUsageChart extends StatelessWidget {
  const WaterUsageChart({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.7,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 20000,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                  if (value.toInt() >= 0 && value.toInt() < days.length) {
                    return SideTitleWidget(meta: meta, child: Text(days[value.toInt()], style: const TextStyle(fontSize: 10)));
                  }
                  return const SizedBox();
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [
            _makeGroupData(0, 12000),
            _makeGroupData(1, 15000),
            _makeGroupData(2, 0),
            _makeGroupData(3, 11000),
            _makeGroupData(4, 18000),
            _makeGroupData(5, 5000),
            _makeGroupData(6, 13000),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: AppColors.skyBlue,
          width: 14,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ],
    );
  }
}
