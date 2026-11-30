enum PhotoSessionPhase { ready, countdown, capturing, completed }

class PhotoSession {
  PhotoSession({int photoCount = 4, int countdownSeconds = 3})
      : _photoCount = photoCount,
        _countdownSeconds = countdownSeconds {
    if (![0, 3, 5, 10].contains(countdownSeconds)) {
      throw RangeError('countdownSeconds must be 0, 3, 5, or 10');
    }
    _validatePhotoCount(photoCount);
  }

  static const countdownSeconds = 3;

  int _photoCount;
  final int _countdownSeconds;
  final List<String> _photoPaths = [];
  PhotoSessionPhase _phase = PhotoSessionPhase.ready;
  int _countdown = 0;

  int get photoCount => _photoCount;
  int get capturedCount => _photoPaths.length;
  int get countdown => _countdown;
  PhotoSessionPhase get phase => _phase;
  List<String> get photoPaths => List.unmodifiable(_photoPaths);

  void selectPhotoCount(int value) {
    _validatePhotoCount(value);
    if (_phase != PhotoSessionPhase.ready || _photoPaths.isNotEmpty) {
      throw StateError('Jumlah foto hanya dapat diubah sebelum sesi dimulai.');
    }
    _photoCount = value;
  }

  void startCountdown() {
    if (_phase != PhotoSessionPhase.ready) {
      throw StateError('Sesi foto belum siap untuk dimulai.');
    }
    _phase = _countdownSeconds == 0 ? PhotoSessionPhase.capturing : PhotoSessionPhase.countdown;
    _countdown = _countdownSeconds;
  }

  bool advanceCountdown() {
    if (_phase != PhotoSessionPhase.countdown) {
      return false;
    }
    _countdown--;
    if (_countdown == 0) {
      _phase = PhotoSessionPhase.capturing;
      return true;
    }
    return false;
  }

  void recordCapture(String path) {
    if (_phase != PhotoSessionPhase.capturing) {
      throw StateError('Foto hanya dapat disimpan saat proses capture.');
    }
    _photoPaths.add(path);
    _countdown = 0;
    _phase = _photoPaths.length == _photoCount
        ? PhotoSessionPhase.completed
        : PhotoSessionPhase.ready;
  }

  void captureFailed() {
    if (_phase != PhotoSessionPhase.capturing) {
      throw StateError('Tidak ada proses capture yang dapat dipulihkan.');
    }
    _countdown = 0;
    _phase = PhotoSessionPhase.ready;
  }

  void cancelCountdown() {
    if (_phase != PhotoSessionPhase.countdown) {
      return;
    }
    _countdown = 0;
    _phase = PhotoSessionPhase.ready;
  }

  void reset() {
    _photoPaths.clear();
    _countdown = 0;
    _phase = PhotoSessionPhase.ready;
  }

  static void _validatePhotoCount(int value) {
    if (value < 1 || value > 6) {
      throw RangeError.range(value, 1, 6, 'photoCount');
    }
  }
}
