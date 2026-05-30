import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class VitalityTierBadge extends StatelessWidget {
  const VitalityTierBadge({
    super.key,
    required this.tier,
    this.showLabel = true,
    this.size = 14,
  });

  final String tier;
  final bool showLabel;
  final double size;

  Color get _tierColor => switch (tier.toLowerCase()) {
        'blue' => AppColors.vitalityBlue,
        'bronze' => AppColors.vitalityBronze,
        'silver' => AppColors.vitalitySilver,
        'gold' => AppColors.vitalityGoldTier,
        'diamond' => AppColors.vitalityDiamondTier,
        _ => AppColors.vitalityBlue,
      };

  IconData get _tierIcon => switch (tier.toLowerCase()) {
        'diamond' => Icons.diamond,
        'gold' || 'silver' || 'bronze' => Icons.military_tech,
        _ => Icons.shield,
      };

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(_tierIcon, color: _tierColor, size: size * 1.4),
        if (showLabel) ...[
          const SizedBox(width: 4),
          Text(
            'Vitality $tier',
            style: TextStyle(
              color: _tierColor,
              fontSize: size,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}
