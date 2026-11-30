import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:jepretyuk_mobile_app/features/editor/composition_service.dart';
import 'package:jepretyuk_mobile_app/features/templates/photo_template.dart';

void main() {
  late Directory directory;
  late List<String> paths;
  const service = CompositionService();

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('jepretyuk_test_');
    final png = img.encodePng(
      img.Image(width: 160, height: 100)
        ..clear(img.ColorRgb8(240, 100, 80)),
    );
    paths = [];
    for (var index = 0; index < 4; index++) {
      final file = File('${directory.path}/photo_$index.png');
      await file.writeAsBytes(png);
      paths.add(file.path);
    }
  });

  tearDown(() async => directory.delete(recursive: true));

  test('memetakan setiap foto ke slot strip dengan crop center 3:2', () async {
    final template = PhotoTemplate.all.first;
    for (var count = 1; count <= 4; count++) {
      final result = await service.compose(
        photoPaths: paths.take(count).toList(),
        template: template,
      );
      final decoded = img.decodePng(result.bytes)!;
      expect(result.photoCount, count);
      expect(result.width, CompositionService.outputWidth);
      expect(result.height, greaterThan(count * CompositionService.photoHeight));
      // Canvas keeps the template background color around the photo grid.
      expect(decoded.getPixel(4, 4).r, template.background.r * 255);
    }
  });

  test('memusatkan grid foto di kanvas dan menggambar motif', () async {
    final template = PhotoTemplate.all.firstWhere(
      (item) => item.pattern == TemplatePattern.batikKawung,
    );
    final result = await service.compose(
      photoPaths: [paths.first],
      template: template,
    );
    final decoded = img.decodePng(result.bytes)!;
    final centerY = result.height ~/ 2;
    // Photo slot is horizontally centered on the strip.
    final photoPixel = decoded.getPixel(result.width ~/ 2, centerY);
    expect(photoPixel.r, 240);
    expect(photoPixel.g, 100);
    // Left gutter keeps the template background instead of the photo.
    final gutter = decoded.getPixel(20, centerY);
    expect(gutter.g, isNot(100));
    // Motif is painted on the background: at least one gutter pixel differs
    // from the flat background color.
    var patterned = false;
    for (var y = 0; y < result.height; y += 7) {
      final pixel = decoded.getPixel(10, y);
      if (pixel.r != (template.background.r * 255).round() ||
          pixel.g != (template.background.g * 255).round()) {
        patterned = true;
        break;
      }
    }
    expect(patterned, isTrue);
  });

  test('menolak jumlah foto kosong dan lebih dari enam', () async {    await expectLater(
      service.compose(photoPaths: [], template: PhotoTemplate.all.first),
      throwsArgumentError,
    );
    await expectLater(
      service.compose(
        photoPaths: [...paths, ...paths, paths.first],
        template: PhotoTemplate.all.first,
      ),
      throwsArgumentError,
    );
  });

  test('melaporkan foto sumber yang hilang', () async {
    await expectLater(
      service.compose(
        photoPaths: ['${directory.path}/missing.jpg'],
        template: PhotoTemplate.all.first,
      ),
      throwsA(isA<FileSystemException>()),
    );
  });
}
