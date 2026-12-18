import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum StatusBadgeTone { success, warning, danger, neutral }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusBadgeTone.neutral,
  });

  final String label;
  final StatusBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      StatusBadgeTone.success => (AppColors.mint, AppColors.forestGreen),
      StatusBadgeTone.warning => (AppColors.creamOrange, AppColors.warmOrange),
      StatusBadgeTone.danger => (AppColors.dangerSoft, AppColors.danger),
      StatusBadgeTone.neutral => (AppColors.background, AppColors.secondaryText),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
