import 'dart:math' as math;

import 'package:domain_models/domain_models.dart';
import 'package:flutter_animate/flutter_animate.dart' hide ShimmerEffect;
import 'package:localization/localization.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'app_theme.dart';

/// A gradient cover that stands in for a photo until a gym has one.
class GymCover extends StatelessWidget {
  const GymCover({
    super.key,
    required this.tier,
    this.height = 132,
    this.child,
    this.alignment = AlignmentDirectional.topStart,
    this.borderRadius = const BorderRadius.vertical(
      top: Radius.circular(Radii.md),
    ),
  });

  final GymTier tier;

  /// The least height; the cover grows when large text needs more room.
  final double height;
  final Widget? child;
  final AlignmentGeometry alignment;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final premium = tier == GymTier.premium;
    final colours = premium
        ? const [Color(0xFF1E1240), Color(0xFF5B2A86)]
        : const [Color(0xFF0E2A47), Color(0xFF1B4F72)];
    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colours,
                ),
              ),
              child: Stack(
                children: [
                  PositionedDirectional(
                    end: -16,
                    bottom: -24,
                    child: ExcludeSemantics(
                      child: Icon(
                        premium ? LucideIcons.crown : LucideIcons.dumbbell,
                        size: height * 0.95,
                        color: Colors.white.withValues(alpha: 0.09),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: -50,
                    top: -60,
                    child: ExcludeSemantics(
                      child: Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.lime.withValues(alpha: 0.3),
                              AppColors.lime.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Sets the cover's size: at least [height], taller for big text.
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: double.infinity,
              minHeight: height,
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Align(alignment: alignment, child: child),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small rounded label, optionally with an icon.
class Pill extends StatelessWidget {
  const Pill(
    this.label, {
    super.key,
    this.icon,
    this.colour,
    this.onCover = false,
  });

  final String label;
  final IconData? icon;
  final Color? colour;

  /// Sits on a dark cover rather than a card.
  final bool onCover;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = onCover
        ? Colors.white
        : colour ?? theme.colorScheme.onSurfaceVariant;
    final background = onCover
        ? Colors.black.withValues(alpha: 0.4)
        : foreground.withValues(alpha: 0.14);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 12, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (icon != null) Icon(icon, size: 14, color: foreground),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A bold heading above a group of content.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.sm),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// A round tinted badge around an icon.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.size = 44, this.colour});

  final IconData icon;
  final double size;
  final Color? colour;

  @override
  Widget build(BuildContext context) {
    final c = colour ?? Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: size * 0.5, color: c),
      ),
    );
  }
}

/// Fades and lifts its child into place. Respects the system reduce-motion setting.
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child, this.index = 0});

  final Widget child;

  /// Position in a list; later items start a little later.
  final int index;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return child
        .animate(delay: Duration(milliseconds: 45 * math.min(index, 8)))
        .fadeIn(duration: 300.ms, curve: Curves.easeOut)
        .slideY(begin: 0.05, end: 0, duration: 300.ms, curve: Curves.easeOut);
  }
}

/// A ring that fills to [value] (0 to 1), with [child] in the middle.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.child,
    this.size = 120,
    this.stroke = 10,
    this.fill,
    this.track,
  });

  final double value;
  final Widget child;
  final double size;
  final double stroke;
  final Color? fill;
  final Color? track;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final target = value.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, v, child) => CustomPaint(
          painter: _RingPainter(
            value: v,
            stroke: stroke,
            track: track ?? scheme.onSurface.withValues(alpha: 0.12),
            fill: fill ?? scheme.primary,
          ),
          child: child,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.stroke,
    required this.track,
    required this.fill,
  });

  final double value;
  final double stroke;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arc, 0, math.pi * 2, false, paint..color = track);
    if (value > 0) {
      canvas.drawArc(
        arc,
        -math.pi / 2,
        math.pi * 2 * value,
        false,
        paint..color = fill,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.fill != fill || old.track != track;
}

/// The GymRoam mark: a lime tile with a dumbbell.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD8FF5C), AppColors.lime],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.lime.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(LucideIcons.dumbbell, size: size * 0.5, color: AppColors.navy),
    ),
  );
}

/// Placeholder cards while a list loads.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4, this.coverHeight = 132});

  final int count;
  final double coverHeight;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final live =
        AppTheme.liveEffects && !MediaQuery.disableAnimationsOf(context);
    final base = scheme.onSurface.withValues(alpha: 0.08);
    return Semantics(
      label: l.loading,
      child: ExcludeSemantics(
        child: Skeletonizer(
          effect: live
              ? ShimmerEffect(
                  baseColor: base,
                  highlightColor: scheme.onSurface.withValues(alpha: 0.18),
                )
              : SolidColorEffect(color: base),
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              for (var i = 0; i < count; i++)
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Bone(
                        width: double.infinity,
                        height: coverHeight,
                        borderRadius: BorderRadius.zero,
                      ),
                      const Padding(
                        padding: EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [
                            Bone.text(words: 3),
                            Bone.text(words: 5, fontSize: 14),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
