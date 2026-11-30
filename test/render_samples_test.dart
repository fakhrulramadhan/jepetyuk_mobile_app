import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:jepretyuk_mobile_app/features/editor/composition_service.dart';
import 'package:jepretyuk_mobile_app/features/templates/photo_template.dart';

void main() {
  test('render sample strips for visual review', () async {
    final dir = Directory('C:/fltech-apps/aplikasi flutter/jepretyuk_mobile_app/jepretyuk_mobile_app/.samples');
    await dir.create(recursive: true);
    final tmp = await Directory.systemTemp.createTemp('sample_photos_');
    final paths = <String>[];
    final palette = [
      img.ColorRgb8(214, 148, 120),
      img.ColorRgb8(120, 158, 196),
      img.ColorRgb8(196, 158, 120),
      img.ColorRgb8(148, 190, 158),
    ];
    for (var i = 0; i < 4; i++) {
      final image = img.Image(width: 600, height: 400);
      img.fill(image, color: palette[i]);
      for (var y = 0; y < 400; y += 40) {
        img.fillRect(
          image,
          x1: 0,
          y1: y,
          x2: 600,
          y2: y + 20,
          color: palette[(i + 1) % 4],
        );
      }
      final file = File('${tmp.path}/photo_$i.png');
      await file.writeAsBytes(img.encodePng(image));
      paths.add(file.path);
    }

    const service = CompositionService();
    final picks = ['jakarta-neon', 'bali-sunset', 'batik-kawung', 'kafe-kita', 'struk-kopi'];
    for (final id in picks) {
      final template = PhotoTemplate.all.firstWhere((t) => t.id == id);
      final result = await service.compose(
        photoPaths: paths,
        template: template,
      );
      await File('${dir.path}/$id.png').writeAsBytes(result.bytes);
    }
    await tmp.delete(recursive: true);
  });
}
