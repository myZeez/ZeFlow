import 'dart:math' as math;

import 'package:flutter/material.dart';

/// ===========================================================================
/// WATER FLUID (EXPERIMENTAL) — added on the `water-fluid` git branch.
///
/// An extra motion layer on top of the liquid-glass look: cards arrive like a
/// drop of water — rising and settling with a damped squash-and-stretch wobble.
///
/// ROLLBACK:
///   • Instant, keep the code: set [kWaterFluidEnabled] = false below.
///   • Full revert: `git checkout master` (this whole file disappears).
/// ===========================================================================

/// Master switch for the experimental WaterFluid motion layer. Flip to `false`
/// to fall back to the previous entrance behaviour with no other code changes.
const bool kWaterFluidEnabled = true;

/// The shared "arrives like water" transform. Given entrance progress [t]
/// (0 = just appearing, 1 = fully settled), it rises [child] into place and
/// adds a gentle, quickly-damped squash-and-stretch wobble (X and Y squash
/// oppositely to preserve volume). Used by cards, the add-expense sheet, and the
/// cash dialog so every surface settles with the same refined water motion.
///
/// Tuned to be elegant, not bouncy: small amplitude, few oscillations, fast
/// decay. [alignment] is the pivot — bottom-anchored for a sheet rising from the
/// bottom edge.
Widget waterFluidSettle({
  required double t,
  required Widget child,
  double rise = 16,
  double amplitude = 0.028,
  Alignment alignment = Alignment.center,
}) {
  final p = t.clamp(0.0, 1.0);
  final ease = Curves.easeOutCubic.transform(p);
  final dy = (1 - ease) * rise;
  final base = 0.94 + 0.06 * ease; // 0.94 -> 1.0
  final decay = math.pow(1 - p, 2.2).toDouble();
  final wob = math.sin(p * math.pi * 2.2) * amplitude * decay;
  return Transform.translate(
    offset: Offset(0, dy),
    child: Transform.scale(
      scaleX: base - wob * 0.7,
      scaleY: base + wob,
      alignment: alignment,
      child: child,
    ),
  );
}

/// A fluid, water-like entrance. The child rises and settles with a damped
/// squash-and-stretch wobble (X and Y squash oppositely, so it reads as a
/// volume-preserving blob of water jiggling to rest).
///
/// Deliberately transform-only — no shader, no Opacity — so it stays cheap and
/// never blanks a liquid-glass BackdropFilter the way an isolating layer would.
class WaterFluid extends StatefulWidget {
  const WaterFluid({
    super.key,
    required this.child,
    this.order = 0,
    this.rise = 16,
  });

  final Widget child;

  /// Stagger index — later cards ripple in slightly after earlier ones.
  final int order;

  /// How far (logical px) the child rises from as it settles.
  final double rise;

  @override
  State<WaterFluid> createState() => _WaterFluidState();
}

class _WaterFluidState extends State<WaterFluid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
      value: 0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    final delay = Duration(milliseconds: math.min(widget.order * 48, 260));
    Future<void>.delayed(delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => waterFluidSettle(
        t: _controller.value,
        rise: widget.rise,
        child: child!,
      ),
    );
  }
}
