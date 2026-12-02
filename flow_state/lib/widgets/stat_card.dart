import 'package:flutter/material.dart';

import '../core/theme.dart';

/// A small card with a label, a big value and an optional footnote.
/// Used by Stats ("Total focus 3h 20m, ↑ 8% vs last week") and Insights.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.footnote,
    this.footnoteColor,
  });

  final String label;
  final String value;
  final String? footnote;
  final Color? footnoteColor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.bodyMedium),
            const SizedBox(height: 8),
            Text(value, style: text.headlineSmall),
            if (footnote != null) ...[
              const SizedBox(height: 4),
              Text(
                footnote!,
                style: text.bodySmall?.copyWith(
                  color: footnoteColor ?? AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
