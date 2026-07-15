import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/colors.dart';
import '../core/liquid_glass.dart';
import '../core/water_fluid.dart';

class SegmentData {
  const SegmentData({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// A segmented toggle with a single sliding green pill. Content in every
/// segment is centered both horizontally and vertically.
class SlidingSegmentedControl extends StatelessWidget {
  const SlidingSegmentedControl({
    super.key,
    required this.segments,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 58,
    this.fontSize = 14,
    this.iconSize = 20,
  });

  final List<SegmentData> segments;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;
  final double fontSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);
    final track = LayoutBuilder(
      builder: (context, constraints) {
        final count = segments.length;
        final tabWidth = count == 0 ? 0.0 : constraints.maxWidth / count;
        return Stack(
          children: [
            // Sliding selection pill — covers exactly one segment cell.
            AnimatedPositioned(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              left: selectedIndex * tabWidth,
              width: tabWidth,
              top: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.green, AppColors.greenDark],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.green.withValues(alpha: 0.42),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: Row(
                children: [
                  for (int i = 0; i < count; i++)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onChanged(i),
                        behavior: HitTestBehavior.opaque,
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                segments[i].icon,
                                size: iconSize,
                                color: i == selectedIndex
                                    ? AppColors.background
                                    : Colors.white70,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 220),
                                  style: TextStyle(
                                    color: i == selectedIndex
                                        ? AppColors.background
                                        : Colors.white70,
                                    fontSize: fontSize,
                                    fontWeight: i == selectedIndex
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    letterSpacing: 0.1,
                                  ),
                                  child: Text(
                                    segments[i].label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );

    if (liquid) {
      return GlassSurface(
        height: height,
        radius: 20,
        padding: const EdgeInsets.all(5),
        child: track,
      );
    }

    return Container(
      height: height,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.stroke),
      ),
      child: track,
    );
  }
}

class ActionButton extends StatelessWidget {
  const ActionButton({
    super.key,
    required this.text,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.liquidGlass = false,
    this.radius = 18,
  });

  final String text;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;
  final bool liquidGlass;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final buttonRadius = BorderRadius.circular(radius);

    if (StyleScope.liquidGlassOf(context)) {
      return LiquidTintedButton(
        tint: background,
        radius: radius,
        onTap: onPressed,
        child: Container(
          height: 54,
          constraints: const BoxConstraints(minWidth: 112),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              style: TextStyle(
                color: foreground,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      );
    }

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size(112, 54),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: RoundedRectangleBorder(borderRadius: buttonRadius),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(text)),
    );
  }
}

class ZeflowInput extends StatelessWidget {
  const ZeflowInput({
    super.key,
    required this.controller,
    this.keyboardType,
    this.centered = false,
    this.textStyle,
    this.hintText,
    this.prefixText,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool centered;
  final TextStyle? textStyle;
  final String? hintText;

  /// Fixed, non-editable label rendered inside the field (e.g. 'Rp').
  final String? prefixText;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);
    final clarity = liquidGlassTransparencyStrength(
      StyleScope.liquidGlassTransparencyOf(context),
    );
    final radius = BorderRadius.circular(liquid ? 18 : 10);
    final resolvedStyle =
        textStyle ?? const TextStyle(fontSize: 19, fontWeight: FontWeight.w500);
    final field = TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: resolvedStyle,
      // Disables the Android keyboard's spellcheck/suggestion underline
      // (can render as a double line under typed words on some keyboards).
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.white38),
        prefixText: prefixText,
        prefixStyle: resolvedStyle.copyWith(
          color: Colors.white.withValues(alpha: 0.85),
        ),
        filled: true,
        fillColor: liquid
            ? Colors.white.withValues(alpha: lerpDouble(0.3, 0.17, clarity)!)
            : AppColors.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: liquid
                ? Colors.white.withValues(alpha: 0.58)
                : AppColors.stroke,
            width: liquid ? 1.15 : 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: liquid
                ? Colors.white.withValues(alpha: 0.86)
                : AppColors.green,
            width: liquid ? 1.4 : 1,
          ),
        ),
      ),
    );
    if (!liquid) {
      return field;
    }
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: field,
      ),
    );
  }
}

/// Groups a plain integer string into thousands with '.' separators, keeping
/// the field numeric while the 'Rp' stays a fixed prefix label.
class RupiahDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final number = int.parse(digits);
    final grouped = number.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < grouped.length; i++) {
      final remaining = grouped.length - i;
      buffer.write(grouped[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write('.');
      }
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class FadingScrollView extends StatelessWidget {
  const FadingScrollView({
    super.key,
    this.child,
    this.children,
    required this.padding,
    this.topFade = 96,
    this.bottomFade = 0,
  }) : assert(
         (child == null) != (children == null),
         'Provide exactly one of child or children',
       );

  /// Single, eagerly-built scroll body. Use for short content.
  final Widget? child;

  /// Lazy scroll body. When provided, the view uses a [ListView] so off-screen
  /// items are not built or painted — each row also gets an automatic
  /// RepaintBoundary. Prefer this for long lists of real-glass tiles, whose
  /// shader layers would otherwise all stay live at once.
  final List<Widget>? children;

  final EdgeInsetsGeometry padding;
  final double topFade;
  final double bottomFade;

  @override
  Widget build(BuildContext context) {
    final scrollView = children != null
        ? ListView(padding: padding, children: children!)
        : SingleChildScrollView(padding: padding, child: child!);

    // ShaderMask (BlendMode.dstIn) forces an isolating saveLayer. Inside it,
    // real liquid glass BackdropFilters sample an empty layer and render black.
    // In liquid mode we drop the fade so the glass keeps its live backdrop.
    if (StyleScope.liquidGlassOf(context)) {
      return scrollView;
    }

    final height = MediaQuery.sizeOf(context).height;
    final topStop = (topFade / height).clamp(0.0, 0.42);
    final bottomStart = (1 - (bottomFade / height)).clamp(topStop + 0.08, 1.0);

    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Colors.transparent,
            Colors.black,
            Colors.black,
            Colors.transparent,
          ],
          stops: [0, topStop, bottomStart, 1],
        ).createShader(bounds);
      },
      child: scrollView,
    );
  }
}

class AnimatedSettingsPanel extends StatelessWidget {
  const AnimatedSettingsPanel({
    super.key,
    required this.visible,
    required this.child,
  });

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return SizeTransition(
          sizeFactor: animation,
          axisAlignment: -1,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: visible
          ? Padding(
              key: const ValueKey('visible'),
              padding: const EdgeInsets.only(top: 12),
              child: child,
            )
          : const SizedBox.shrink(key: ValueKey('hidden')),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      width: double.infinity,
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 30, color: Colors.white24),
            const SizedBox(height: 12),
          ],
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white60, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class SuccessToast extends StatelessWidget {
  const SuccessToast({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.green, AppColors.greenDark],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.green.withValues(alpha: 0.38),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 14,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IconCircle extends StatelessWidget {
  const IconCircle({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);
    return GestureDetector(
      onTap: onTap,
      child: liquid
          ? GlassSurface(
              width: 54,
              height: 54,
              radius: 27,
              bright: true,
              child: Icon(icon, color: Colors.white, size: 26),
            )
          : Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.cardLight, AppColors.indigo],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.strokeLight, width: 0.8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
    );
  }
}

/// Blurs the screen behind a modal bottom sheet so the (real liquid glass)
/// sheet card stands out instead of blending into the background. The blur
/// ramps with the route animation and — crucially — is NOT wrapped in Opacity
/// (which would isolate the layer and blank out the BackdropFilter). Tapping
/// the blurred area dismisses the sheet.
class BlurredSheetWrapper extends StatelessWidget {
  const BlurredSheetWrapper({
    super.key,
    required this.child,
    this.blurSigma = 7,
  });

  final Widget child;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final animation =
        ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final t = Curves.easeOut.transform(
                  animation.value.clamp(0.0, 1.0),
                );
                final sigma = blurSigma * t;
                return BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class FluidSheetEntrance extends StatelessWidget {
  const FluidSheetEntrance({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // WATER FLUID (experimental): the sheet rises and settles like water,
    // anchored to its bottom edge. No Opacity here either — it would isolate the
    // layer and flash the glass card black; the modal route handles the dim.
    if (kWaterFluidEnabled) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 640),
        curve: Curves.linear, // shaping happens inside waterFluidSettle
        builder: (context, t, child) => waterFluidSettle(
          t: t,
          rise: 28,
          amplitude: 0.034,
          alignment: Alignment.bottomCenter,
          child: child!,
        ),
        child: child,
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(offset: Offset(0, 18 * value), child: child);
      },
      child: child,
    );
  }
}

class MiniAmount extends StatelessWidget {
  const MiniAmount({super.key, required this.label, required this.amount});

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            _formatRupiah(amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  String _formatRupiah(int value) {
    final String digits = value.abs().toString();
    final StringBuffer result = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int remaining = digits.length - i;
      result.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        result.write('.');
      }
    }
    return '${value < 0 ? '-' : ''}Rp$result';
  }
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: AppColors.green)),
    );
  }
}
