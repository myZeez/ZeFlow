import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import 'colors.dart';
import 'water_fluid.dart';

const int defaultLiquidGlassLevel = 3;
const int minLiquidGlassLevel = 1;
const int maxLiquidGlassLevel = 5;
const int defaultLiquidGlassTransparency = 3;
const int minLiquidGlassTransparency = 1;
const int maxLiquidGlassTransparency = 5;

int sanitizeLiquidGlassLevel(Object? value) {
  final level = switch (value) {
    int item => item,
    double item => item.round(),
    String item => int.tryParse(item) ?? defaultLiquidGlassLevel,
    _ => defaultLiquidGlassLevel,
  };
  return level.clamp(minLiquidGlassLevel, maxLiquidGlassLevel).toInt();
}

int sanitizeLiquidGlassTransparency(Object? value) {
  final level = switch (value) {
    int item => item,
    double item => item.round(),
    String item => int.tryParse(item) ?? defaultLiquidGlassTransparency,
    _ => defaultLiquidGlassTransparency,
  };
  return level
      .clamp(minLiquidGlassTransparency, maxLiquidGlassTransparency)
      .toInt();
}

double liquidGlassStrength(int level) {
  return (sanitizeLiquidGlassLevel(level) - minLiquidGlassLevel) /
      (maxLiquidGlassLevel - minLiquidGlassLevel);
}

/// At or above this level the UI renders the real liquid-glass shader; below it
/// every glass surface falls back to a cheap frosted (blur + tint) look. The
/// shader PASS — not its intensity — is the real GPU cost, so gating on it makes
/// the level slider a genuine performance dial: levels 1-3 stay light.
const int liquidGlassShaderMinLevel = 4;

bool liquidGlassUsesShader(int level) =>
    sanitizeLiquidGlassLevel(level) >= liquidGlassShaderMinLevel;

/// Between this level and the shader threshold, glass renders as a light frosted
/// blur instead of a flat tint. So the tiers are: 1-2 flat tint (lightest),
/// 3 frosted blur, 4-5 real shader.
const int liquidGlassFrostedMinLevel = 3;

bool liquidGlassUsesBlur(int level) {
  final l = sanitizeLiquidGlassLevel(level);
  return l >= liquidGlassFrostedMinLevel && l < liquidGlassShaderMinLevel;
}

/// Subtle blur sigma for the frosted (non-shader) glass tier. Stays small and
/// fades further as transparency rises, so 'Jernih'/'Tembus' keep only a hint of
/// blur rather than a heavy frost.
double frostedGlassBlur(double clarity, {double base = 8}) =>
    lerpDouble(base, base * 0.2, clarity)!;

double liquidGlassTransparencyStrength(int transparency) {
  return (sanitizeLiquidGlassTransparency(transparency) -
          minLiquidGlassTransparency) /
      (maxLiquidGlassTransparency - minLiquidGlassTransparency);
}

String liquidGlassLevelLabel(int level) {
  return switch (sanitizeLiquidGlassLevel(level)) {
    1 => 'Ringan',
    2 => 'Halus',
    3 => 'Seimbang',
    4 => 'Dalam',
    _ => 'Maksimal',
  };
}

String liquidGlassTransparencyLabel(int transparency) {
  return switch (sanitizeLiquidGlassTransparency(transparency)) {
    1 => 'Padat',
    2 => 'Tipis',
    3 => 'Seimbang',
    4 => 'Jernih',
    _ => 'Tembus',
  };
}

LiquidGlassSettings liquidButtonSettings(int level, int transparency) {
  final strength = liquidGlassStrength(level);
  final clarity = liquidGlassTransparencyStrength(transparency);
  return LiquidGlassSettings.figma(
    refraction: lerpDouble(36, 66, strength)!,
    depth: lerpDouble(8, 24, strength)!,
    dispersion: 0,
    frost: lerpDouble(4, 10, strength)! * lerpDouble(1.0, 0.04, clarity)!,
    lightIntensity: lerpDouble(46, 76, strength)!,
    lightAngle: -0.28 * math.pi,
    glassColor: Colors.white.withValues(
      alpha:
          lerpDouble(0.05, 0.11, strength)! * lerpDouble(1.1, 0.15, clarity)!,
    ),
  );
}

// Colored glass for buttons that carry a brand color (e.g. the green primary
// button). The tint is baked into glassColor so the button still reads as its
// color while staying translucent and refractive.
LiquidGlassSettings liquidTintedButtonSettings(
  int level,
  int transparency,
  Color tint,
) {
  final strength = liquidGlassStrength(level);
  final clarity = liquidGlassTransparencyStrength(transparency);
  return LiquidGlassSettings.figma(
    refraction: lerpDouble(40, 72, strength)!,
    depth: lerpDouble(10, 28, strength)!,
    dispersion: 0,
    frost: lerpDouble(2, 6, strength)! * lerpDouble(1.0, 0.18, clarity)!,
    lightIntensity: lerpDouble(54, 88, strength)!,
    lightAngle: -0.28 * math.pi,
    glassColor: tint.withValues(alpha: lerpDouble(0.66, 0.5, clarity)!),
  );
}

LiquidGlassSettings liquidDockSettings(int level, int transparency) {
  final strength = liquidGlassStrength(level);
  final clarity = liquidGlassTransparencyStrength(transparency);
  return LiquidGlassSettings.figma(
    refraction: lerpDouble(62, 96, strength)!,
    depth: lerpDouble(16, 42, strength)!,
    dispersion: 0,
    frost: lerpDouble(7, 16, strength)! * lerpDouble(1.0, 0.05, clarity)!,
    lightIntensity: lerpDouble(60, 92, strength)!,
    lightAngle: -0.28 * math.pi,
    glassColor: Colors.white.withValues(
      alpha:
          lerpDouble(0.08, 0.16, strength)! * lerpDouble(1.08, 0.18, clarity)!,
    ),
  );
}

BoxDecoration surfaceDecoration(
  BuildContext context, {
  double radius = 16,
  Color? color,
  Border? border,
  bool bright = false,
}) {
  if (!StyleScope.liquidGlassOf(context)) {
    // Non-liquid: layered gradient card with dimensional border
    final topColor = color ?? (bright ? AppColors.cardLight : AppColors.card);
    final botColor = color ?? AppColors.cardSoft;

    return BoxDecoration(
      gradient: color == null
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [topColor, botColor],
            )
          : null,
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border:
          border ??
          Border.all(
            color: AppColors.stroke.withValues(alpha: bright ? 0.85 : 0.55),
            width: 0.8,
          ),
      boxShadow: bright
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 32,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ]
          : null,
    );
  }

  // Liquid glass mode: frosted tint with dynamic clarity
  final clarity = liquidGlassTransparencyStrength(
    StyleScope.liquidGlassTransparencyOf(context),
  );
  final lift = bright ? 1.0 : 0.0;

  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(
          alpha: lerpDouble(
            lerpDouble(0.38, 0.50, lift)!,
            lerpDouble(0.04, 0.16, lift)!,
            clarity,
          )!,
        ),
        Colors.white.withValues(
          alpha: lerpDouble(
            lerpDouble(0.14, 0.22, lift)!,
            lerpDouble(0.014, 0.07, lift)!,
            clarity,
          )!,
        ),
        const Color(0xFF9DDCFF).withValues(
          alpha: lerpDouble(
            lerpDouble(0.10, 0.16, lift)!,
            lerpDouble(0.010, 0.048, lift)!,
            clarity,
          )!,
        ),
      ],
    ),
    border: Border.all(
      color: Colors.white.withValues(
        alpha: lerpDouble(
          lerpDouble(0.48, 0.58, lift)!,
          lerpDouble(0.14, 0.28, lift)!,
          clarity,
        )!,
      ),
      width: lerpDouble(0.8, 1.2, lift)!,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: bright ? 0.18 : 0.28),
        blurRadius: bright ? 32 : 24,
        offset: Offset(0, bright ? 14 : 10),
      ),
      BoxShadow(
        color: Colors.white.withValues(alpha: bright ? 0.10 : 0.06),
        blurRadius: 6,
        offset: const Offset(-1.5, -1.5),
      ),
    ],
  );
}

Future<T?> showFluidDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  double blurSigma = 7,
}) {
  final liquid = StyleScope.liquidGlassOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: liquid ? 0.20 : 0.50),
    transitionDuration: const Duration(milliseconds: 340),
    pageBuilder: (context, _, _) => builder(context),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      // The dialog content (LiquidPopCard) animates its own liquid pop off the
      // route animation. Here we only render the blur barrier as a SIBLING
      // behind it — wrapping the dialog inside the barrier's BackdropFilter made
      // the glass sample the not-yet-composited filter on frame 1 → black flash.
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: curved,
              builder: (context, _) {
                final sigma = blurSigma * curved.value;
                return BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
          child,
        ],
      );
    },
  );
}

class StyleScope extends InheritedWidget {
  const StyleScope({
    super.key,
    required this.liquidGlass,
    required this.liquidGlassLevel,
    required this.liquidGlassTransparency,
    required super.child,
  });

  final bool liquidGlass;
  final int liquidGlassLevel;
  final int liquidGlassTransparency;

  static bool liquidGlassOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<StyleScope>()
            ?.liquidGlass ??
        false;
  }

  static int liquidGlassLevelOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<StyleScope>()
            ?.liquidGlassLevel ??
        defaultLiquidGlassLevel;
  }

  static int liquidGlassTransparencyOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<StyleScope>()
            ?.liquidGlassTransparency ??
        defaultLiquidGlassTransparency;
  }

  @override
  bool updateShouldNotify(covariant StyleScope oldWidget) {
    return oldWidget.liquidGlass != liquidGlass ||
        oldWidget.liquidGlassLevel != liquidGlassLevel ||
        oldWidget.liquidGlassTransparency != liquidGlassTransparency;
  }
}

class LiquidGlassBackdrop extends StatelessWidget {
  const LiquidGlassBackdrop({
    super.key,
    required this.enabled,
    required this.child,
  });

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return SizedBox.expand(child: child);
    }
    final level = StyleScope.liquidGlassLevelOf(context);
    final strength = liquidGlassStrength(level);
    final transparency = StyleScope.liquidGlassTransparencyOf(context);
    final clarity = liquidGlassTransparencyStrength(transparency);
    final blur =
        lerpDouble(12, 22, strength)! * lerpDouble(1.0, 0.08, clarity)!;

    // Decode the 1.9 MB source at the screen's pixel size instead of its full
    // resolution — the backdrop is blurred and tinted, so native detail is
    // wasted. Cuts decode cost and GPU memory significantly.
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = (MediaQuery.sizeOf(context).width * dpr).round().clamp(
      1,
      2160,
    );

    return Stack(
      children: [
        // The blurred image + tint never change while a page is open, so isolate
        // them in their own cached layer. Scrolling content (and its glass
        // BackdropFilters) then repaints without re-running this full-screen blur.
        Positioned.fill(
          child: RepaintBoundary(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                  child: Image.asset(
                    'Gradian-bg.jpg',
                    fit: BoxFit.cover,
                    cacheWidth: cacheWidth,
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.background.withValues(
                          alpha: lerpDouble(0.62, 0.14, clarity)!,
                        ),
                        const Color(
                          0xFF080A12,
                        ).withValues(alpha: lerpDouble(0.72, 0.18, clarity)!),
                        AppColors.background.withValues(
                          alpha: lerpDouble(0.88, 0.28, clarity)!,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 16,
    this.color,
    this.padding,
    this.width,
    this.height,
    this.constraints,
    this.realLiquid = true,
    this.realLiquidShader = true,
    this.bright = false,
    this.forceRealGlass = false,
  });

  final Widget child;
  final double radius;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final bool realLiquid;
  final bool realLiquidShader;
  final bool bright;

  /// Keep the real liquid-glass shader even below the shader level threshold.
  /// For signature, always-visible surfaces like the dock whose look depends on
  /// the shader (the frosted fallback washes out their inner glow). One such
  /// surface costs a single shader pass, so it is safe to exempt from the dial.
  final bool forceRealGlass;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);
    final content = Container(
      width: width,
      height: height,
      constraints: constraints,
      padding: padding,
      decoration: surfaceDecoration(
        context,
        radius: radius,
        color: color,
        bright: bright,
      ),
      child: child,
    );

    if (!liquid) {
      return content;
    }

    final level = StyleScope.liquidGlassLevelOf(context);
    final strength = liquidGlassStrength(level);
    final transparency = StyleScope.liquidGlassTransparencyOf(context);
    final clarity = liquidGlassTransparencyStrength(transparency);

    // Nesting guard: if this surface is already inside a real liquid glass
    // shape, don't spawn another LiquidGlassLayer — stacking layers is
    // expensive and causes double-refraction. Just paint the tinted decoration.
    if (LiquidGlassScope.insideRealGlass(context)) {
      return content;
    }

    final useShader =
        realLiquid && (forceRealGlass || liquidGlassUsesShader(level));

    if (!useShader) {
      // Below the shader threshold (or an explicit frosted request).
      if (!realLiquid || liquidGlassUsesBlur(level)) {
        // Frosted tier (e.g. level 'Seimbang'): a light backdrop blur for depth.
        // Kept subtle and fading as transparency rises — a heavy frost here was
        // the "blur berlebih" at Jernih.
        final blur = frostedGlassBlur(clarity, base: bright ? 11 : 8);
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
            child: content,
          ),
        );
      }
      // Lightest tier (levels 1-2): a flat translucent tinted card. Its
      // decoration already reads as glass over the blurred backdrop, so we skip
      // both the shader and a per-surface blur — and it avoids the grey wash
      // stacked BackdropFilters cause when many surfaces sit close in a list.
      return content;
    }

    return LiquidStretch(
      interactionScale: lerpDouble(1.006, 1.018, strength)!,
      stretch: lerpDouble(0.1, 0.24, strength)!,
      resistance: lerpDouble(0.12, 0.08, strength)!,
      child: LiquidGlass.withOwnLayer(
        settings: liquidDockSettings(level, transparency),
        fake: !realLiquidShader,
        shape: LiquidRoundedSuperellipse(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: GlassGlow(
          glowColor: Colors.white.withValues(
            alpha: lerpDouble(0.16, 0.3, strength)!,
          ),
          glowRadius: lerpDouble(0.9, 1.35, strength)!,
          child: LiquidGlassScope(child: content),
        ),
      ),
    );
  }
}

/// A liquid-glass card for modals that animates itself in/out off the enclosing
/// [ModalRoute]'s animation. The glass shell springs up (scale) and morphs its
/// corner radius (rounder blob → card) while the inner [child] content fades in
/// once the shell has formed — and reverses on dismiss.
///
/// Why this shape of animation: wrapping the whole glass in Opacity isolates
/// its layer and flashes black, so the SHELL is animated only with transforms
/// (scale + radius morph). Opacity is applied solely to the [child] content,
/// which is painted on top of the glass and fades safely.
class LiquidPopCard extends StatelessWidget {
  const LiquidPopCard({
    super.key,
    required this.child,
    this.radius = 32,
    this.bright = true,
    this.padding,
  });

  final Widget child;
  final double radius;
  final bool bright;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);
    final animation =
        ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;

    if (!liquid) {
      // Non-liquid: plain card, so a normal scale + fade pop is fine.
      return AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = Curves.easeOutCubic.transform(
            animation.value.clamp(0.0, 1.0),
          );
          return Opacity(
            opacity: t,
            child: Transform.scale(
              scale: lerpDouble(0.92, 1, t)!,
              child: GlassSurface(
                radius: radius,
                bright: bright,
                padding: padding,
                child: child,
              ),
            ),
          );
        },
      );
    }

    final level = StyleScope.liquidGlassLevelOf(context);
    final transparency = StyleScope.liquidGlassTransparencyOf(context);
    final strength = liquidGlassStrength(level);
    final clarity = liquidGlassTransparencyStrength(transparency);
    final settings = liquidDockSettings(level, transparency);
    final useShader = liquidGlassUsesShader(level);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final raw = animation.value.clamp(0.0, 1.0);
        // Shell: springy scale (overshoots slightly) + radius morph. The blob
        // starts small and very round, then settles into the card.
        final shellT = Curves.easeOutBack.transform(raw);
        final scale = lerpDouble(0.55, 1.0, shellT)!;
        final morphRadius = lerpDouble(
          radius * 3.2,
          radius,
          Curves.easeOutCubic.transform(raw),
        )!;
        // Content appears after the shell has mostly formed (back ~60%).
        final contentT = ((raw - 0.4) / 0.6).clamp(0.0, 1.0);
        final contentFade = Curves.easeOut.transform(contentT);

        final content = Container(
          padding: padding,
          decoration: surfaceDecoration(
            context,
            radius: morphRadius,
            bright: bright,
          ),
          child: Opacity(
            // Opacity on CONTENT only — the glass refraction (parent layer)
            // stays live, so no black flash.
            opacity: contentFade,
            child: LiquidGlassScope(child: child),
          ),
        );

        // NOTE: this used to also layer a squash-stretch "water wobble" via an
        // extra Transform.scale(scaleX != scaleY) wrapping the whole card
        // (including its text). Removed — the asymmetric scale on text caused
        // a rendering artifact on some Android GPUs (a spurious line under
        // dialog text). The uniform spring `scale` below already reads as a
        // springy pop and is safe since it doesn't distort the aspect ratio.
        if (!useShader) {
          // Light path (level < shader threshold): same shell animation
          // (scale + radius morph), glassiness from a backdrop blur, no shader.
          // A modal needs a touch more blur than a card to lift off the page,
          // but still eases off toward Jernih/Tembus.
          final blur = frostedGlassBlur(clarity, base: 14);
          return Transform.scale(
            scale: scale,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(morphRadius),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: content,
              ),
            ),
          );
        }

        return Transform.scale(
          scale: scale,
          child: LiquidStretch(
            interactionScale: lerpDouble(1.006, 1.018, strength)!,
            stretch: lerpDouble(0.1, 0.24, strength)!,
            resistance: lerpDouble(0.12, 0.08, strength)!,
            child: LiquidGlass.withOwnLayer(
              settings: settings,
              shape: LiquidRoundedSuperellipse(borderRadius: morphRadius),
              clipBehavior: Clip.antiAlias,
              child: GlassGlow(
                glowColor: Colors.white.withValues(
                  alpha: lerpDouble(0.16, 0.3, strength)!,
                ),
                glowRadius: lerpDouble(0.9, 1.35, strength)!,
                child: content,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Marks the subtree as being inside a real liquid glass shape, so nested
/// [GlassSurface] / liquid buttons can avoid spawning additional layers.
class LiquidGlassScope extends InheritedWidget {
  const LiquidGlassScope({super.key, required super.child});

  static bool insideRealGlass(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<LiquidGlassScope>() !=
        null;
  }

  @override
  bool updateShouldNotify(covariant LiquidGlassScope oldWidget) => false;
}

/// A button rendered as a real, color-tinted liquid glass shape. The [tint]
/// keeps its brand color (green / white) while staying translucent and
/// refractive. Falls back to a flat tinted surface when already nested inside
/// another real glass shape.
class LiquidTintedButton extends StatelessWidget {
  const LiquidTintedButton({
    super.key,
    required this.tint,
    required this.radius,
    required this.onTap,
    required this.child,
  });

  final Color tint;
  final double radius;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final level = StyleScope.liquidGlassLevelOf(context);
    final transparency = StyleScope.liquidGlassTransparencyOf(context);
    final strength = liquidGlassStrength(level);
    final clarity = liquidGlassTransparencyStrength(transparency);

    final tappable = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );

    Widget tinted() => DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.46),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: tint.withValues(alpha: 0.58)),
      ),
      child: tappable,
    );

    if (LiquidGlassScope.insideRealGlass(context)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint.withValues(alpha: 0.52),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: tint.withValues(alpha: 0.62)),
          ),
          child: tappable,
        ),
      );
    }

    if (!liquidGlassUsesShader(level)) {
      // Below shader threshold: keep the brand color, no shader. Level 3
      // (Seimbang) adds a light frosted blur; levels 1-2 stay flat (lightest).
      if (!liquidGlassUsesBlur(level)) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: tinted(),
        );
      }
      final blur = frostedGlassBlur(clarity, base: 7);
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: tinted(),
        ),
      );
    }

    return LiquidStretch(
      interactionScale: lerpDouble(1.01, 1.03, strength)!,
      stretch: lerpDouble(0.12, 0.28, strength)!,
      resistance: lerpDouble(0.12, 0.08, strength)!,
      child: LiquidGlass.withOwnLayer(
        settings: liquidTintedButtonSettings(level, transparency, tint),
        shape: LiquidRoundedSuperellipse(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: LiquidGlassScope(child: tappable),
      ),
    );
  }
}

class LiquidReveal extends StatefulWidget {
  const LiquidReveal({
    super.key,
    required this.child,
    this.order = 0,
    this.offset = const Offset(0, 18),
  });

  final Widget child;
  final int order;
  final Offset offset;

  @override
  State<LiquidReveal> createState() => _LiquidRevealState();
}

class _LiquidRevealState extends State<LiquidReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
      value: 0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = StyleScope.liquidGlassOf(context);
    // WATER FLUID (experimental): when on, WaterFluid handles the entrance, so
    // this widget's own controller stays idle.
    if (kWaterFluidEnabled && enabled) {
      return;
    }
    if (!enabled) {
      _controller.value = 1;
      return;
    }
    if (_started) {
      return;
    }
    _started = true;
    if (enabled) {
      final delay = Duration(milliseconds: math.min(widget.order * 42, 220));
      Future<void>.delayed(delay, () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);

    // === WATER FLUID (experimental) hook ===
    // When enabled, every card's entrance becomes the fluid water settle. This
    // one line routes all reveal() call sites through WaterFluid; flip
    // kWaterFluidEnabled to false to restore the original LiquidReveal motion.
    if (kWaterFluidEnabled && liquid) {
      return WaterFluid(order: widget.order, child: widget.child);
    }

    if (!liquid) {
      return widget.child;
    }

    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (context, child) {
        final value = curve.value;
        final offset = Offset.lerp(widget.offset, Offset.zero, value)!;
        final scale = lerpDouble(0.982, 1, value)!;

        // No Opacity here: a fading (opacity < 1) layer isolates the subtree
        // and blanks out the liquid glass BackdropFilter (cards flash black
        // during the entrance). Slide + scale only keeps the reveal smooth.
        return Transform.translate(
          offset: offset,
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.center,
            child: child,
          ),
        );
      },
    );
  }
}

// Wraps a list of button widgets in LiquidGlassBlendGroup so they blend when
// adjacent, each with LiquidStretch for the balloon-pull interaction.
// Falls back to a plain Row when liquid glass is off.
class LiquidGlassButtonRow extends StatelessWidget {
  const LiquidGlassButtonRow({
    super.key,
    required this.children,
    this.spacing = 8.0,
    this.radius = 10.0,
    this.itemHeight = 42.0,
  });

  final List<Widget> children;
  final double spacing;
  final double radius;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    final liquid = StyleScope.liquidGlassOf(context);

    if (!liquid) {
      return Row(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            Expanded(child: children[i]),
            if (i < children.length - 1) SizedBox(width: spacing),
          ],
        ],
      );
    }

    final level = StyleScope.liquidGlassLevelOf(context);
    final transparency = StyleScope.liquidGlassTransparencyOf(context);
    final strength = liquidGlassStrength(level);
    final settings = liquidButtonSettings(level, transparency);

    if (!liquidGlassUsesShader(level)) {
      // No shader layer; each segment is a tinted tile. Level 3 (Seimbang) adds
      // a light frosted blur, levels 1-2 stay flat (lightest).
      final clarity = liquidGlassTransparencyStrength(transparency);
      final useBlur = liquidGlassUsesBlur(level);
      final blur = frostedGlassBlur(clarity, base: 7);
      Widget segment(Widget child) {
        final tinted = DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: child,
        );
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: useBlur
              ? BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                  child: tinted,
                )
              : tinted,
        );
      }

      return SizedBox(
        height: itemHeight,
        child: Row(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              Expanded(child: segment(children[i])),
              if (i < children.length - 1) SizedBox(width: spacing),
            ],
          ],
        ),
      );
    }

    return SizedBox(
      height: itemHeight,
      child: LiquidGlassLayer(
        settings: settings,
        child: LiquidGlassBlendGroup(
          blend: 24,
          child: Row(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                Expanded(
                  child: LiquidStretch(
                    interactionScale: lerpDouble(1.008, 1.022, strength)!,
                    stretch: lerpDouble(0.10, 0.26, strength)!,
                    resistance: lerpDouble(0.14, 0.09, strength)!,
                    child: LiquidGlass.grouped(
                      shape: LiquidRoundedSuperellipse(borderRadius: radius),
                      child: children[i],
                    ),
                  ),
                ),
                if (i < children.length - 1) SizedBox(width: spacing),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
