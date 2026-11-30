import 'dart:io';

import 'package:path_provider/path_provider.dart';

class PhotoStorage {
  const PhotoStorage();

  Future<File> saveTemporaryPhoto(File source, int index) async {
    final temporaryDirectory = await getTemporaryDirectory();
    final sessionDirectory = Directory(
      '${temporaryDirectory.path}${Platform.pathSeparator}jepretyuk_session',
    );
    await sessionDirectory.create(recursive: true);

    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final destination = File(
      '${sessionDirectory.path}${Platform.pathSeparator}'
      'photo_${index}_$timestamp.jpg',
    );
    return source.copy(destination.path);
  }

  Future<void> clearSessionPhotos(List<String> paths) async {
    for (final path in paths) {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
