import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import '../theme/tariqak_colors.dart';

class StepperNode {
  const StepperNode({required this.label, required this.icon, this.time});
  final String label;
  final IconData icon;
  final String? time;
}

class StatusStepper extends StatelessWidget {
  const StatusStepper({
    super.key,
    required this.steps,
    required this.currentIndex,
  });

  final List<StepperNode> steps;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          final stepIdx = i ~/ 2;
          final done = stepIdx < currentIndex;
          return Expanded(
            child: Container(
              height: 3,
              margin: const EdgeInsets.only(bottom: 24),
              color: done ? c.successGreen : c.border,
            ),
          );
        }
        final idx = i ~/ 2;
        final done = idx < currentIndex;
        final active = idx == currentIndex;
        final node = steps[idx];
        final color = done
            ? c.successGreen
            : active
                ? c.electricBlue
                : c.textSecondary.withValues(alpha: 0.45);
        return SizedBox(
          width: 68,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (done || active) ? color.withValues(alpha: 0.14) : c.surfaceElevated,
                  border: Border.all(color: color, width: active ? 2 : 1.2),
                ),
                child: Icon(done ? Icons.check : node.icon, size: 17, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                node.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionSm(active || done ? c.textPrimary : c.textSecondary)
                    .copyWith(fontWeight: active ? FontWeight.w700 : FontWeight.w500, fontSize: 11),
              ),
              if (node.time != null)
                Text(
                  node.time!,
                  style: AppTypography.captionSm(c.textSecondary).copyWith(fontSize: 10),
                ),
            ],
          ),
        );
      }),
    );
  }
}
