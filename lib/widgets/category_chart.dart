import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/category.dart';
import '../utils/formatters.dart';

class CategoryChart extends StatelessWidget {
  final Map<Category, double> amounts;

  const CategoryChart({super.key, required this.amounts});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 16,
      children: [
        SizedBox(
          width: 110,
          height: 110,
          child: PieChart(
            PieChartData(
              startDegreeOffset: -90,
              sectionsSpace: 2,
              centerSpaceRadius: 30,
              sections: [
                for (final entry in amounts.entries)
                  PieChartSectionData(
                    value: entry.value,
                    color: entry.key.color,
                    radius: 22,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(
            spacing: 6,
            children: [
              for (final entry in amounts.entries)
                Row(
                  spacing: 8,
                  children: [
                    Icon(Icons.circle, size: 10, color: entry.key.color),
                    Expanded(child: Text(entry.key.name)),
                    Text(formatQar(entry.value)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
