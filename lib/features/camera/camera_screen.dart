import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart' as camera_plugin;
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../templates/template_gallery_screen.dart';
import 'camera_gateway.dart';
import 'photo_session.dart';
import 'photo_storage.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({
    super.key,
    this.cameraGateway = const PluginCameraGateway(),
    this.photoStorage = const PhotoStorage(),
  });

  final CameraGateway cameraGateway;
  final PhotoStorage photoStorage;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  late PhotoSession _session = PhotoSession();
  CameraDevice? _camera;
  List<CameraDevice> _cameras = [];
  Timer? _countdownTimer;
  String? _cameraError;
  String? _captureError;
  bool _initializing = true;
  bool _appIsActive = true;
  bool _isSwitchingCamera = false;
  bool _cameraInitializationInFlight = false;
  int _cameraGeneration = 0;

  bool get _controlsLocked =>
      _session.phase == PhotoSessionPhase.countdown ||
      _session.phase == PhotoSessionPhase.capturing ||
      _initializing ||
      _isSwitchingCamera;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initializeCamera());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appIsActive = true;
      if (_camera == null && mounted && !_cameraInitializationInFlight) {
        unawaited(_initializeCamera());
      }
      return;
    }

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _appIsActive = false;
      _cancelCountdown();
      unawaited(_releaseCamera());
    }
  }

  Future<void> _initializeCamera({CameraLens? preferredLens}) async {
    if (!_appIsActive || !mounted || _cameraInitializationInFlight) return;
    _cameraInitializationInFlight = true;
    final generation = ++_cameraGeneration;
    _cancelCountdown();
    final previousCamera = _camera;
    _camera = null;
    if (previousCamera != null) {
      await _disposeCamera(previousCamera);
    }
    if (!mounted || generation != _cameraGeneration || !_appIsActive) return;

    setState(() {
      _initializing = true;
      _cameraError = null;
    });

    try {
      final cameras = await widget.cameraGateway.availableCameras();
      if (!mounted || generation != _cameraGeneration || !_appIsActive) return;
      if (cameras.isEmpty) {
        setState(() {
          _cameras = [];
          _cameraError = 'Kamera tidak ditemukan di perangkat ini.';
          _initializing = false;
        });
        return;
      }

      final selected = _chooseCamera(cameras, preferredLens);
      _camera = selected;
      await selected.initialize();
      if (!mounted || generation != _cameraGeneration || !_appIsActive) {
        if (identical(_camera, selected)) _camera = null;
        await _disposeCamera(selected);
        return;
      }
      setState(() {
        _cameras = cameras;
        _initializing = false;
        _cameraError = null;
      });
    } on camera_plugin.CameraException catch (error, stackTrace) {
      debugPrint('Camera initialization failed (${error.code}): $error\n$stackTrace');
      if (!mounted || generation != _cameraGeneration) return;
      final failedCamera = _camera;
      _camera = null;
      if (failedCamera != null) await _disposeCamera(failedCamera);
      setState(() {
        _initializing = false;
        _cameraError = _permissionMessage(error);
      });
    } catch (error, stackTrace) {
      debugPrint('Camera initialization failed: $error\n$stackTrace');
      if (!mounted || generation != _cameraGeneration) return;
      final failedCamera = _camera;
      _camera = null;
      if (failedCamera != null) await _disposeCamera(failedCamera);
      setState(() {
        _initializing = false;
        _cameraError = 'Kamera belum dapat dibuka. Coba lagi.';
      });
    } finally {
      if (mounted) {
        _cameraInitializationInFlight = false;
      }
    }
  }

  CameraDevice _chooseCamera(
    List<CameraDevice> cameras,
    CameraLens? preferredLens,
  ) {
    if (preferredLens != null) {
      for (final camera in cameras) {
        if (camera.info.lens == preferredLens) return camera;
      }
    }
    for (final camera in cameras) {
      if (camera.info.lens == CameraLens.back) return camera;
    }
    return cameras.first;
  }

  String _permissionMessage(camera_plugin.CameraException error) {
    return switch (error.code) {
      'CameraAccessDenied' =>
        'Izin kamera ditolak. Izinkan akses kamera di pengaturan aplikasi.',
      'CameraAccessDeniedWithoutPrompt' =>
        'Akses kamera belum diizinkan. Periksa pengaturan aplikasi lalu coba lagi.',
      'CameraAccessRestricted' =>
        'Akses kamera dibatasi oleh perangkat ini.',
      _ => 'Kamera belum dapat dibuka. Coba lagi.',
    };
  }

  Future<void> _releaseCamera() async {
    ++_cameraGeneration;
    final camera = _camera;
    _camera = null;
    if (mounted) {
      setState(() {
        _initializing = false;
        if (_session.phase == PhotoSessionPhase.capturing) {
          _session.captureFailed();
          _captureError = 'Sesi dijeda. Mulai lagi untuk melanjutkan foto.';
        }
      });
    }
    if (camera != null) await _disposeCamera(camera);
  }

  Future<void> _disposeCamera(CameraDevice camera) async {
    try {
      await camera.dispose();
    } on camera_plugin.CameraException catch (error, stackTrace) {
      debugPrint('Camera disposal failed (${error.code}): $error\n$stackTrace');
    } catch (error, stackTrace) {
      debugPrint('Camera disposal failed: $error\n$stackTrace');
    }
  }

  Future<void> _switchCamera() async {
    if (_controlsLocked || _cameraInitializationInFlight) return;
    final currentLens = _camera?.info.lens;
    final requestedLens = currentLens == CameraLens.front
        ? CameraLens.back
        : CameraLens.front;
    if (!_cameras.any((camera) => camera.info.lens == requestedLens)) {
      _showMessage('Kamera depan/belakang tidak tersedia.');
      return;
    }

    setState(() => _isSwitchingCamera = true);
    await _initializeCamera(preferredLens: requestedLens);
    if (mounted) setState(() => _isSwitchingCamera = false);
  }

  void _selectCountdown(int seconds) {
    if (_controlsLocked || _session.capturedCount > 0) return;
    setState(() => _session = PhotoSession(photoCount: _session.photoCount, countdownSeconds: seconds));
  }

  void _selectPhotoCount(int count) {
    if (_controlsLocked || _session.capturedCount > 0) return;
    setState(() => _session.selectPhotoCount(count));
  }

  void _startSession() {
    if (_controlsLocked || _camera?.isInitialized != true) return;
    setState(() {
      _captureError = null;
      _session.startCountdown();
    });
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final shouldCapture = _session.advanceCountdown();
      setState(() {});
      if (shouldCapture) {
        _countdownTimer?.cancel();
        unawaited(_capturePhoto());
      }
    });
  }

  Future<void> _capturePhoto() async {
    final camera = _camera;
    if (camera == null ||
        !camera.isInitialized ||
        _session.phase != PhotoSessionPhase.capturing) {
      if (_session.phase == PhotoSessionPhase.capturing) {
        setState(() => _session.captureFailed());
      }
      return;
    }

    try {
      final capturedPhoto = await camera.takePicture();
      final savedPhoto = await widget.photoStorage.saveTemporaryPhoto(
        capturedPhoto,
        _session.capturedCount + 1,
      );
      if (!mounted || !identical(camera, _camera)) {
        await _deletePhoto(savedPhoto);
        return;
      }
      setState(() {
        _captureError = null;
        _session.recordCapture(savedPhoto.path);
      });
      if (_session.phase == PhotoSessionPhase.ready) {
        _startSession();
      } else if (_session.phase == PhotoSessionPhase.completed) {
        unawaited(_openTemplateGallery());
      }
    } on camera_plugin.CameraException catch (error, stackTrace) {
      debugPrint('Photo capture failed (${error.code}): $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        if (_session.phase == PhotoSessionPhase.capturing) {
          _session.captureFailed();
          _captureError = 'Foto belum berhasil diambil. Coba ulangi sesi.';
        }
      });
    } catch (error, stackTrace) {
      debugPrint('Photo capture failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        if (_session.phase == PhotoSessionPhase.capturing) {
          _session.captureFailed();
          _captureError = 'Foto belum berhasil disimpan. Coba ulangi sesi.';
        }
      });
    }
  }

  Future<void> _retakeSession() async {
    if (_controlsLocked) return;
    _countdownTimer?.cancel();
    try {
      await widget.photoStorage.clearSessionPhotos(_session.photoPaths);
    } catch (error, stackTrace) {
      debugPrint('Temporary photo cleanup failed: $error\n$stackTrace');
      if (mounted) _showMessage('Foto lama belum dapat dibersihkan.');
    }
    if (!mounted) return;
    setState(() {
      _session.reset();
      _captureError = null;
    });
  }

  Future<void> _openTemplateGallery() async {
    final paths = List<String>.unmodifiable(_session.photoPaths);
    await _releaseCamera();
    if (!mounted) return;
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => TemplateGalleryScreen(photoPaths: paths),
      ),
    );
  }

  Future<void> _deletePhoto(File photo) async {
    try {
      if (await photo.exists()) await photo.delete();
    } on FileSystemException catch (error, stackTrace) {
      debugPrint('Temporary photo cleanup failed: $error\n$stackTrace');
    }
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    if (_session.phase == PhotoSessionPhase.countdown) {
      _session.cancelCountdown();
      if (mounted) setState(() {});
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    ++_cameraGeneration;
    final camera = _camera;
    _camera = null;
    if (camera != null) unawaited(_disposeCamera(camera));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    return Scaffold(
      backgroundColor: JepretYukColors.cameraBackground,
      appBar: AppBar(
        backgroundColor: JepretYukColors.cameraBackground,
        foregroundColor: Colors.white,
        title: const Text('Kamera'),
        actions: [
          IconButton(
            tooltip: 'Ganti kamera',
            onPressed: _controlsLocked || camera == null
                ? null
                : _switchCamera,
            icon: const Icon(Icons.flip_camera_ios_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(JepretYukSpacing.md),
          child: Column(
            children: [
              _buildPreview(camera),
              const SizedBox(height: JepretYukSpacing.md),
              _buildSessionControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview(CameraDevice? camera) {
    final isReady = camera?.isInitialized == true;
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(JepretYukRadii.panel),
        child: Container(
          width: double.infinity,
          color: const Color(0xFF302B29),
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
              if (isReady) camera!.buildPreview(),
              if (!isReady) _buildCameraStatus(),
              if (_session.phase == PhotoSessionPhase.countdown)
                Center(
                  child: Container(
                    width: 112,
                    height: 112,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.35),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Text(
                      '${_session.countdown}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 58,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              if (_session.phase == PhotoSessionPhase.capturing)
                const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              Positioned(
                top: JepretYukSpacing.md,
                left: JepretYukSpacing.md,
                child: _PhotoProgress(
                  captured: _session.capturedCount,
                  total: _session.photoCount,
                ),
              ),
              if (_session.photoPaths.isNotEmpty)
                Positioned(
                  left: JepretYukSpacing.md,
                  right: JepretYukSpacing.md,
                  bottom: JepretYukSpacing.md,
                  child: _CapturedPhotoRow(paths: _session.photoPaths),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCameraStatus() {
    final message = _cameraError ??
        (_initializing
            ? 'Menyiapkan kamera…'
            : 'Kamera sedang tidak aktif.');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(JepretYukSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_initializing)
              const CircularProgressIndicator(color: Colors.white)
            else
              const Icon(
                Icons.no_photography_outlined,
                color: Colors.white70,
                size: 44,
              ),
            const SizedBox(height: JepretYukSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, height: 1.45),
            ),
            if (!_initializing) ...[
              const SizedBox(height: JepretYukSpacing.md),
              OutlinedButton(
                onPressed: () => unawaited(_initializeCamera()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                child: const Text('Coba lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSessionControls() {
    final isComplete = _session.phase == PhotoSessionPhase.completed;
    final canStart = _camera?.isInitialized == true &&
        !_controlsLocked &&
        !isComplete;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isComplete) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Jumlah foto',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(width: JepretYukSpacing.sm),
                for (var count = 1; count <= 6; count++) ...[
                  if (count > 1) const SizedBox(width: JepretYukSpacing.xs),
                  _PhotoCountChip(
                    count: count,
                    selected: count == _session.photoCount,
                    enabled: !_controlsLocked && _session.capturedCount == 0,
                    onTap: () => _selectPhotoCount(count),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: JepretYukSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Timer', style: TextStyle(color: Colors.white70)),
                const SizedBox(width: 8),
                for (final seconds in [0, 3, 5, 10]) ...[
                  if (seconds != 0) const SizedBox(width: 4),
                  _PhotoCountChip(
                    count: seconds,
                    selected: false,
                    enabled: !_controlsLocked && _session.capturedCount == 0,
                    onTap: () => _selectCountdown(seconds),
                  ),
                ],
              ],
            ),
          ),
        ] else ...[
          const Text(
            'Sesi foto selesai!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: JepretYukSpacing.xs),
          Text(
            '${_session.capturedCount} foto berhasil diambil.',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: JepretYukSpacing.md),
        ],
        if (_captureError != null) ...[
          Text(
            _captureError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFFFB4AB)),
          ),
          const SizedBox(height: JepretYukSpacing.xs),
        ],
        if (isComplete)
          SizedBox(
            width: double.infinity,
            height: 54,
            child: OutlinedButton.icon(
              onPressed: _retakeSession,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Ulangi sesi'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                shape: const StadiumBorder(),
              ),
            ),
          )
        else
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              onPressed: canStart ? _startSession : null,
              icon: Icon(
                _session.capturedCount == 0
                    ? Icons.camera_alt_rounded
                    : Icons.refresh_rounded,
              ),
              label: Text(
                _session.capturedCount == 0 ? 'Mulai sesi' : 'Coba lagi',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: JepretYukColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.white24,
                disabledForegroundColor: Colors.white54,
                shape: const StadiumBorder(),
              ),
            ),
          ),
        const SizedBox(height: JepretYukSpacing.xs),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: TextButton(
            onPressed: _controlsLocked
                ? null
                : () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(foregroundColor: Colors.white70),
            child: const Text('Kembali ke beranda'),
          ),
        ),
      ],
    );
  }
}

class _PhotoProgress extends StatelessWidget {
  const _PhotoProgress({required this.captured, required this.total});

  final int captured;
  final int total;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          '$captured dari $total foto',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _PhotoCountChip extends StatelessWidget {
  const _PhotoCountChip({
    required this.count,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final int count;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$count foto',
      child: SizedBox(
        height: 44,
        child: ChoiceChip(
          label: Text('$count'),
          selected: selected,
          onSelected: enabled ? (_) => onTap() : null,
          selectedColor: JepretYukColors.primary,
          backgroundColor: const Color(0xFF302B29),
          labelStyle: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontWeight: FontWeight.w700,
          ),
          side: BorderSide(
            color: selected ? JepretYukColors.primary : Colors.white38,
          ),
          showCheckmark: false,
          shape: const StadiumBorder(),
        ),
      ),
    );
  }
}

class _CapturedPhotoRow extends StatelessWidget {
  const _CapturedPhotoRow({required this.paths});

  final List<String> paths;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < paths.length; index++) ...[
          if (index > 0) const SizedBox(width: JepretYukSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(JepretYukRadii.control),
            child: Image.file(
              File(paths[index]),
              width: 48,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 48,
                height: 64,
                color: JepretYukColors.surface,
                child: const Icon(
                  Icons.broken_image_outlined,
                  color: JepretYukColors.muted,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
