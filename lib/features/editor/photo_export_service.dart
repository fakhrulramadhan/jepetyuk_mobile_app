import 'dart:io';
import 'dart:typed_data';

import 'package:gal/gal.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'composition_service.dart';

class PhotoExportService {
  const PhotoExportService();

  Future<void> saveToGallery(PhotoComposition composition) async {
    final hasAccess = await Gal.hasAccess(toAlbum: true);
    if (!hasAccess && !await Gal.requestAccess(toAlbum: true)) {
      throw const PhotoGalleryAccessDeniedException();
    }

    await Gal.putImageBytes(
      composition.bytes,
      album: 'JepretYuk',
      name: 'jepretyuk_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  Future<File> exportJpg(PhotoComposition composition, {int quality = 90}) async {
    final directory = await getApplicationDocumentsDirectory();
    final exportDirectory = Directory('${directory.path}${Platform.pathSeparator}jepretyuk_exports');
    await exportDirectory.create(recursive: true);
    final file = File('${exportDirectory.path}${Platform.pathSeparator}jepretyuk_${DateTime.now().millisecondsSinceEpoch}.jpg');
    return file.writeAsBytes(_encodeJpg(composition, quality), flush: true);
  }

  Uint8List _encodeJpg(PhotoComposition composition, int quality) {
    final decoded = img.decodeImage(composition.bytes);
    if (decoded == null) {
      throw const PhotoEncodingException();
    }
    return Uint8List.fromList(
      img.encodeJpg(decoded, quality: quality.clamp(1, 100)),
    );
  }

  Future<File> saveToAppStorage(PhotoComposition composition) async {
    final directory = await getApplicationDocumentsDirectory();
    final exportDirectory = Directory(
      '${directory.path}${Platform.pathSeparator}jepretyuk_exports',
    );
    await exportDirectory.create(recursive: true);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File(
      '${exportDirectory.path}${Platform.pathSeparator}jepretyuk_$timestamp.png',
    );
    return file.writeAsBytes(composition.bytes, flush: true);
  }

  Future<void> share(File file) {
    return SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Foto JepretYuk',
        text: 'Hasil foto dari JepretYuk',
      ),
    );
  }
}

class PhotoGalleryAccessDeniedException implements Exception {
  const PhotoGalleryAccessDeniedException();
}

class PhotoEncodingException implements Exception {
  const PhotoEncodingException();
}
