import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/models/hour_point.dart';

class HourlyChart extends StatelessWidget {
  final List<HourPoint> points;
  const HourlyChart({super.key, required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'No hourly data available',
            style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ),
      );
    }

    // Sort points by time to ensure proper order
    final sortedPoints = List<HourPoint>.from(points)
      ..sort((a, b) => a.time.compareTo(b.time));

    final minX = 0.0;
    final maxX = (sortedPoints.length - 1).toDouble();
    double minY = double.infinity;
    double maxY = -double.infinity;
    final spots = <FlSpot>[];

    for (var i = 0; i < sortedPoints.length; i++) {
      final t = sortedPoints[i].tempC;
      if (t < minY) minY = t;
      if (t > maxY) maxY = t;
      spots.add(FlSpot(i.toDouble(), t));
    }

    // Handle case where all temperatures are the same
    if (minY == double.infinity || maxY == -double.infinity) {
      minY = 0;
      maxY = 10;
    }

    if (minY == maxY) {
      minY -= 2;
      maxY += 2;
    }

    // Pad Y range slightly for visuals
    final pad = (maxY - minY).abs() < 4 ? 2.0 : (maxY - minY) * 0.1;
    minY -= pad;
    maxY += pad;

    return SizedBox(
      height: 220,
      child: LineChart(
        LineChartData(
          minX: minX,
          maxX: maxX,
          minY: minY,
          maxY: maxY,
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: sortedPoints.length > 8
                    ? 2
                    : 1, // Adjust interval based on data density
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= sortedPoints.length)
                    return const SizedBox.shrink();
                  final dt = sortedPoints[idx].time;
                  final h = dt.hour.toString().padLeft(2, '0');
                  return Text(
                    '$h:00',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                interval: ((maxY - minY) / 4).clamp(1, 10),
                getTitlesWidget: (value, meta) => Text(
                  '${value.toStringAsFixed(0)}°',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Theme.of(context).colorScheme.primary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
