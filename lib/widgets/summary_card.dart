import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils/formatters.dart';
import 'progress_bar.dart';

class SummaryCard extends StatelessWidget {
  final String label;
  final double spent;
  final double budget;
  final String footerStart;
  final String footerEnd;

  const SummaryCard({
    super.key,
    required this.label,
    required this.spent,
    required this.budget,
    required this.footerStart,
    required this.footerEnd,
  });

  @override
  Widget build(BuildContext context) {
    const TextStyle lightText = TextStyle(color: Colors.white70);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: lightText),
          const SizedBox(height: 8),
          Text(
            formatQar(spent),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ProgressBar(
            value: budget == 0 ? 0 : spent / budget,
            color: Colors.white,
            backgroundColor: Colors.white24,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(footerStart, style: lightText),
              Text(footerEnd, style: lightText),
            ],
          ),
        ],
      ),
    );
  }
}
