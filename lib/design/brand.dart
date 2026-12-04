import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// The MyChallenge mark: the N of the previous logo, drawn as one ribbon. It
/// comes in low on the left, turns over the top, drops, and leaves high on
/// the right — where it picks up the mint of a win.
///
/// On its indigo tile it is the logo: the app icon, the launch screen and
/// [BrandLogo]. Without the tile it is the glyph: the loader, the confetti
/// and anywhere a small decorative mark is needed.
///
/// [from] and [to] are the part of the ribbon that is drawn, as fractions of
/// its length, so it can be animated along its own path.
class BrandMonogram {
  BrandMonogram._();

  static const double _slope = 54.5 * math.pi / 180;
  static const double _turn = 0.076;
  static const double _weight = 0.074;

  /// Stroke of the glyph as a fraction of its box: heavier than on the tile,
  /// so it holds at loader sizes.
  static const double glyphWeight = 0.115;

  /// Centre line of the ribbon inside [art], running [reach] past its left
  /// and right edges (or stopping short of them when negative).
  static Path ribbon(Rect art, {double reach = 0}) {
    final s = art.shortestSide;
    final c = art.center;
    final r = s * _turn;
    final along = Offset(math.cos(_slope), -math.sin(_slope));
    final across = Offset(math.sin(_slope), math.cos(_slope));

    final peak = Offset(c.dx - r, c.dy - s * 0.236);
    final valley = Offset(c.dx + r, c.dy + s * 0.236);
    final rise = peak - across * r;
    final leave = valley + across * r;
    final run = (rise.dx - (art.left - reach)) / along.dx;
    final start = rise - along * run;
    final end = leave + along * run;
    final sweep = math.pi - (math.pi / 2 - _slope);

    return Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(rise.dx, rise.dy)
      ..arcTo(Rect.fromCircle(center: peak, radius: r), -sweep, sweep, false)
      ..lineTo(c.dx, valley.dy)
      ..arcTo(Rect.fromCircle(center: valley, radius: r), math.pi, -sweep, false)
      ..lineTo(end.dx, end.dy);
  }

  /// The lit indigo ground the ribbon runs through.
  static void paintField(Canvas canvas, Rect rect) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5654FB), AppColors.indigo, Color(0xFF2B2AD0)],
          stops: [0, 0.5, 1],
        ).createShader(rect),
    );
    void bloom(Alignment at, double radius, Color color) {
      final center = at.withinRect(rect);
      final r = rect.shortestSide * radius;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      );
    }

    bloom(const Alignment(-0.9, -1.0), 0.8, AppColors.indigoBright.withValues(alpha: 0.7));
    bloom(const Alignment(1.0, 1.0), 0.75, AppColors.ink.withValues(alpha: 0.38));
  }

  /// Paints the ribbon for a tile occupying [art]. The caller clips.
  static void paintRibbon(
    Canvas canvas,
    Rect art, {
    double from = 0,
    double to = 1,
    double reach = 0,
  }) {
    final a = from.clamp(0.0, 1.0);
    final b = to.clamp(0.0, 1.0);
    if (b <= a) return;

    final s = art.shortestSide;
    final weight = s * _weight;
    var path = ribbon(art, reach: reach + weight);
    Offset? head;
    if (a > 0 || b < 1) {
      final metric = path.computeMetrics().first;
      if (b < 1) head = metric.getTangentForOffset(metric.length * b)?.position;
      path = metric.extractPath(metric.length * a, metric.length * b);
    }

    // A soft cast shadow lifts the ribbon off the tile.
    canvas.drawPath(
      path.shift(Offset(0, s * 0.012)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.ink.withValues(alpha: 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.022),
    );
    canvas.drawPath(
      path,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(
          colors: [Colors.white, Colors.white, AppColors.mintBright],
          stops: [0, 0.6, 0.97],
        ).createShader(art),
    );

    // While the ribbon is still being drawn, its tip glows.
    if (head != null) {
      canvas.drawCircle(
        head,
        weight * 1.1,
        Paint()
          ..color = AppColors.mintBright.withValues(alpha: 0.85)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, weight * 0.7),
      );
    }
  }

  /// Centre line of the glyph inside [box]: the ribbon, stopped short of the
  /// edges so its round ends stay inside.
  static Path glyph(Rect box) =>
      ribbon(box, reach: -box.shortestSide * glyphWeight * 0.72);

  /// Paints the ribbon alone, with round ends. [color] turns to [accent] on
  /// the last rise.
  static void paintGlyph(
    Canvas canvas,
    Rect box, {
    required Color color,
    required Color accent,
    double from = 0,
    double to = 1,
  }) {
    final a = from.clamp(0.0, 1.0);
    final b = to.clamp(0.0, 1.0);
    if (b <= a) return;

    var path = glyph(box);
    if (a > 0 || b < 1) {
      final metric = path.computeMetrics().first;
      path = metric.extractPath(metric.length * a, metric.length * b);
    }
    canvas.drawPath(
      path,
      Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = box.shortestSide * glyphWeight
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = LinearGradient(
          colors: [color, color, accent],
          stops: const [0, 0.58, 0.94],
        ).createShader(box),
    );
  }
}

/// The ribbon without its tile: the brand's smallest unit.
class BrandGlyph extends StatelessWidget {
  final double size;
  final Color color;
  final Color accent;
  final double from;
  final double to;

  const BrandGlyph({
    super.key,
    this.size = 24,
    this.color = AppColors.indigo,
    this.accent = AppColors.mint,
    this.from = 0,
    this.to = 1,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _GlyphPainter(color, accent, from, to)),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  final Color color;
  final Color accent;
  final double from;
  final double to;

  const _GlyphPainter(this.color, this.accent, this.from, this.to);

  @override
  void paint(Canvas canvas, Size size) => BrandMonogram.paintGlyph(
        canvas,
        Offset.zero & size,
        color: color,
        accent: accent,
        from: from,
        to: to,
      );

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.accent != accent ||
      oldDelegate.from != from ||
      oldDelegate.to != to;
}

/// Paints the logo: the N ribbon through its indigo tile.
///
/// With [corner] at 0 the tile is full-bleed, so the OS can apply its own
/// mask; otherwise it is the corner radius as a fraction of the side.
void paintBrandTile(
  Canvas canvas,
  Rect rect, {
  double corner = 0,
  double from = 0,
  double to = 1,
}) {
  canvas.save();
  if (corner > 0) {
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        rect,
        Radius.circular(rect.shortestSide * corner),
      ),
    );
  } else {
    canvas.clipRect(rect);
  }
  BrandMonogram.paintField(canvas, rect);
  BrandMonogram.paintRibbon(canvas, rect, from: from, to: to);
  canvas.restore();
}

/// The monogram on its rounded tile, as it appears on the home screen.
class BrandTile extends StatelessWidget {
  /// Corner radius as a fraction of the side.
  static const double corner = 0.235;

  /// Side of the tile on the launch screen. The native launch image is
  /// rendered at this size so the splash can take over from it in place.
  static const double launchSize = 108;

  final double size;
  final double from;
  final double to;

  const BrandTile({super.key, this.size = 64, this.from = 0, this.to = 1});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _TilePainter(from, to)),
    );
  }
}

class _TilePainter extends CustomPainter {
  final double from;
  final double to;

  const _TilePainter(this.from, this.to);

  @override
  void paint(Canvas canvas, Size size) => paintBrandTile(
        canvas,
        Offset.zero & size,
        corner: BrandTile.corner,
        from: from,
        to: to,
      );

  @override
  bool shouldRepaint(_TilePainter oldDelegate) =>
      oldDelegate.from != from || oldDelegate.to != to;
}

/// The name, set in the display face.
class BrandWordmark extends StatelessWidget {
  final double size;
  final Color color;

  const BrandWordmark({
    super.key,
    this.size = 26,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      'MyChallenge',
      maxLines: 1,
      softWrap: false,
      style: AppText.display(
        size: size,
        weight: FontWeight.w800,
        color: color,
        letterSpacing: -0.035 * size,
        height: 1,
      ),
    );
  }
}

/// Tile and name side by side. [height] is the height of the tile.
class BrandLogo extends StatelessWidget {
  final double height;
  final bool onDark;

  const BrandLogo({super.key, this.height = 36, this.onDark = true});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'MyChallenge',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrandTile(size: height),
          SizedBox(width: height * 0.3),
          BrandWordmark(
            size: height * 0.66,
            color: onDark ? Colors.white : AppColors.ink,
          ),
        ],
      ),
    );
  }
}
