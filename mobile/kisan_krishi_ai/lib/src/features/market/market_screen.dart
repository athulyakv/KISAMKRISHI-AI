import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/localization/app_strings.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_scaffold.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  static const routePath = '/market';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = <FlSpot>[
      const FlSpot(0, 2100),
      const FlSpot(1, 2120),
      const FlSpot(2, 2080),
      const FlSpot(3, 2200),
      const FlSpot(4, 2260),
      const FlSpot(5, 2240),
      const FlSpot(6, 2320),
    ];

    final s = ref.watch(stringsProvider);
    return GradientScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(s.t('market_intelligence')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        children: [
          GlassCard(
            child: Row(
              children: [
                const Icon(Icons.currency_rupee_rounded, color: AppColors.gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.t('kambu_price'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  '₹2,320/qtl',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('trend_7day'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: LineChart(
                    LineChartData(
                      minY: 2000,
                      maxY: 2400,
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: points,
                          isCurved: true,
                          color: AppColors.primaryGreen,
                          barWidth: 4,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                AppColors.lightGreen.withValues(alpha: 0.35),
                                Colors.transparent,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'AI prediction (stub): Best day to sell in 3 days • expected +4.5%',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.25,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.74),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('nearby_markets'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                const _MarketRow(name: 'Salem Mandi', km: 18, price: 2320),
                const Divider(height: 22),
                const _MarketRow(name: 'Erode Market', km: 42, price: 2280),
                const Divider(height: 22),
                const _MarketRow(name: 'Namakkal Mandi', km: 34, price: 2350),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketRow extends ConsumerWidget {
  const _MarketRow({required this.name, required this.km, required this.price});
  final String name;
  final int km;
  final int price;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text('${km} ${ref.watch(stringsProvider).t('km_away')}', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
            ],
          ),
        ),
        Text('₹$price/qtl', style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(width: 6),
        const Icon(Icons.chevron_right_rounded),
      ],
    );
  }
}

