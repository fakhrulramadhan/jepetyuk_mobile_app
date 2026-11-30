import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'photo_template.dart';

/// Paints the floral, batik and playful motifs used as template backgrounds.
class TemplatePatternPainter extends CustomPainter {
  const TemplatePatternPainter({
    required this.pattern,
    required this.color,
    this.secondary,
    this.density = 1,
  });

  final TemplatePattern pattern;
  final Color color;
  final Color? secondary;
  final double density;

  Color get _secondary => secondary ?? color;

  @override
  void paint(Canvas canvas, Size size) {
    switch (pattern) {
      case TemplatePattern.none:
        return;
      case TemplatePattern.floral:
        _paintFloral(canvas, size);
      case TemplatePattern.tropical:
        _paintTropical(canvas, size);
      case TemplatePattern.batikKawung:
        _paintKawung(canvas, size);
      case TemplatePattern.batikParang:
        _paintParang(canvas, size);
      case TemplatePattern.megaMendung:
        _paintMegaMendung(canvas, size);
      case TemplatePattern.wayang:
        _paintWayang(canvas, size);
      case TemplatePattern.tenun:
        _paintTenun(canvas, size);
      case TemplatePattern.polkadot:
        _paintPolkadot(canvas, size);
      case TemplatePattern.terrazzo:
        _paintTerrazzo(canvas, size);
    }
  }

  void _paintFloral(Canvas canvas, Size size) {
    final petal = Paint()..color = color.withValues(alpha: 0.2);
    final petalAlt = Paint()..color = _secondary.withValues(alpha: 0.16);
    final core = Paint()..color = color.withValues(alpha: 0.38);
    final step = 34.0 / density;
    var row = 0;
    for (var y = 14.0; y < size.height + step; y += step) {
      final shift = row.isEven ? 0.0 : step / 2;
      for (var x = shift; x < size.width + step; x += step) {
        _flower(
          canvas,
          Offset(x, y),
          row.isEven ? 6 : 4.5,
          row.isEven ? petal : petalAlt,
          core,
        );
      }
      row++;
    }
  }

  void _flower(
    Canvas canvas,
    Offset center,
    double radius,
    Paint petal,
    Paint core,
  ) {
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 5;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * radius * 0.66,
        radius * 0.44,
        petal,
      );
    }
    canvas.drawCircle(center, radius * 0.26, core);
  }

  void _paintTropical(Canvas canvas, Size size) {
    final leaf = Paint()..color = color.withValues(alpha: 0.18);
    final vein = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    const step = 46.0;
    var row = 0;
    for (var y = 10.0; y < size.height + step; y += step) {
      final shift = row.isEven ? 0.0 : step / 2;
      for (var x = shift; x < size.width + step; x += step) {
        final angle = row.isEven ? -0.5 : 0.7;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(angle);
        final path = Path()
          ..moveTo(0, -11)
          ..quadraticBezierTo(7, -2, 0, 11)
          ..quadraticBezierTo(-7, -2, 0, -11)
          ..close();
        canvas.drawPath(path, leaf);
        canvas.drawLine(const Offset(0, -9), const Offset(0, 9), vein);
        canvas.restore();
      }
      row++;
    }
  }

  void _paintKawung(Canvas canvas, Size size) {
    final lobe = Paint()..color = color.withValues(alpha: 0.16);
    final core = Paint()..color = color.withValues(alpha: 0.34);
    const step = 32.0;
    var row = 0;
    for (var y = 12.0; y < size.height + step; y += step) {
      final shift = row.isEven ? 0.0 : step / 2;
      for (var x = shift; x < size.width + step; x += step) {
        for (final direction in const [
          Offset(0, -1),
          Offset(1, 0),
          Offset(0, 1),
          Offset(-1, 0),
        ]) {
          for (var distance = 3.0; distance <= 8.0; distance += 0.6) {
            canvas.drawCircle(Offset(x, y) + direction * distance, 2.4, lobe);
          }
        }
        canvas.drawCircle(Offset(x, y), 1.5, core);
      }
      row++;
    }
  }

  void _paintParang(Canvas canvas, Size size) {
    final stroke = Paint()..color = color.withValues(alpha: 0.24);
    final bead = Paint()..color = _secondary.withValues(alpha: 0.4);
    const spacing = 24.0;
    for (var startX = -size.height; startX < size.width; startX += spacing) {
      for (var t = 0.0; t < size.height; t += 3) {
        final wave = math.sin(t / 12) * 2.6;
        canvas.drawCircle(Offset(startX + t + wave, t), 1.5, stroke);
      }
      for (var t = 6.0; t < size.height; t += 14) {
        final wave = math.sin(t / 12) * 2.6;
        canvas.drawCircle(Offset(startX + t + wave + 7, t + 3), 0.9, bead);
      }
    }
  }

  void _paintMegaMendung(Canvas canvas, Size size) {
    final outer = Paint()..color = color.withValues(alpha: 0.12);
    final middle = Paint()..color = color.withValues(alpha: 0.18);
    final inner = Paint()..color = _secondary.withValues(alpha: 0.26);
    const stepX = 44.0;
    const stepY = 30.0;
    var row = 0;
    for (var y = 14.0; y < size.height + stepY; y += stepY) {
      final shift = row.isEven ? 0.0 : stepX / 2;
      for (var x = shift; x < size.width + stepX; x += stepX) {
        final center = Offset(x, y);
        canvas.drawCircle(center, 13, outer);
        canvas.drawCircle(center, 9, middle);
        canvas.drawCircle(center, 5, inner);
      }
      row++;
    }
  }

  void _paintWayang(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final dot = Paint()..color = _secondary.withValues(alpha: 0.3);
    const step = 40.0;
    var row = 0;
    for (var y = 16.0; y < size.height + step; y += step) {
      final shift = row.isEven ? 0.0 : step / 2;
      for (var x = shift; x < size.width + step; x += step) {
        // Gunungan-inspired curl: a spiral with a small bead.
        final path = Path()..moveTo(x, y + 8);
        path.cubicTo(x - 10, y + 8, x - 10, y - 6, x, y - 6);
        path.cubicTo(x + 8, y - 6, x + 8, y + 3, x + 1, y + 3);
        canvas.drawPath(path, line);
        canvas.drawCircle(Offset(x + 1, y + 3), 1.4, dot);
        canvas.drawCircle(Offset(x, y + 8), 1.1, dot);
      }
      row++;
    }
  }

  void _paintTenun(Canvas canvas, Size size) {
    final band = Paint()..color = color.withValues(alpha: 0.14);
    final accent = Paint()..color = _secondary.withValues(alpha: 0.26);
    const step = 26.0;
    var row = 0;
    for (var y = 0.0; y < size.height + step; y += step) {
      final shift = row.isEven ? 0.0 : step / 2;
      for (var x = shift; x < size.width + step; x += step) {
        final diamond = Path()
          ..moveTo(x, y - 7)
          ..lineTo(x + 7, y)
          ..lineTo(x, y + 7)
          ..lineTo(x - 7, y)
          ..close();
        canvas.drawPath(diamond, band);
        canvas.drawCircle(Offset(x, y), 1.6, accent);
      }
      row++;
    }
  }

  void _paintPolkadot(Canvas canvas, Size size) {
    final dot = Paint()..color = color.withValues(alpha: 0.16);
    final dotAlt = Paint()..color = _secondary.withValues(alpha: 0.2);
    const step = 26.0;
    var row = 0;
    for (var y = 10.0; y < size.height + step; y += step) {
      final shift = row.isEven ? 0.0 : step / 2;
      for (var x = shift; x < size.width + step; x += step) {
        canvas.drawCircle(
          Offset(x, y),
          row.isEven ? 2.6 : 1.8,
          row.isEven ? dot : dotAlt,
        );
      }
      row++;
    }
  }

  void _paintTerrazzo(Canvas canvas, Size size) {
    final random = math.Random(7);
    final chips = [
      Paint()..color = color.withValues(alpha: 0.18),
      Paint()..color = _secondary.withValues(alpha: 0.22),
      Paint()..color = color.withValues(alpha: 0.1),
    ];
    final count = (size.width * size.height / 900).round().clamp(12, 90);
    for (var i = 0; i < count; i++) {
      final center = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final radius = 1.2 + random.nextDouble() * 2.6;
      final sides = 3 + random.nextInt(3);
      final path = Path();
      for (var s = 0; s < sides; s++) {
        final angle = s * 2 * math.pi / sides + random.nextDouble();
        final point =
            center + Offset(math.cos(angle), math.sin(angle)) * radius;
        if (s == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      canvas.drawPath(path, chips[i % chips.length]);
    }
  }

  @override
  bool shouldRepaint(TemplatePatternPainter oldDelegate) =>
      oldDelegate.pattern != pattern ||
      oldDelegate.color != color ||
      oldDelegate.secondary != secondary ||
      oldDelegate.density != density;
}

/// Miniature photobooth strip rendered from a [PhotoTemplate] definition.
class TemplateThumbnail extends StatelessWidget {
  const TemplateThumbnail({
    required this.template,
    this.photoCount = 4,
    this.showBrand = true,
    this.showHeader = true,
    this.showTagline = true,
    this.borderColor,
    this.borderWidth = 1,
    this.radius = 14,
    this.patternDensity = 1,
    super.key,
  });

  final PhotoTemplate template;
  final int photoCount;
  final bool showBrand;
  final bool showHeader;
  final bool showTagline;
  final Color? borderColor;
  final double borderWidth;
  final double radius;
  final double patternDensity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      decoration: BoxDecoration(
        gradient: template.gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? template.accent.withValues(alpha: 0.28),
          width: borderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.09),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(math.max(radius - 6, 2)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (template.pattern != TemplatePattern.none)
              Positioned.fill(
                child: CustomPaint(
                  painter: TemplatePatternPainter(
                    pattern: template.pattern,
                    color: template.accent,
                    secondary: template.accentSoft,
                    density: patternDensity,
                  ),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showHeader && template.header != null) ...[
                  _Header(template: template),
                  const SizedBox(height: 7),
                ],
                Expanded(
                  child: _PhotoSlots(
                    template: template,
                    photoCount: photoCount,
                  ),
                ),
                if (showBrand) ...[
                  const SizedBox(height: 7),
                  _Footer(template: template, showTagline: showTagline),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.template});

  final PhotoTemplate template;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              template.header!,
              maxLines: 1,
              style: TextStyle(
                color: template.accent,
                fontSize: 8.5,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        if (template.badge != null) ...[
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
            decoration: BoxDecoration(
              color: template.softAccent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              template.badge!,
              style: TextStyle(
                color: template.accent,
                fontSize: 5.5,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.template, required this.showTagline});

  final PhotoTemplate template;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 1.6,
          width: 40,
          decoration: BoxDecoration(
            color: template.accent.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'JEPRETYUK',
            style: TextStyle(
              color: template.accent,
              fontSize: 6.5,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (showTagline && template.tagline != null) ...[
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              template.tagline!,
              maxLines: 1,
              style: TextStyle(
                color: template.accent.withValues(alpha: 0.72),
                fontSize: 5.5,
                letterSpacing: 0.3,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PhotoSlots extends StatelessWidget {
  const _PhotoSlots({required this.template, required this.photoCount});

  final PhotoTemplate template;
  final int photoCount;

  @override
  Widget build(BuildContext context) {
    final count = photoCount.clamp(1, 6);
    if (template.layout == PhotoLayout.receipt) {
      return GridView.count(
        crossAxisCount: count > 3 ? 2 : 1,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
        physics: const NeverScrollableScrollPhysics(),
        children: [for (var i = 0; i < count; i++) _photoTile()],
      );
    }
    if (template.layout == PhotoLayout.horizontal) {
      return Row(
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i == count - 1 ? 0 : 4),
                child: _photoTile(),
              ),
            ),
        ],
      );
    }
    if (template.layout == PhotoLayout.collage ||
        template.layout == PhotoLayout.grid) {
      return GridView.count(
        crossAxisCount: count > 1 ? 2 : 1,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
        physics: const NeverScrollableScrollPhysics(),
        children: [for (var i = 0; i < count; i++) _photoTile()],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: i == count - 1 ? 0 : 4),
              child: _photoTile(),
            ),
          ),
      ],
    );
  }

  Widget _photoTile() {
    final radius = switch (template.frameShape) {
      FrameShape.rounded => BorderRadius.circular(6),
      FrameShape.sharp => BorderRadius.circular(1),
      FrameShape.polaroid => BorderRadius.circular(3),
      FrameShape.arch => const BorderRadius.vertical(
        top: Radius.circular(14),
        bottom: Radius.circular(3),
      ),
    };
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              template.accent.withValues(alpha: 0.05),
              template.frame,
            ),
            Color.alphaBlend(
              template.accent.withValues(alpha: 0.15),
              template.frame,
            ),
          ],
        ),
        border: Border.all(
          color: template.accent.withValues(alpha: 0.3),
          width: .8,
        ),
        borderRadius: radius,
      ),
      child: Icon(
        Icons.photo_camera_outlined,
        size: 13,
        color: template.accent.withValues(alpha: 0.5),
      ),
    );
  }
}
