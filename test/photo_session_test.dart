import 'package:flutter_test/flutter_test.dart';
import 'package:jepretyuk_mobile_app/features/camera/photo_session.dart';

void main() {
  group('PhotoSession', () {
    test('membatasi pilihan sesi dari satu sampai empat foto', () {
      final session = PhotoSession();

      for (var count = 1; count <= 4; count++) {
        session.selectPhotoCount(count);
        expect(session.photoCount, count);
      }
      expect(() => session.selectPhotoCount(0), throwsRangeError);
      expect(() => session.selectPhotoCount(7), throwsRangeError);
    });

    test('countdown berjalan 3, 2, 1 sebelum capture', () {
      final session = PhotoSession(photoCount: 1);
      session.startCountdown();

      expect(session.phase, PhotoSessionPhase.countdown);
      expect(session.countdown, 3);
      expect(session.advanceCountdown(), isFalse);
      expect(session.countdown, 2);
      expect(session.advanceCountdown(), isFalse);
      expect(session.countdown, 1);
      expect(session.advanceCountdown(), isTrue);
      expect(session.countdown, 0);
      expect(session.phase, PhotoSessionPhase.capturing);
      expect(session.advanceCountdown(), isFalse);
    });

    test('capture menjaga urutan dan menuntaskan jumlah yang dipilih', () {
      final session = PhotoSession(photoCount: 2);
      session.startCountdown();
      session
        ..advanceCountdown()
        ..advanceCountdown()
        ..advanceCountdown()
        ..recordCapture('/tmp/first.jpg');

      expect(session.photoPaths, ['/tmp/first.jpg']);
      expect(session.phase, PhotoSessionPhase.ready);
      expect(() => session.selectPhotoCount(3), throwsStateError);

      session
        ..startCountdown()
        ..advanceCountdown()
        ..advanceCountdown()
        ..advanceCountdown()
        ..recordCapture('/tmp/second.jpg');
      expect(session.photoPaths, ['/tmp/first.jpg', '/tmp/second.jpg']);
      expect(session.phase, PhotoSessionPhase.completed);
    });

    test('mencegah countdown ganda dan dapat memulihkan capture gagal', () {
      final session = PhotoSession(photoCount: 1);
      session.startCountdown();
      expect(session.startCountdown, throwsStateError);
      session
        ..advanceCountdown()
        ..advanceCountdown()
        ..advanceCountdown()
        ..captureFailed();

      expect(session.phase, PhotoSessionPhase.ready);
      expect(session.capturedCount, 0);
      session.startCountdown();
      expect(session.countdown, 3);
    });

    test('reset menghapus hasil dan mengembalikan state awal', () {
      final session = PhotoSession(photoCount: 1);
      session
        ..startCountdown()
        ..advanceCountdown()
        ..advanceCountdown()
        ..advanceCountdown()
        ..recordCapture('/tmp/photo.jpg')
        ..reset();

      expect(session.photoPaths, isEmpty);
      expect(session.capturedCount, 0);
      expect(session.phase, PhotoSessionPhase.ready);
    });

    test('membatalkan countdown mempertahankan foto yang telah diambil', () {
      final session = PhotoSession(photoCount: 2);
      session
        ..startCountdown()
        ..advanceCountdown()
        ..advanceCountdown()
        ..advanceCountdown()
        ..recordCapture('/tmp/first.jpg')
        ..startCountdown()
        ..advanceCountdown()
        ..cancelCountdown();

      expect(session.phase, PhotoSessionPhase.ready);
      expect(session.countdown, 0);
      expect(session.photoPaths, ['/tmp/first.jpg']);
      expect(session.capturedCount, 1);
    });
  });
}
