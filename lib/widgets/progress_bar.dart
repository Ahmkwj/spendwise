import 'package:flutter/material.dart';

import '../theme.dart';

class ProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final Color backgroundColor;

  const ProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.backgroundColor = AppColors.track,
  });

  @override
  Widget build(BuildContext context) {
    int filled = (value * 100).round();
    if (filled < 0) filled = 0;
    if (filled > 100) filled = 100;

    Widget bar = Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
    );

    Widget child;
    if (filled == 0) {
      child = const SizedBox();
    } else if (filled == 100) {
      child = bar;
    } else {
      child = Row(
        children: [
          Expanded(flex: filled, child: bar),
          Expanded(flex: 100 - filled, child: const SizedBox()),
        ],
      );
    }

    return Container(
      height: 10,
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(5),
      ),
      child: child,
    );
  }
}
