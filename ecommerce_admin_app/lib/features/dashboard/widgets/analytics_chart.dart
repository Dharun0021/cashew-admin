import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/order_provider.dart';

class AnalyticsChart extends StatelessWidget {
  const AnalyticsChart({Key? key}) : super(key: key);

  static const _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;
    final now = DateTime.now();

    // Build last 6 months buckets (oldest -> newest)
    final months = List.generate(6, (i) {
      final dt = DateTime(now.year, now.month - (5 - i), 1);
      return dt;
    });

    final totals = List<double>.filled(6, 0.0);
    for (final order in orders) {
      if (order.status.toLowerCase() == 'cancelled') continue;
      final dt = DateTime.tryParse(order.date);
      if (dt == null) continue;
      for (int i = 0; i < 6; i++) {
        if (dt.year == months[i].year && dt.month == months[i].month) {
          totals[i] += order.totalAmount;
          break;
        }
      }
    }

    final rawMax = totals.fold<double>(0.0, (a, b) => a > b ? a : b);
    final maxY = rawMax <= 0
        ? 5000.0
        : ((rawMax * 1.25) / 1000).ceil() * 1000.0;
    final interval = (maxY / 3).ceilToDouble();

    final spots = List.generate(
      6,
      (i) => FlSpot(i.toDouble(), totals[i]),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Sales Performance (Last 6 Months)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            _buildLegendItem('Revenue (₹)', AppColors.primary),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 280,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: interval,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: AppColors.border,
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= months.length) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        space: 8,
                        child: Text(
                          _monthNames[months[idx].month - 1],
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: interval,
                    reservedSize: 48,
                    getTitlesWidget: (value, meta) {
                      final label = value >= 1000
                          ? '₹${(value / 1000).toStringAsFixed(0)}K'
                          : '₹${value.toInt()}';
                      return Text(
                        label,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                          fontSize: 11,
                        ),
                        textAlign: TextAlign.right,
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: 5,
              minY: 0,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppColors.primary,
                  barWidth: 4,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppColors.primary.withOpacity(0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
