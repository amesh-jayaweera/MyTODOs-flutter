import 'package:flutter/material.dart';

import '../../domain/models/priority.dart';

/// Mirrors disabled `AssistChip` styling from `PriorityBadge.kt`.
class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final Priority priority;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color color = switch (priority) {
      Priority.HIGH => scheme.error,
      Priority.MED => scheme.tertiary,
      Priority.LOW => scheme.secondary,
    };

    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Material(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            priority.name,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}
