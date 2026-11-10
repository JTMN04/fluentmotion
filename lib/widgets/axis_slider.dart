import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class AxisSlider extends StatelessWidget {
  const AxisSlider({
    super.key,
    required this.axis,
    required this.value,
    required this.onChanged,
    this.min = -180,
    this.max = 180,
    this.unit = '°',
  });

  final String axis;
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          SizedBox(width: 28, child: Text(axis, style: AppText.label)),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 1.5,
                activeTrackColor: AppColors.ink,
                inactiveTrackColor: AppColors.rule,
                thumbColor: AppColors.copper,
                overlayShape: SliderComponentShape.noOverlay,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 7,
                  elevation: 0,
                  pressedElevation: 0,
                ),
              ),
              child: Slider(
                min: min,
                max: max,
                value: value.clamp(min, max),
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 68,
            child: Text(
              '${value.round()}$unit',
              textAlign: TextAlign.right,
              style: AppText.label.copyWith(color: AppColors.inkSoft),
            ),
          ),
        ],
      ),
    );
  }
}
