import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';

class SoilHealthGauge extends StatelessWidget {
  final int score;
  const SoilHealthGauge({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    Color gaugeColor;
    if (score >= 75) gaugeColor = AppColors.success;
    else if (score >= 55) gaugeColor = AppColors.warning;
    else gaugeColor = AppColors.danger;

    return AspectRatio(
      aspectRatio: 1.5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              startDegreeOffset: 180,
              sectionsSpace: 0,
              centerSpaceRadius: 60,
              sections: [
                PieChartSectionData(
                  color: gaugeColor,
                  value: score.toDouble(),
                  title: '',
                  radius: 20,
                  showTitle: false,
                ),
                PieChartSectionData(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  value: 100 - score.toDouble(),
                  title: '',
                  radius: 20,
                  showTitle: false,
                ),
                // Hide bottom half
                PieChartSectionData(
                  color: Colors.transparent,
                  value: 100,
                  title: '',
                  radius: 20,
                  showTitle: false,
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: gaugeColor,
                    ),
              ),
              Text(
                'Health Score',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class NpkBarChart extends StatelessWidget {
  final double n;
  final double p;
  final double k;

  const NpkBarChart({
    super.key,
    required this.n,
    required this.p,
    required this.k,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.6,
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: 250,
            barTouchData: BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const style = TextStyle(fontWeight: FontWeight.bold, fontSize: 14);
                    String text;
                    switch (value.toInt()) {
                      case 0:
                        text = 'N';
                        break;
                      case 1:
                        text = 'P';
                        break;
                      case 2:
                        text = 'K';
                        break;
                      default:
                        text = '';
                        break;
                    }
                    return SideTitleWidget(meta: meta, child: Text(text, style: style));
                  },
                ),
              ),
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) => FlLine(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: [
              _makeGroupData(0, n, AppColors.primaryGreen),
              _makeGroupData(1, p, AppColors.warning),
              _makeGroupData(2, k, AppColors.lightGreen),
            ],
          ),
        ),
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 22,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 250,
            color: color.withValues(alpha: 0.1),
          ),
        ),
      ],
    );
  }
}

class PhScaleIndicator extends StatelessWidget {
  final double ph;
  const PhScaleIndicator({super.key, required this.ph});

  @override
  Widget build(BuildContext context) {
    // Normal range: 6.0 - 7.5
    final double position = (ph.clamp(0.0, 14.0)) / 14.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Acidic (அமிலம்)', style: TextStyle(fontSize: 10, color: Colors.red[700])),
            Text('Neutral', style: TextStyle(fontSize: 10, color: Colors.green[700])),
            Text('Alkaline (காரம்)', style: TextStyle(fontSize: 10, color: Colors.blue[700])),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          children: [
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [Colors.red, Colors.orange, Colors.green, Colors.blue, Colors.purple],
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                return Padding(
                  padding: EdgeInsets.only(left: (constraints.maxWidth - 10) * position),
                  child: Container(
                    width: 4,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: Colors.black54, width: 0.5),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            'pH: ${ph.toStringAsFixed(1)}',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
        ),
      ],
    );
  }
}
