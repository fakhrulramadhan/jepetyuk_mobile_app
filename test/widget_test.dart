import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:jepretyuk_mobile_app/features/camera/camera_gateway.dart';
import 'package:jepretyuk_mobile_app/core/theme/app_theme.dart';
import 'package:jepretyuk_mobile_app/features/editor/composition_service.dart';
import 'package:jepretyuk_mobile_app/features/editor/editor_screen.dart';
import 'package:jepretyuk_mobile_app/features/editor/final_preview_screen.dart';
import 'package:jepretyuk_mobile_app/features/editor/photo_export_service.dart';
import 'package:jepretyuk_mobile_app/features/templates/photo_template.dart';
import 'package:jepretyuk_mobile_app/features/templates/template_gallery_screen.dart';
import 'package:jepretyuk_mobile_app/main.dart';

void main() {
  testWidgets('beranda menampilkan brand dan aksi utama', (tester) async {
    await tester.pumpWidget(const JepretYukApp());

    expect(find.text('JepretYuk'), findsOneWidget);
    expect(find.text('Senyum dulu, yuk!'), findsOneWidget);
    expect(find.text('Mulai Jepret'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Template'), findsNWidgets(2));
  });

  testWidgets('beranda muat di layar ponsel ringkas tanpa overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const JepretYukApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Senyum dulu, yuk!'), findsOneWidget);
  });

  testWidgets('navigasi membuka galeri template browse-only', (tester) async {
    await tester.pumpWidget(const JepretYukApp());
    await tester.tap(find.text('Template').last);
    await tester.pumpAndSettle();

    expect(find.text('Pilih gayamu'), findsOneWidget);
    expect(find.text('Jakarta Neon'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text(
        'Ambil foto dulu untuk menerapkan template ke hasil jepretanmu.',
      ),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ambil foto dulu untuk menerapkan template ke hasil jepretanmu.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('aksi utama membuka layar kamera tahap awal', (tester) async {
    await tester.pumpWidget(
      const JepretYukApp(cameraGateway: _FakeCameraGateway()),
    );
    await tester.ensureVisible(find.text('Mulai Jepret'));
    await tester.tap(find.text('Mulai Jepret'));
    await tester.pumpAndSettle();

    expect(find.text('Kamera'), findsOneWidget);
    expect(find.text('Jumlah foto'), findsOneWidget);
    expect(find.text('Mulai sesi'), findsOneWidget);
    expect(find.text('Kembali ke beranda'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsNothing);
  });

  testWidgets('kartu template menjelaskan bahwa foto diperlukan', (
    tester,
  ) async {
    await tester.pumpWidget(const JepretYukApp());
    await tester.tap(find.text('Template').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Jakarta Neon'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jakarta Neon'));
    await tester.pump();

    expect(
      find.text('Ambil foto dahulu sebelum memilih template.'),
      findsOneWidget,
    );
  });

  testWidgets('galeri foto menavigasi ke editor untuk template yang dipilih', (
    tester,
  ) async {
    const fakeService = _FakeCompositionService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TemplateGalleryScreen(
            photoPaths: const ['unused-test-photo.png'],
            compositionService: fakeService,
          ),
        ),
      ),
    );
    expect(find.text('1 foto siap disusun.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Bandung Pastel'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bandung Pastel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(EditorScreen), findsOneWidget);
    expect(find.text('1 foto • Bandung Pastel'), findsOneWidget);
    await tester.tap(find.text('Lihat hasil akhir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(FinalPreviewScreen), findsOneWidget);
    expect(find.text('Simpan ke galeri'), findsOneWidget);
  });

  testWidgets('pratinjau akhir menyimpan ke galeri dan menawarkan berbagi', (
    tester,
  ) async {
    const compositionService = _FakeCompositionService();
    final exportService = _FakePhotoExportService();
    await tester.pumpWidget(
      MaterialApp(
        home: FinalPreviewScreen(
          composition: await compositionService.compose(
            photoPaths: const ['photo.png'],
            template: PhotoTemplate.all.first,
          ),
          exportService: exportService,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Simpan ke galeri'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(exportService.galleryComposition, isNotNull);
    expect(
      find.text('Foto berhasil disimpan ke galeri JepretYuk.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Bagikan foto'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(exportService.shareCalls, 1);
  });

  testWidgets('filter koleksi menyaring template di galeri', (tester) async {
    await tester.pumpWidget(const JepretYukApp());
    await tester.tap(find.text('Template').last);
    await tester.pumpAndSettle();

    expect(find.text('Jakarta Neon'), findsOneWidget);
    expect(find.text('Batik Kawung'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Batik'));
    await tester.pumpAndSettle();

    expect(find.text('Batik Kawung'), findsOneWidget);
    expect(find.text('Jakarta Neon'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Semua'));
    await tester.pumpAndSettle();

    expect(find.text('Jakarta Neon'), findsOneWidget);
  });

  testWidgets('editor muat di layar ponsel ringkas tanpa overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: JepretYukTheme.light,
        home: EditorScreen(
          photoPaths: const ['photo.png'],
          initialTemplate: PhotoTemplate.all.first,
          compositionService: const _FakeCompositionService(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
    expect(find.text('Hasil fotomu'), findsOneWidget);
    expect(find.text('Lihat hasil akhir'), findsOneWidget);
  });

  test('template data memiliki kategori dan pilihan gaya unik', () {
    expect(PhotoTemplate.all.length, 16);
    expect(PhotoTemplate.all.map((template) => template.category).toSet(), {
      'Dark modern strip',
      'Minimal monochrome',
      'Gradient pastel strip',
      'Warm sunset strip',
      'Cool blue strip',
      'Receipt strip',
      'Floral motif',
      'Batik motif',
      'Heritage motif',
      'Playful scrapbook',
    });
    expect(
      PhotoTemplate.all.map((template) => template.id).toSet().length,
      PhotoTemplate.all.length,
    );
    expect(
      PhotoTemplate.all
          .where((template) => template.pattern == TemplatePattern.floral)
          .length,
      2,
    );
    expect(
      PhotoTemplate.all
          .where((template) => template.pattern != TemplatePattern.none)
          .length,
      10,
    );
    expect(
      PhotoTemplate.byCollection(TemplateCollection.batik).length,
      5,
    );
    expect(
      PhotoTemplate.byCollection(null).length,
      PhotoTemplate.all.length,
    );
  });
}

class _FakeCompositionService implements CompositionService {
  const _FakeCompositionService();

  @override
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
    return PhotoComposition(
      bytes: Uint8List.fromList(
        img.encodePng(
          img.Image(width: 100, height: 60)..clear(img.ColorRgb8(240, 180, 90)),
        ),
      ),
      width: 100,
      height: 60,
      photoCount: photoPaths.length,
    );
  }
}

class _FakePhotoExportService implements PhotoExportService {
  PhotoComposition? galleryComposition;
  var shareCalls = 0;

  @override
  Future<void> saveToGallery(PhotoComposition composition) async {
    galleryComposition = composition;
  }

  @override
  Future<File> exportJpg(PhotoComposition composition, {int quality = 90}) async {
    return File('export.jpg');
  }

  @override
  Future<File> saveToAppStorage(PhotoComposition composition) async {
    return File('export.png');
  }

  @override
  Future<void> share(File file) async {
    shareCalls++;
  }
}

class _FakeCameraGateway implements CameraGateway {
  const _FakeCameraGateway();

  @override
  Future<List<CameraDevice>> availableCameras() async => [
    _FakeCameraDevice(
      const CameraDeviceInfo(name: 'back-camera', lens: CameraLens.back),
    ),
    _FakeCameraDevice(
      const CameraDeviceInfo(name: 'front-camera', lens: CameraLens.front),
    ),
  ];
}

class _FakeCameraDevice implements CameraDevice {
  const _FakeCameraDevice(this.info);

  @override
  final CameraDeviceInfo info;

  @override
  bool get isInitialized => true;

  @override
  Widget buildPreview() => const ColoredBox(color: Colors.black);

  @override
  Future<void> initialize() async {}

  @override
  Future<void> dispose() async {}

  @override
  Future<File> takePicture() async => File('unused-test-photo.jpg');
}
