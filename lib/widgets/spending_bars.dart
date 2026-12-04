import 'package:flutter/material.dart';

import '../theme.dart';

class SpendingBars extends StatelessWidget {
  final List<String> labels;
  final List<double> values;

  const SpendingBars({super.key, required this.labels, required this.values});

  @override
  Widget build(BuildContext context) {
    double maxValue = 1;
    for (double value in values) {
      if (value > maxValue) {
        maxValue = value;
      }
    }

    List<Widget> bars = [];
    for (int i = 0; i < values.length; i++) {
      bars.add(
        Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: 18,
              height: values[i] / maxValue * 100,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 6),
            Text(labels[i], style: const TextStyle(fontSize: 12)),
          ],
        ),
      );
    }

    return SizedBox(
      height: 130,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: bars,
      ),
    );
  }
}
