import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/price_point.dart';

/// Graphique d'évolution du prix de marché (courbe lissée + dégradé sous la
/// courbe). S'appuie sur fl_chart. La couleur d'accent suit le type Pokémon.
class PriceHistoryChart extends StatelessWidget {
  const PriceHistoryChart({
    super.key,
    required this.history,
    required this.accent,
  });

  final List<PricePoint> history;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (history.length < 2) {
      return const SizedBox(
        height: 180,
        child: Center(
          child: Text(
            'Historique de prix indisponible',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final spots = <FlSpot>[
      for (var i = 0; i < history.length; i++)
        FlSpot(i.toDouble(), history[i].value),
    ];

    final minY = history.minValue * 0.9;
    final maxY = history.maxValue * 1.1;
    final change = history.changePercent;
    final isUp = change >= 0;
    final changeColor = isUp ? AppColors.success : AppColors.danger;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${history.last.value.toStringAsFixed(2)} €',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: changeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${isUp ? '▲' : '▼'} ${change.abs().toStringAsFixed(1)} %',
                style: TextStyle(
                  color: changeColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              minY: minY,
              maxY: maxY,
              gridData: const FlGridData(show: false),
              titlesData: _titles(),
              borderData: FlBorderData(show: false),
              lineTouchData: _touchData(),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: accent,
                  barWidth: 3,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        accent.withValues(alpha: 0.30),
                        accent.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  FlTitlesData _titles() {
    return FlTitlesData(
      leftTitles: const AxisTitles(
        sideTitles: SideTitles(showTitles: false),
      ),
      topTitles: const AxisTitles(
        sideTitles: SideTitles(showTitles: false),
      ),
      rightTitles: const AxisTitles(
        sideTitles: SideTitles(showTitles: false),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: (history.length / 3).floorToDouble().clamp(1, 999).toDouble(),
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index < 0 || index >= history.length) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                DateFormat('dd/MM').format(history[index].date),
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 10,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  LineTouchData _touchData() {
    return LineTouchData(
      touchTooltipData: LineTouchTooltipData(
        getTooltipColor: (_) => AppColors.surfaceOverlay,
        getTooltipItems: (spots) => spots.map((spot) {
          final point = history[spot.x.toInt()];
          return LineTooltipItem(
            '${point.value.toStringAsFixed(2)} €\n',
            const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            children: [
              TextSpan(
                text: DateFormat('dd MMM').format(point.date),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
