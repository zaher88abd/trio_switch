import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A customizable tri-state switch widget that allows users to select one of
/// three states by tapping on segments.
///
/// The switch displays a sliding indicator that animates smoothly between
/// three positions. It is a controlled widget — the parent owns the state
/// via [value] and [onChanged].
///
/// {@tool snippet}
/// ```dart
/// TrioSwitch(
///   value: 1,
///   onChanged: (int newState) {
///     setState(() => _selectedState = newState);
///   },
///   icons: [
///     Icon(Icons.close),
///     Icon(Icons.remove),
///     Icon(Icons.check),
///   ],
/// )
/// ```
/// {@end-tool}
class TrioSwitch extends StatelessWidget {
  /// Creates a tri-state switch.
  ///
  /// The [value] must be 0, 1, or 2. The [icons] list must contain exactly
  /// 3 widgets.
  const TrioSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.icons,
    this.width = 200.0,
    this.height = 48.0,
    this.trackColor,
    this.trackDecoration,
    this.indicatorColor,
    this.indicatorDecoration,
    this.activeIconColor,
    this.inactiveIconColor,
    this.padding = 3.0,
    this.borderRadius = 14.0,
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeInOut,
    this.disabled = false,
    this.hapticFeedback = true,
    this.disabledStates,
  })  : assert(value >= 0 && value <= 2, 'value must be 0, 1, or 2'),
        assert(icons.length == 3, 'icons must contain exactly 3 widgets'),
        assert(disabledStates == null || disabledStates.length == 3,
            'disabledStates must contain exactly 3 booleans');

  /// The currently selected state (0, 1, or 2).
  final int value;

  /// Called when the user taps a different segment.
  final ValueChanged<int> onChanged;

  /// Exactly 3 widgets displayed in each segment.
  final List<Widget> icons;

  /// Total width of the switch.
  final double width;

  /// Total height of the switch.
  final double height;

  /// Background color of the track. Defaults to `Colors.grey[200]`.
  ///
  /// Ignored if [trackDecoration] is provided.
  final Color? trackColor;

  /// Full decoration for the track. Overrides [trackColor] if provided.
  final BoxDecoration? trackDecoration;

  /// Color of the sliding indicator. Defaults to `Colors.black`.
  ///
  /// Ignored if [indicatorDecoration] is provided.
  final Color? indicatorColor;

  /// Full decoration for the indicator. Overrides [indicatorColor] if provided.
  ///
  /// Allows gradients, shadows, borders, etc.
  final BoxDecoration? indicatorDecoration;

  /// Color applied to the icon in the active/selected segment.
  /// Defaults to `Colors.white`.
  final Color? activeIconColor;

  /// Color applied to icons in the inactive segments.
  /// Defaults to `Colors.grey`.
  final Color? inactiveIconColor;

  /// Internal padding between track edge and indicator.
  final double padding;

  /// Border radius for both track and indicator.
  final double borderRadius;

  /// Duration of the sliding animation.
  final Duration animationDuration;

  /// Curve for the sliding animation.
  final Curve animationCurve;

  /// When true, the switch is non-interactive and visually dimmed.
  final bool disabled;

  /// Whether to trigger light haptic feedback on state change.
  final bool hapticFeedback;

  /// Which segments are disabled (non-tappable and visually dimmed).
  ///
  /// Must contain exactly 3 booleans if provided. A `true` value at an index
  /// means that segment is disabled. Defaults to `null` (all segments enabled).
  final List<bool>? disabledStates;

  @override
  Widget build(BuildContext context) {
    final effectiveTrackColor = trackColor ?? Colors.grey[200]!;
    final effectiveIndicatorColor = indicatorColor ?? Colors.black;
    final effectiveActiveIconColor = activeIconColor ?? Colors.white;
    final effectiveInactiveIconColor = inactiveIconColor ?? Colors.grey;

    final segmentWidth = (width - padding * 2) / 3;
    final indicatorLeft = padding + (segmentWidth * value);

    final trackDeco = trackDecoration ??
        BoxDecoration(
          color: effectiveTrackColor,
          borderRadius: BorderRadius.circular(borderRadius),
        );

    final indicatorDeco = indicatorDecoration ??
        BoxDecoration(
          color: effectiveIndicatorColor,
          borderRadius: BorderRadius.circular(borderRadius - 1),
        );

    Widget child = SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: trackDeco,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Sliding indicator
            AnimatedPositioned(
              duration: animationDuration,
              curve: animationCurve,
              left: indicatorLeft,
              top: padding,
              bottom: padding,
              width: segmentWidth,
              child: DecoratedBox(decoration: indicatorDeco),
            ),
            // Segments
            Row(
              children: List.generate(3, (index) {
                final isActive = index == value;
                final isSegmentDisabled =
                    disabledStates != null && disabledStates![index];
                final iconColor = isActive
                    ? effectiveActiveIconColor
                    : effectiveInactiveIconColor;

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: isSegmentDisabled
                        ? null
                        : () {
                            if (index != value) {
                              if (hapticFeedback) {
                                HapticFeedback.lightImpact();
                              }
                              onChanged(index);
                            }
                          },
                    child: Opacity(
                      opacity: isSegmentDisabled ? 0.3 : 1.0,
                      child: Center(
                        child: AnimatedScale(
                          scale: isActive ? 1.1 : 1.0,
                          duration: animationDuration,
                          curve: animationCurve,
                          child: IconTheme.merge(
                            data: IconThemeData(color: iconColor),
                            child: DefaultTextStyle.merge(
                              style: TextStyle(color: iconColor),
                              child: icons[index],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );

    if (disabled) {
      child = IgnorePointer(
        child: Opacity(
          opacity: 0.4,
          child: child,
        ),
      );
    }

    return child;
  }
}
