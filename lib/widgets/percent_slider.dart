import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// 0–100 slider in 10% steps. Track tint strengthens with the value:
/// sugar → red, ice → blue. 0 is untinted surface; 100 is the strong hue.
class PercentGradientSlider extends StatelessWidget {
  const PercentGradientSlider({
    super.key,
    required this.label,
    required this.value,
    required this.strongColor,
    required this.onChanged,
    this.onChangeEnd,
    this.enabled = true,
    this.trailing,
    this.disabledValueText,
  });

  final String label;
  final double value;
  final Color strongColor;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final bool enabled;
  final Widget? trailing;
  final String? disabledValueText;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final t = (value / 100).clamp(0.0, 1.0);
    final baseTrack = tokens.surfaceAlt;
    final thumb = enabled
        ? Color.lerp(baseTrack, strongColor, 0.30 + 0.70 * t)!
        : tokens.muted.withValues(alpha: 0.45);
    final readout = !enabled && disabledValueText != null
        ? disabledValueText!
        : '${value.round()}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: enabled ? tokens.ink : tokens.muted,
                  ),
                  children: [
                    TextSpan(text: '$label  '),
                    TextSpan(
                      text: readout,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: enabled
                            ? Color.lerp(tokens.muted, strongColor, 0.35 + 0.65 * t)
                            : tokens.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 8,
            thumbColor: thumb,
            overlayColor: strongColor.withValues(alpha: 0.14),
            activeTickMarkColor: Colors.transparent,
            inactiveTickMarkColor: Colors.transparent,
            trackShape: StrengthGradientTrackShape(
              strongColor: enabled ? strongColor : tokens.muted,
              inactiveColor: baseTrack,
            ),
          ),
          child: Slider(
            value: value,
            min: 0,
            max: 100,
            divisions: 10,
            label: '${value.round()}%',
            onChanged: enabled ? onChanged : null,
            onChangeEnd: enabled ? onChangeEnd : null,
          ),
        ),
      ],
    );
  }
}

class StrengthGradientTrackShape extends SliderTrackShape
    with BaseSliderTrackShape {
  const StrengthGradientTrackShape({
    required this.strongColor,
    this.inactiveColor = AppColors.seed,
  });

  final Color strongColor;
  final Color inactiveColor;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    if (rect.width <= 0) return;

    final radius = Radius.circular(rect.height / 2);
    final canvas = context.canvas;
    final fraction =
        ((thumbCenter.dx - rect.left) / rect.width).clamp(0.0, 1.0);

    final inactive = Paint()..color = inactiveColor;
    canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), inactive);

    if (fraction <= 0) return;

    final activeRect = Rect.fromLTRB(
      rect.left,
      rect.top,
      thumbCenter.dx,
      rect.bottom,
    );
    final start =
        Color.lerp(inactiveColor, strongColor, 0.12 + 0.22 * fraction)!;
    final end = Color.lerp(inactiveColor, strongColor, 0.35 + 0.65 * fraction)!;
    final paint = Paint()
      ..shader = LinearGradient(colors: [start, end]).createShader(activeRect);
    canvas.drawRRect(RRect.fromRectAndRadius(activeRect, radius), paint);
  }
}
