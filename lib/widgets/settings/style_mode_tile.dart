import 'package:flutter/material.dart';

import '../../core/colors.dart';
import '../../core/liquid_glass.dart';
import '../../core/text_styles.dart';
import '../common_widgets.dart';

class StyleModeTile extends StatelessWidget {
  const StyleModeTile({
    super.key,
    required this.enabled,
    required this.level,
    required this.transparency,
    required this.onChanged,
    required this.onLevelChanged,
    required this.onTransparencyChanged,
  });

  final bool enabled;
  final int level;
  final int transparency;
  final ValueChanged<bool> onChanged;
  final ValueChanged<int> onLevelChanged;
  final ValueChanged<int> onTransparencyChanged;

  @override
  Widget build(BuildContext context) {
    final sanitizedLevel = sanitizeLiquidGlassLevel(level);
    final sanitizedTransparency = sanitizeLiquidGlassTransparency(transparency);
    return GlassSurface(
      radius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: enabled
                        ? const [Color(0xFFFFFFFF), Color(0xFFBCE9FF)]
                        : const [AppColors.cardLight, AppColors.cardSoft],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
                child: Icon(
                  Icons.blur_on_rounded,
                  color: enabled ? AppColors.background : Colors.white70,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text('Liquid Glass', style: AppText.section)),
              Switch.adaptive(
                value: enabled,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.green.withValues(alpha: 0.62),
                onChanged: onChanged,
              ),
            ],
          ),
          AnimatedSettingsPanel(
            visible: enabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Realistis', style: AppText.micro),
                    const Spacer(),
                    Text(
                      liquidGlassLevelLabel(sanitizedLevel),
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.green,
                    inactiveTrackColor: Colors.white.withValues(alpha: 0.24),
                    thumbColor: Colors.white,
                    overlayColor: AppColors.green.withValues(alpha: 0.14),
                    trackHeight: 5,
                  ),
                  child: Slider(
                    min: minLiquidGlassLevel.toDouble(),
                    max: maxLiquidGlassLevel.toDouble(),
                    divisions: maxLiquidGlassLevel - minLiquidGlassLevel,
                    value: sanitizedLevel.toDouble(),
                    onChanged: (value) =>
                        onLevelChanged(sanitizeLiquidGlassLevel(value)),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('Transparansi', style: AppText.micro),
                    const Spacer(),
                    Text(
                      liquidGlassTransparencyLabel(sanitizedTransparency),
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.green,
                    inactiveTrackColor: Colors.white.withValues(alpha: 0.24),
                    thumbColor: Colors.white,
                    overlayColor: AppColors.green.withValues(alpha: 0.14),
                    trackHeight: 5,
                  ),
                  child: Slider(
                    min: minLiquidGlassTransparency.toDouble(),
                    max: maxLiquidGlassTransparency.toDouble(),
                    divisions:
                        maxLiquidGlassTransparency - minLiquidGlassTransparency,
                    value: sanitizedTransparency.toDouble(),
                    onChanged: (value) => onTransparencyChanged(
                      sanitizeLiquidGlassTransparency(value),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
