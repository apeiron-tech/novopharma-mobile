import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// The MyChallenge mark: a capsule on its way up, split by a bolt.
///
/// The capsule is the pharmacy counter; the bolt-shaped seam is the
/// challenge — and a nod to the zigzag of the previous logo. The leading
/// half is mint, the colour of the cross above the door.
///
/// [join] and [spark] animate it: at 0 the two halves are apart and the
/// sparkle is hidden, at 1 the mark is complete.
class BrandMark extends StatelessWidget {
  final double size;
  final bool onDark;
  final double join;
  final double spark;

  const BrandMark({
    super.key,
    this.size = 48,
    this.onDark = true,
    this.join = 1,
    this.spark = 1,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: BrandMarkPainter(onDark: onDark, join: join, spark: spark),
      ),
    );
  }
}

class BrandMarkPainter extends CustomPainter {
  final bool onDark;
  final double join;
  final double spark;

  const BrandMarkPainter({this.onDark = true, this.join = 1, this.spark = 1});

  static const double _tilt = -38 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    paintMark(canvas, Offset.zero & size, onDark: onDark, join: join, spark: spark);
  }

  /// Paints the mark inside [rect]. Shared by the widget, the app-icon tile
  /// and the asset renderer so there is a single source for the logo.
  static void paintMark(
    Canvas canvas,
    Rect rect, {
    bool onDark = true,
    double join = 1,
    double spark = 1,
  }) {
    final s = rect.shortestSide;
    final length = s * 0.70;
    final thickness = s * 0.34;
    final h = thickness / 2;
    final a = length * 0.10;
    final gap = s * 0.034;

    final capsule = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: length, height: thickness),
          Radius.circular(h),
        ),
      );

    // The bolt, top to bottom, in the capsule's own coordinates.
    final seam = [
      Offset(a, -h * 1.2),
      Offset(-a, h * 0.14),
      Offset(a, -h * 0.14),
      Offset(-a, h * 1.2),
    ];

    Path half(double side) {
      final polygon = Path()..moveTo(side * length, -h * 1.2);
      for (final p in seam) {
        polygon.lineTo(p.dx + side * gap / 2, p.dy);
      }
      polygon
        ..lineTo(side * length, h * 1.2)
        ..close();
      return Path.combine(PathOperation.intersect, capsule, polygon);
    }

    final trailColors = onDark
        ? const [Colors.white, Color(0xFFDADBFF)]
        : const [AppColors.indigoBright, AppColors.indigoDeep];
    const leadColors = [AppColors.mintBright, AppColors.mint];

    final t = join.clamp(0.0, 1.0);
    final apart = (1 - t) * s * 0.26;
    final alpha = t;

    canvas.save();
    canvas.translate(
      rect.left + rect.width * 0.47,
      rect.top + rect.height * 0.54,
    );
    canvas.rotate(_tilt);

    final bounds =
        Rect.fromCenter(center: Offset.zero, width: length, height: thickness);

    void drawHalf(double side, List<Color> colors) {
      canvas.save();
      canvas.translate(side * apart, 0);
      canvas.drawPath(
        half(side),
        Paint()
          ..isAntiAlias = true
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors[0].withValues(alpha: alpha),
              colors[1].withValues(alpha: alpha),
            ],
          ).createShader(bounds),
      );
      canvas.restore();
    }

    drawHalf(-1, trailColors);
    drawHalf(1, leadColors);
    canvas.restore();

    // The sparkle off the leading tip: the win.
    final k = spark.clamp(0.0, 1.0);
    if (k > 0) {
      final sparkColor = onDark ? Colors.white : AppColors.indigo;
      _star(
        canvas,
        Offset(rect.left + rect.width * 0.83, rect.top + rect.height * 0.19),
        s * 0.092 * k,
        sparkColor,
      );
      _star(
        canvas,
        Offset(rect.left + rect.width * 0.66, rect.top + rect.height * 0.105),
        s * 0.04 * k,
        sparkColor.withValues(alpha: 0.75),
      );
    }
  }

  static void _star(Canvas canvas, Offset c, double r, Color color) {
    if (r <= 0) return;
    final q = r * 0.16;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + q, c.dy - q, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + q, c.dy + q, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - q, c.dy + q, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - q, c.dy - q, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(BrandMarkPainter oldDelegate) =>
      oldDelegate.onDark != onDark ||
      oldDelegate.join != join ||
      oldDelegate.spark != spark;
}

/// The monogram: the N of the previous logo, drawn as one ribbon through an
/// indigo tile. It comes in low on the left, turns over the top, drops, and
/// leaves high on the right — where it picks up the mint of a win.
///
/// This is the app icon and the launch screen. [from] and [to] are the part
/// of the ribbon that is drawn, as fractions of its length, so the launch
/// animation can run it through the tile.
class BrandMonogram {
  BrandMonogram._();

  static const double _slope = 54.5 * math.pi / 180;
  static const double _turn = 0.076;
  static const double _weight = 0.074;

  /// Centre line of the ribbon inside [art], running [reach] past its left
  /// and right edges.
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
}

/// Paints the app icon: the N ribbon through its indigo tile.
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

/// Mark and name side by side. [height] is the height of the mark.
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
          BrandMark(size: height, onDark: onDark),
          SizedBox(width: height * 0.16),
          BrandWordmark(
            size: height * 0.66,
            color: onDark ? Colors.white : AppColors.ink,
          ),
        ],
      ),
    );
  }
}
