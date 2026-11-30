import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../templates/photo_template.dart';
import '../templates/template_thumbnail.dart';
import 'composition_preview.dart';
import 'composition_service.dart';
import 'final_preview_screen.dart';
import 'photo_export_service.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({
    required this.photoPaths,
    required this.initialTemplate,
    super.key,
    this.compositionService = const CompositionService(),
    this.exportService = const PhotoExportService(),
  });

  final List<String> photoPaths;
  final PhotoTemplate initialTemplate;
  final CompositionService compositionService;
  final PhotoExportService exportService;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late PhotoTemplate _template = widget.initialTemplate;
  late Future<PhotoComposition> _composition = _render();
  bool _isOpeningFinalPreview = false;

  Future<PhotoComposition> _render() async {
    final paths = List<String>.unmodifiable(widget.photoPaths);
    return widget.compositionService.compose(
      photoPaths: paths,
      template: _template,
    );
  }

  void _selectTemplate(PhotoTemplate template) {
    if (template.id == _template.id) return;
    setState(() {
      _template = template;
      _composition = _render();
    });
  }

  Future<void> _openFinalPreview() async {
    setState(() => _isOpeningFinalPreview = true);
    try {
      late final PhotoComposition composition;
      try {
        composition = await _composition;
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Hasil belum dapat dibuat. Pastikan foto masih tersedia.',
              ),
            ),
          );
        return;
      }
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FinalPreviewScreen(
            composition: composition,
            exportService: widget.exportService,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isOpeningFinalPreview = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: JepretYukColors.canvas,
      appBar: AppBar(
        title: const Text('Editor'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: JepretYukColors.surface,
                  borderRadius: BorderRadius.circular(JepretYukRadii.pill),
                  border: Border.all(color: JepretYukColors.border),
                ),
                child: Text(
                  '${widget.photoPaths.length} foto',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: JepretYukColors.inkSoft,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hasil fotomu',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _template.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${widget.photoPaths.length} foto • ${_template.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: JepretYukColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: JepretYukColors.surface,
                    borderRadius: BorderRadius.circular(JepretYukRadii.panel),
                    border: Border.all(color: JepretYukColors.border),
                    boxShadow: JepretYukShadows.soft,
                  ),
                  child: Center(
                    child: FutureBuilder<PhotoComposition>(
                      future: _composition,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text(
                            'Hasil belum dapat dibuat. Pastikan foto masih tersedia.',
                            textAlign: TextAlign.center,
                          );
                        }
                        if (!snapshot.hasData) {
                          return const CircularProgressIndicator();
                        }
                        return CompositionPreview(
                          composition: snapshot.data!,
                          framed: false,
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'Ganti gaya',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Text(
                    '${PhotoTemplate.all.length} template',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 158,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: PhotoTemplate.all.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final template = PhotoTemplate.all[index];
                    final selected = template.id == _template.id;
                    return _TemplateOption(
                      template: template,
                      photoCount: widget.photoPaths.length,
                      selected: selected,
                      onTap: () => _selectTemplate(template),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: _isOpeningFinalPreview ? null : _openFinalPreview,
                  icon: _isOpeningFinalPreview
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.arrow_forward_rounded, size: 20),
                  label: Text(
                    _isOpeningFinalPreview ? 'Menyiapkan...' : 'Lihat hasil akhir',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateOption extends StatelessWidget {
  const _TemplateOption({
    required this.template,
    required this.photoCount,
    required this.selected,
    required this.onTap,
  });

  final PhotoTemplate template;
  final int photoCount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 112,
        child: Column(
          children: [
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.all(selected ? 3 : 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected
                        ? JepretYukColors.primary
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: TemplateThumbnail(
                  template: template,
                  photoCount: photoCount,
                  showBrand: false,
                  showTagline: false,
                  radius: 14,
                  patternDensity: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              template.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: selected
                    ? JepretYukColors.primaryPressed
                    : JepretYukColors.inkSoft,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
