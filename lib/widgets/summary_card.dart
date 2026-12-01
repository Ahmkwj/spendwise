import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils/formatters.dart';

class SummaryCard extends StatelessWidget {
  final String label;
  final double spent;
  final double budget;
  final String footerStart;
  final String footerEnd;
  final VoidCallback? onTap;

  const SummaryCard({
    super.key,
    required this.label,
    required this.spent,
    required this.budget,
    required this.footerStart,
    required this.footerEnd,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const lightText = TextStyle(color: Colors.white70);
    return Card.filled(
      color: AppColors.primary,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(label, style: lightText),
              Text(
                formatQar(spent),
                style: textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              LinearProgressIndicator(
                value: budget == 0 ? 0 : (spent / budget).clamp(0, 1),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: Colors.white,
                backgroundColor: Colors.white24,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(footerStart, style: lightText),
                  Text(footerEnd, style: lightText),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
