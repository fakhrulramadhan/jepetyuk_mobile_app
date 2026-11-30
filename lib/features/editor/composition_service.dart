import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import '../templates/photo_template.dart';

class PhotoComposition {
  const PhotoComposition({
    required this.bytes,
    required this.width,
    required this.height,
    required this.photoCount,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final int photoCount;
}

class CompositionService {
  const CompositionService();

  static const outputWidth = 720;
  // Keep the strip frame and template styling visible around smaller photos.
  static const photoWidth = 520;
  static const photoHeight = 312;

  Future<PhotoComposition> compose({
    required List<String> photoPaths,
    required PhotoTemplate template,
    PhotoLayout? layout,
    double brightness = 0,
    double contrast = 1,
    double saturation = 1,
    int rotationQuarterTurns = 0,
    bool addShadow = false,
    String? eventName,
  }) async {
    if (photoPaths.isEmpty || photoPaths.length > 6) {
      throw ArgumentError.value(photoPaths.length, 'photoPaths.length');
    }

    final decoded = <img.Image>[];
    for (final path in photoPaths) {
      final file = File(path);
      if (!await file.exists()) {
        throw FileSystemException('Foto sumber tidak ditemukan', path);
      }
      final image = img.decodeImage(await file.readAsBytes());
      if (image == null) {
        throw FormatException('Foto tidak dapat dibaca', path);
      }
      decoded.add(image);
    }

    final margin = template.padding;
    final gap = template.spacing;
    final selectedLayout = layout ?? template.layout;
    final receipt = selectedLayout == PhotoLayout.receipt;
    final horizontal = selectedLayout == PhotoLayout.horizontal;
    final collage =
        selectedLayout == PhotoLayout.collage ||
        selectedLayout == PhotoLayout.grid;
    final columns = receipt
        ? (decoded.length > 3 ? 2 : 1)
        : horizontal
        ? decoded.length
        : (collage ? (decoded.length <= 2 ? decoded.length : 2) : 1);
    final rows = horizontal
        ? 1
        : collage || receipt
        ? (decoded.length / columns).ceil()
        : decoded.length;
    final slotWidth = receipt
        ? (decoded.length > 3 ? 270 : photoWidth)
        : horizontal
        ? photoWidth
        : (collage ? ((outputWidth - margin * 2 - gap) ~/ 2) : photoWidth);
    final slotHeight = receipt
        ? (decoded.length > 3 ? 210 : photoHeight)
        : horizontal
        ? photoHeight
        : (collage ? slotWidth * 3 ~/ 5 : photoHeight);
    final contentWidth = margin * 2 + columns * slotWidth + (columns - 1) * gap;
    final width = math.max(contentWidth, outputWidth);
    // Keep the photo grid horizontally centered on the strip.
    final offsetX = (width - contentWidth) ~/ 2;
    final headerHeight = template.header == null ? 0 : (receipt ? 112 : 62);
    final footerHeight = receipt ? 128 : 74;
    final height =
        margin * 2 +
        headerHeight +
        rows * slotHeight +
        (rows - 1) * gap +
        footerHeight;
    final canvas = img.Image(width: width, height: height);
    _paintBackground(canvas, template);
    _paintPattern(canvas, template);

    final headerText = template.header;
    if (headerText != null) {
      final tagline = receipt ? null : template.tagline;
      final widest = math.max(
        _textWidth(img.arial24, headerText),
        tagline == null ? 0 : _textWidth(img.arial14, tagline),
      );
      // Soft plate keeps the title readable on busy batik/floral motifs.
      if (template.pattern != TemplatePattern.none) {
        img.fillRect(
          canvas,
          x1: width ~/ 2 - widest ~/ 2 - 26,
          y1: margin + 4,
          x2: width ~/ 2 + widest ~/ 2 + 26,
          y2: margin + (tagline == null ? 44 : 64),
          color: _colorWithAlpha(template.background, 214),
          radius: 18,
        );
      }      _drawCenteredText(
        canvas,
        headerText,
        font: img.arial24,
        y: margin + 14,
        color: _color(template.accent),
      );
      if (tagline != null) {
        _drawCenteredText(
          canvas,
          tagline,
          font: img.arial14,
          y: margin + 42,
          color: _colorWithAlpha(template.accent, 190),
        );
      }
    }
    for (var index = 0; index < decoded.length; index++) {
      final column = index % columns;
      final row = index ~/ columns;
      final left = offsetX + margin + column * (slotWidth + gap);
      final top = margin + headerHeight + row * (slotHeight + gap);
      if (addShadow) {
        img.fillRect(
          canvas,
          x1: left + 4,
          y1: top + 5,
          x2: left + slotWidth + 5,
          y2: top + slotHeight + 6,
          color: img.ColorRgba8(0, 0, 0, 38),
          radius: _cornerRadius(template),
        );
      }
      // Photo frame: a slightly larger rounded plate behind the photo.
      img.fillRect(
        canvas,
        x1: left - 5,
        y1: top - 5,
        x2: left + slotWidth + 4,
        y2: top + slotHeight + 4,
        color: _color(template.frame),
        radius: _cornerRadius(template) + 4,
      );
      final source = decoded[index];
      final targetRatio = slotWidth / slotHeight;
      final sourceRatio = source.width / source.height;
      final cropWidth = sourceRatio > targetRatio
          ? (source.height * targetRatio).round()
          : source.width;
      final cropHeight = sourceRatio > targetRatio
          ? source.height
          : (source.width / targetRatio).round();
      final cropped = img.copyCrop(
        source,
        x: (source.width - cropWidth) ~/ 2,
        y: (source.height - cropHeight) ~/ 2,
        width: cropWidth,
        height: cropHeight,
      );
      var fitted = img.copyResize(
        cropped,
        width: slotWidth,
        height: slotHeight,
        interpolation: img.Interpolation.average,
      );
      if (rotationQuarterTurns % 4 != 0) {
        fitted = img.copyRotate(
          fitted,
          angle: (rotationQuarterTurns % 4) * 90,
        );
      }
      if (brightness != 0 || contrast != 1 || saturation != 1) {
        fitted = img.adjustColor(
          fitted,
          brightness: brightness,
          contrast: contrast,
          saturation: saturation,
        );
      }
      img.compositeImage(
        canvas,
        fitted,
        dstX: left,
        dstY: top,
        blend: img.BlendMode.direct,
        mask: _roundedMask(slotWidth, slotHeight, _cornerRadius(template)),
      );
    }

    _paintFooter(canvas, template, eventName, height, width);
    return PhotoComposition(
      bytes: Uint8List.fromList(img.encodePng(canvas)),
      width: width,
      height: height,
      photoCount: photoPaths.length,
    );
  }

  int _cornerRadius(PhotoTemplate template) {
    return switch (template.frameShape) {
      FrameShape.rounded => 18,
      FrameShape.sharp => 2,
      FrameShape.polaroid => 6,
      FrameShape.arch => 26,
    };
  }

  /// Builds a grayscale mask so photos get soft rounded corners.
  img.Image _roundedMask(int width, int height, int radius) {
    // Three channels so the default luminance mask channel reads as opaque.
    final mask = img.Image(width: width, height: height);
    img.fill(mask, color: img.ColorRgb8(0, 0, 0));
    img.fillRect(
      mask,
      x1: 0,
      y1: 0,
      x2: width - 1,
      y2: height - 1,
      color: img.ColorRgb8(255, 255, 255),
      radius: radius,
    );
    return mask;
  }

  void _paintBackground(img.Image canvas, PhotoTemplate template) {
    final start = template.background;
    final end = template.backgroundEnd ?? template.background;
    for (var y = 0; y < canvas.height; y++) {
      final t = canvas.height <= 1 ? 0.0 : y / (canvas.height - 1);
      final color = img.ColorRgb8(
        _lerp(start.r, end.r, t),
        _lerp(start.g, end.g, t),
        _lerp(start.b, end.b, t),
      );
      img.drawLine(
        canvas,
        x1: 0,
        y1: y,
        x2: canvas.width - 1,
        y2: y,
        color: color,
      );
    }
  }

  int _lerp(double from, double to, double t) =>
      ((from + (to - from) * t) * 255).round().clamp(0, 255);

  void _paintFooter(
    img.Image canvas,
    PhotoTemplate template,
    String? eventName,
    int height,
    int width,
  ) {
    final accent = _color(template.accent);
    final footerY = height - 58;
    img.drawLine(
      canvas,
      x1: width ~/ 2 - 52,
      y1: footerY - 14,
      x2: width ~/ 2 + 52,
      y2: footerY - 14,
      color: accent,
      thickness: template.style == TemplateStyle.retro ? 4 : 2,
    );
    final brand = eventName == null || eventName.trim().isEmpty
        ? 'JEPRETYUK'
        : eventName.trim();
    _drawCenteredText(
      canvas,
      brand,
      font: img.arial14,
      y: footerY,
      color: accent,
    );
    final note = template.footerNote;
    if (note != null) {
      _drawCenteredText(
        canvas,
        note,
        font: img.arial14,
        y: footerY + 18,
        color: _colorWithAlpha(template.accent, 170),
      );
    }
  }

  void _drawCenteredText(
    img.Image canvas,
    String text, {
    required img.BitmapFont font,
    required int y,
    required img.Color color,
  }) {
    img.drawString(canvas, text, font: font, y: y, color: color);
  }

  int _textWidth(img.BitmapFont font, String text) {
    var width = 0;
    for (final unit in text.codeUnits) {
      final character = font.characters[unit];
      if (character != null) width += character.xAdvance;
    }
    return width;
  }

  void _paintPattern(img.Image canvas, PhotoTemplate template) {
    switch (template.pattern) {
      case TemplatePattern.none:
        return;
      case TemplatePattern.floral:
        _paintFloral(canvas, template.accent, template.accentSoft);
      case TemplatePattern.tropical:
        _paintTropical(canvas, template.accent);
      case TemplatePattern.batikKawung:
        _paintBatikKawung(canvas, template.accent);
      case TemplatePattern.batikParang:
        _paintBatikParang(canvas, template.accent, template.accentSoft);
      case TemplatePattern.megaMendung:
        _paintMegaMendung(canvas, template.accent, template.accentSoft);
      case TemplatePattern.wayang:
        _paintWayang(canvas, template.accent, template.accentSoft);
      case TemplatePattern.tenun:
        _paintTenun(canvas, template.accent, template.accentSoft);
      case TemplatePattern.polkadot:
        _paintPolkadot(canvas, template.accent, template.accentSoft);
      case TemplatePattern.terrazzo:
        _paintTerrazzo(canvas, template.accent, template.accentSoft);
    }
  }

  void _paintFloral(img.Image canvas, Color accent, Color? secondary) {
    final petal = _colorWithAlpha(accent, 62);
    final petalAlt = _colorWithAlpha(secondary ?? accent, 52);
    final core = _colorWithAlpha(accent, 104);
    final dot = _colorWithAlpha(accent, 40);
    const step = 108;
    var row = 0;
    for (var y = 48; y < canvas.height + step; y += step) {
      final shift = row.isEven ? 0 : step ~/ 2;
      for (var x = -24 + shift; x < canvas.width + step; x += step) {
        _flower(
          canvas,
          x,
          y,
          row.isEven ? 21 : 15,
          row.isEven ? petal : petalAlt,
          core,
        );
        img.fillCircle(
          canvas,
          x: x + step ~/ 2,
          y: y + step ~/ 2,
          radius: 4,
          color: dot,
          antialias: true,
        );
      }
      row++;
    }
  }

  void _flower(
    img.Image canvas,
    int cx,
    int cy,
    int radius,
    img.Color petal,
    img.Color core,
  ) {
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 5;
      img.fillCircle(
        canvas,
        x: (cx + math.cos(angle) * radius * 0.66).round(),
        y: (cy + math.sin(angle) * radius * 0.66).round(),
        radius: (radius * 0.44).round(),
        color: petal,
        antialias: true,
      );
    }
    img.fillCircle(
      canvas,
      x: cx,
      y: cy,
      radius: (radius * 0.26).round(),
      color: core,
      antialias: true,
    );
  }

  void _paintTropical(img.Image canvas, Color accent) {
    final leaf = _colorWithAlpha(accent, 54);
    final vein = _colorWithAlpha(accent, 92);
    const step = 132;
    var row = 0;
    for (var y = 40; y < canvas.height + step; y += step) {
      final shift = row.isEven ? 0 : step ~/ 2;
      for (var x = -30 + shift; x < canvas.width + step; x += step) {
        final angle = row.isEven ? -0.5 : 0.7;
        final dx = math.cos(angle);
        final dy = math.sin(angle);
        for (var t = -34; t <= 34; t += 2) {
          final width = (1 - (t.abs() / 34)) * 13;
          img.fillCircle(
            canvas,
            x: (x + dx * t).round(),
            y: (y + dy * t).round(),
            radius: width.round().clamp(1, 13),
            color: leaf,
            antialias: true,
          );
        }
        img.drawLine(
          canvas,
          x1: (x - dx * 30).round(),
          y1: (y - dy * 30).round(),
          x2: (x + dx * 30).round(),
          y2: (y + dy * 30).round(),
          color: vein,
          thickness: 2,
        );
      }
      row++;
    }
  }

  void _paintBatikKawung(img.Image canvas, Color accent) {
    final lobe = _colorWithAlpha(accent, 46);
    final core = _colorWithAlpha(accent, 92);
    const step = 104;
    var row = 0;
    for (var y = 44; y < canvas.height + step; y += step) {
      final shift = row.isEven ? 0 : step ~/ 2;
      for (var x = -20 + shift; x < canvas.width + step; x += step) {
        const directions = [
          [0, -1],
          [1, 0],
          [0, 1],
          [-1, 0],
        ];
        for (final direction in directions) {
          // Elongated oval lobes around the center, as in kawung.
          for (var distance = 10; distance <= 26; distance += 2) {
            img.fillCircle(
              canvas,
              x: x + direction[0] * distance,
              y: y + direction[1] * distance,
              radius: 8,
              color: lobe,
              antialias: true,
            );
          }
        }
        img.fillCircle(
          canvas,
          x: x,
          y: y,
          radius: 5,
          color: core,
          antialias: true,
        );
        img.fillCircle(
          canvas,
          x: x + step ~/ 2,
          y: y + step ~/ 2,
          radius: 4,
          color: core,
          antialias: true,
        );
      }
      row++;
    }
  }

  void _paintBatikParang(img.Image canvas, Color accent, Color? secondary) {
    final stroke = _colorWithAlpha(accent, 58);
    final bead = _colorWithAlpha(secondary ?? accent, 96);
    const spacing = 76;
    for (
      var startX = -canvas.height;
      startX < canvas.width;
      startX += spacing
    ) {
      for (var t = 0; t < canvas.height; t += 6) {
        final wave = math.sin(t / 34) * 9;
        img.fillCircle(
          canvas,
          x: (startX + t + wave).round(),
          y: t,
          radius: 5,
          color: stroke,
          antialias: true,
        );
      }
      for (var t = 16; t < canvas.height; t += 44) {
        final wave = math.sin(t / 34) * 9;
        img.fillCircle(
          canvas,
          x: (startX + t + wave + 22).round(),
          y: t + 10,
          radius: 3,
          color: bead,
          antialias: true,
        );
      }
    }
  }

  void _paintMegaMendung(img.Image canvas, Color accent, Color? secondary) {
    final outer = _colorWithAlpha(accent, 34);
    final middle = _colorWithAlpha(accent, 46);
    final inner = _colorWithAlpha(secondary ?? accent, 62);
    const stepX = 132;
    const stepY = 92;
    var row = 0;
    for (var y = 46; y < canvas.height + stepY; y += stepY) {
      final shift = row.isEven ? 0 : stepX ~/ 2;
      for (var x = -30 + shift; x < canvas.width + stepX; x += stepX) {
        img.fillCircle(
          canvas,
          x: x,
          y: y,
          radius: 42,
          color: outer,
          antialias: true,
        );
        img.fillCircle(
          canvas,
          x: x,
          y: y,
          radius: 30,
          color: middle,
          antialias: true,
        );
        img.fillCircle(
          canvas,
          x: x,
          y: y,
          radius: 17,
          color: inner,
          antialias: true,
        );
      }
      row++;
    }
  }

  void _paintWayang(img.Image canvas, Color accent, Color? secondary) {
    final line = _colorWithAlpha(accent, 70);
    final dot = _colorWithAlpha(secondary ?? accent, 96);
    const step = 128;
    var row = 0;
    for (var y = 52; y < canvas.height + step; y += step) {
      final shift = row.isEven ? 0 : step ~/ 2;
      for (var x = -24 + shift; x < canvas.width + step; x += step) {
        // Gunungan-inspired spiral curl with a bead at the tail.
        var px = x.toDouble();
        var py = (y + 26).toDouble();
        var angle = 0.0;
        var radius = 26.0;
        while (radius > 2) {
          img.fillCircle(
            canvas,
            x: px.round(),
            y: py.round(),
            radius: 2,
            color: line,
            antialias: true,
          );
          angle += 0.32;
          radius -= 0.55;
          px = x + math.cos(angle) * radius;
          py = y + 26 + math.sin(angle) * radius;
        }
        img.fillCircle(
          canvas,
          x: x,
          y: y + 26,
          radius: 4,
          color: dot,
          antialias: true,
        );
      }
      row++;
    }
  }

  void _paintTenun(img.Image canvas, Color accent, Color? secondary) {
    final band = _colorWithAlpha(accent, 40);
    final bead = _colorWithAlpha(secondary ?? accent, 78);
    const step = 84;
    var row = 0;
    for (var y = 30; y < canvas.height + step; y += step) {
      final shift = row.isEven ? 0 : step ~/ 2;
      for (var x = -20 + shift; x < canvas.width + step; x += step) {
        final half = 22;
        img.fillPolygon(
          canvas,
          vertices: [
            img.Point(x, y - half),
            img.Point(x + half, y),
            img.Point(x, y + half),
            img.Point(x - half, y),
          ],
          color: band,
        );
        img.fillCircle(
          canvas,
          x: x,
          y: y,
          radius: 5,
          color: bead,
          antialias: true,
        );
      }
      row++;
    }
  }

  void _paintPolkadot(img.Image canvas, Color accent, Color? secondary) {
    final dot = _colorWithAlpha(accent, 44);
    final dotAlt = _colorWithAlpha(secondary ?? accent, 56);
    const step = 84;
    var row = 0;
    for (var y = 30; y < canvas.height + step; y += step) {
      final shift = row.isEven ? 0 : step ~/ 2;
      for (var x = -20 + shift; x < canvas.width + step; x += step) {
        img.fillCircle(
          canvas,
          x: x,
          y: y,
          radius: row.isEven ? 9 : 6,
          color: row.isEven ? dot : dotAlt,
          antialias: true,
        );
      }
      row++;
    }
  }

  void _paintTerrazzo(img.Image canvas, Color accent, Color? secondary) {
    final random = math.Random(11);
    final chips = [
      _colorWithAlpha(accent, 52),
      _colorWithAlpha(secondary ?? accent, 62),
      _colorWithAlpha(accent, 34),
    ];
    final count = (canvas.width * canvas.height / 9000).round().clamp(24, 220);
    for (var i = 0; i < count; i++) {
      final cx = random.nextInt(canvas.width);
      final cy = random.nextInt(canvas.height);
      final radius = 4 + random.nextInt(9);
      final sides = 3 + random.nextInt(3);
      final vertices = <img.Point>[];
      for (var s = 0; s < sides; s++) {
        final angle = s * 2 * math.pi / sides + random.nextDouble();
        vertices.add(
          img.Point(
            cx + math.cos(angle) * radius,
            cy + math.sin(angle) * radius,
          ),
        );
      }
      img.fillPolygon(
        canvas,
        vertices: vertices,
        color: chips[i % chips.length],
      );
    }
  }

  img.Color _color(Color color) => img.ColorRgb8(
    (color.r * 255).round(),
    (color.g * 255).round(),
    (color.b * 255).round(),
  );

  img.Color _colorWithAlpha(Color color, int alpha) => img.ColorRgba8(
    (color.r * 255).round(),
    (color.g * 255).round(),
    (color.b * 255).round(),
    alpha,
  );
}
