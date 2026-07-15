import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import '../core/colors.dart';
import '../core/liquid_glass.dart';
import '../core/text_styles.dart';

class BottomDock extends StatelessWidget {
  const BottomDock({
    super.key,
    required this.selectedPage,
    required this.onChanged,
  });

  final int selectedPage;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final dockWidth = math.min(screenWidth - 48, 286.0);
    final dockContentWidth = dockWidth - 16;
    final liquid = StyleScope.liquidGlassOf(context);
    final strength = liquid
        ? liquidGlassStrength(StyleScope.liquidGlassLevelOf(context))
        : 0.0;
    const activeSize = 58.0;
    const activeOffset = (64 - activeSize) / 2;
    final activeLeft = selectedPage == 0
        ? activeOffset
        : dockContentWidth - 64 + activeOffset;
    final bubbleWidth = activeSize;
    final bubbleHeight = activeSize;
    final bubbleLeft = activeLeft - (bubbleWidth - activeSize) / 2;

    return GlassSurface(
      height: 80,
      width: dockWidth,
      radius: 42,
      padding: const EdgeInsets.all(8),
      realLiquid: true,
      // Dock keeps real glass at every level — its inner glow needs the shader,
      // and one always-visible surface is a negligible, fixed cost.
      forceRealGlass: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedPositioned(
            duration: Duration(milliseconds: liquid ? 520 : 360),
            curve: liquid ? Curves.easeOutBack : Curves.easeOutCubic,
            left: bubbleLeft,
            top: activeOffset,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              width: bubbleWidth,
              height: bubbleHeight,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.white,
                    Colors.white.withValues(
                      alpha: lerpDouble(0.90, 0.68, strength)!,
                    ),
                  ],
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: Colors.white.withValues(
                    alpha: lerpDouble(0.30, 0.82, strength)!,
                  ),
                  width: lerpDouble(1.2, 2.6, strength)!,
                ),
                boxShadow: [
                  // Bright white core glow
                  BoxShadow(
                    color: Colors.white.withValues(
                      alpha: lerpDouble(0.22, 0.55, strength)!,
                    ),
                    blurRadius: lerpDouble(20, 52, strength)!,
                    spreadRadius: lerpDouble(2, 10, strength)!,
                  ),
                  // Green left glow
                  BoxShadow(
                    color: AppColors.green.withValues(
                      alpha: lerpDouble(0.10, 0.38, strength)!,
                    ),
                    blurRadius: lerpDouble(18, 60, strength)!,
                    offset: const Offset(-12, 0),
                  ),
                  // Blue right glow
                  BoxShadow(
                    color: const Color(
                      0xFF9DDCFF,
                    ).withValues(alpha: lerpDouble(0.08, 0.28, strength)!),
                    blurRadius: lerpDouble(16, 52, strength)!,
                    offset: const Offset(12, 0),
                  ),
                ],
              ),
            ),
          ),
          liquid
              ? LiquidGlassBlendGroup(
                  blend: 30,
                  child: Row(
                    children: [
                      LiquidStretch(
                        interactionScale: lerpDouble(1.01, 1.03, strength)!,
                        stretch: lerpDouble(0.14, 0.32, strength)!,
                        resistance: lerpDouble(0.12, 0.07, strength)!,
                        child: _DockIcon(
                          icon: Icons.home_rounded,
                          selected: selectedPage == 0,
                          onTap: () => onChanged(0),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            layoutBuilder: (currentChild, previousChildren) {
                              return currentChild ?? const SizedBox.shrink();
                            },
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) {
                              final isDashboard =
                                  child.key == const ValueKey<int>(0);
                              final offsetTween = Tween<Offset>(
                                begin: Offset(isDashboard ? -0.18 : 0.18, 0),
                                end: Offset.zero,
                              );
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: offsetTween.animate(animation),
                                  child: child,
                                ),
                              );
                            },
                            child: Text(
                              selectedPage == 0 ? 'Dashboard' : 'Riwayat',
                              key: ValueKey<int>(selectedPage),
                              style: AppText.nav,
                            ),
                          ),
                        ),
                      ),
                      LiquidStretch(
                        interactionScale: lerpDouble(1.01, 1.03, strength)!,
                        stretch: lerpDouble(0.14, 0.32, strength)!,
                        resistance: lerpDouble(0.12, 0.07, strength)!,
                        child: _DockIcon(
                          icon: Icons.wallet_rounded,
                          selected: selectedPage == 1,
                          onTap: () => onChanged(1),
                        ),
                      ),
                    ],
                  ),
                )
              : Row(
                  children: [
                    _DockIcon(
                      icon: Icons.home_rounded,
                      selected: selectedPage == 0,
                      onTap: () => onChanged(0),
                    ),
                    Expanded(
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          layoutBuilder: (currentChild, previousChildren) {
                            return currentChild ?? const SizedBox.shrink();
                          },
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            final isDashboard =
                                child.key == const ValueKey<int>(0);
                            final offsetTween = Tween<Offset>(
                              begin: Offset(isDashboard ? -0.18 : 0.18, 0),
                              end: Offset.zero,
                            );
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: offsetTween.animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: Text(
                            selectedPage == 0 ? 'Dashboard' : 'Riwayat',
                            key: ValueKey<int>(selectedPage),
                            style: AppText.nav,
                          ),
                        ),
                      ),
                    ),
                    _DockIcon(
                      icon: Icons.wallet_rounded,
                      selected: selectedPage == 1,
                      onTap: () => onChanged(1),
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}

class _DockIcon extends StatelessWidget {
  const _DockIcon({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(32),
      onTap: onTap,
      child: SizedBox(
        width: 64,
        height: 64,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutBack,
          scale: selected ? 1 : 0.92,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: selected ? Colors.transparent : AppColors.cardLight,
              shape: BoxShape.circle,
              border: selected ? null : Border.all(color: AppColors.stroke),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              layoutBuilder: (currentChild, previousChildren) {
                return currentChild ?? const SizedBox.shrink();
              },
              child: Icon(
                icon,
                key: ValueKey<String>('${icon.codePoint}-$selected'),
                color: selected ? AppColors.card : Colors.white,
                size: selected ? 26 : 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
