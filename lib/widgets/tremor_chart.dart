import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/panic_event.dart';

class TremorChart extends StatelessWidget {
  const TremorChart({
    super.key,
    required this.events,
  });

  final List<PanicEvent> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('Grafik icin veri yok.')),
      );
    }

    final points = events
        .take(20)
        .toList()
        .reversed
        .toList()
        .asMap()
        .entries
        .map((entry) => FlSpot(entry.key.toDouble(), entry.value.peakMagnitude))
        .toList();

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minY: 0,
          gridData: const FlGridData(show: true),
          titlesData: const FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: points,
              isCurved: true,
              barWidth: 3,
              color: const Color(0xFF0A4D68),
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0xFF0A4D68).withValues(alpha: 0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
