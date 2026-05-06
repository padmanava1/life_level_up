import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ProteinBarChart extends StatelessWidget {
  final List<({String dateKey, int proteinG})> data;
  final bool isThirtyDay;

  const ProteinBarChart({
    super.key,
    required this.data,
    required this.isThirtyDay,
  });

  String _label(int index) {
    if (index < 0 || index >= data.length) return '';
    final date = DateTime.parse(data[index].dateKey);
    if (isThirtyDay) return '${date.day}';
    const abbr = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    return abbr[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final maxRaw =
        data.fold(0, (m, e) => e.proteinG > m ? e.proteinG : m).toDouble();
    final effectiveMax =
        maxRaw == 0 ? 150.0 : (maxRaw * 1.2).clamp(150.0, double.infinity).ceilToDouble();

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          maxY: effectiveMax,
          alignment: BarChartAlignment.spaceAround,
          barGroups: data.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value.proteinG.toDouble(),
                  color: AppColors.planner,
                  width: isThirtyDay ? 6.0 : 14.0,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }).toList(),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: 120,
                color: AppColors.textMuted,
                strokeWidth: 1,
                dashArray: [4, 4],
                label: HorizontalLineLabel(
                  show: true,
                  labelResolver: (_) => '120g goal',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.textMuted),
                  alignment: Alignment.topRight,
                ),
              ),
            ],
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (isThirtyDay &&
                      idx % 10 != 0 &&
                      idx != data.length - 1) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(_label(idx), style: AppTextStyles.labelSmall),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (value, meta) {
                  if (value == 0 || value != value.roundToDouble()) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    '${value.toInt()}g',
                    style: AppTextStyles.labelSmall,
                    textAlign: TextAlign.right,
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.surfaceAlt,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: false),
        ),
      ),
    );
  }
}
