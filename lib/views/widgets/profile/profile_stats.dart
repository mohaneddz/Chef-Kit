import 'package:chefkit/common/constants.dart';
import 'package:flutter/material.dart';

/// Counts such as recipes and followers, side by side.
class ProfileStats extends StatelessWidget {
  final Map<String, int> counts;

  const ProfileStats(this.counts, {super.key});

  static String _short(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return '$count';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: label, value: count) in counts.entries)
          Expanded(
            child: MergeSemantics(
              child: Column(
                children: [
                  Text(
                    _short(count),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: context.mutedText),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
