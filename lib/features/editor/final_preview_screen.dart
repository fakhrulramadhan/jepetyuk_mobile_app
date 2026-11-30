import 'package:flutter/material.dart';
import 'package:gal/gal.dart';

import '../../core/theme/app_theme.dart';
import 'composition_preview.dart';
import 'composition_service.dart';
import 'photo_export_service.dart';

class FinalPreviewScreen extends StatefulWidget {
  const FinalPreviewScreen({
    required this.composition,
    super.key,
    this.exportService = const PhotoExportService(),
  });

  final PhotoComposition composition;
  final PhotoExportService exportService;

  @override
  State<FinalPreviewScreen> createState() => _FinalPreviewScreenState();
}

class _FinalPreviewScreenState extends State<FinalPreviewScreen> {
  bool _isSaving = false;
  bool _isSharing = false;

  Future<void> _saveToGallery() async {
    setState(() => _isSaving = true);
    try {
      await widget.exportService.saveToGallery(widget.composition);
      if (!mounted) return;
      _showMessage('Foto berhasil disimpan ke galeri JepretYuk.');
    } on PhotoGalleryAccessDeniedException {
      if (!mounted) return;
      _showMessage('Izin galeri ditolak. Izinkan akses untuk menyimpan foto.');
    } on GalException catch (error) {
      if (!mounted) return;
      _showMessage(switch (error.type) {
        GalExceptionType.accessDenied =>
          'Izin galeri ditolak. Izinkan akses untuk menyimpan foto.',
        GalExceptionType.notEnoughSpace => 'Penyimpanan perangkat tidak cukup.',
        GalExceptionType.notSupportedFormat =>
          'Format foto ini tidak didukung.',
        GalExceptionType.unexpected => 'Foto belum dapat disimpan. Coba lagi.',
      });
    } catch (error) {
      if (!mounted) return;
      _showMessage('Foto belum dapat disimpan. Coba lagi.');
      debugPrint('Gallery export failed: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _share() async {
    setState(() => _isSharing = true);
    try {
      final file = await widget.exportService.saveToAppStorage(
        widget.composition,
      );
      await widget.exportService.share(file);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Foto belum dapat dibagikan. Coba lagi.');
      debugPrint('Photo sharing failed: $error');
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _isSaving || _isSharing;
    return Scaffold(
      backgroundColor: JepretYukColors.canvas,
      appBar: AppBar(title: const Text('Pratinjau akhir')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Siap disimpan!',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: JepretYukColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(JepretYukRadii.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 13,
                          color: JepretYukColors.success,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Selesai',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: JepretYukColors.success,
                                letterSpacing: 0.2,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${widget.composition.photoCount} foto • '
                '${widget.composition.width} × ${widget.composition.height} px',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: JepretYukColors.muted),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Center(
                  child: CompositionPreview(composition: widget.composition),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: isBusy ? null : _saveToGallery,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_alt_rounded),
                  label: Text(_isSaving ? 'Menyimpan...' : 'Simpan ke galeri'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: isBusy ? null : _share,
                  icon: _isSharing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_outlined),
                  label: Text(_isSharing ? 'Menyiapkan...' : 'Bagikan foto'),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: isBusy
                      ? null
                      : () => Navigator.of(
                          context,
                        ).popUntil((route) => route.isFirst),
                  child: const Text('Kembali ke beranda'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
