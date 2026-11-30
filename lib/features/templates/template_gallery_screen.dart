import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../editor/composition_service.dart';
import '../editor/editor_screen.dart';
import 'photo_template.dart';
import 'template_thumbnail.dart';

class TemplateGalleryScreen extends StatefulWidget {
  const TemplateGalleryScreen({
    super.key,
    this.photoPaths,
    this.compositionService = const CompositionService(),
  });

  final List<String>? photoPaths;
  final CompositionService compositionService;

  @override
  State<TemplateGalleryScreen> createState() => _TemplateGalleryScreenState();
}

class _TemplateGalleryScreenState extends State<TemplateGalleryScreen> {
  TemplateCollection? _collection;

  bool get _hasPhotos =>
      widget.photoPaths != null && widget.photoPaths!.isNotEmpty;

  void _openTemplate(PhotoTemplate template) {
    if (!_hasPhotos) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Ambil foto dahulu sebelum memilih template.'),
          ),
        );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditorScreen(
          photoPaths: List.unmodifiable(widget.photoPaths!),
          initialTemplate: template,
          compositionService: widget.compositionService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final templates = PhotoTemplate.byCollection(_collection);
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pilih gayamu',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: JepretYukColors.primarySoft,
                          borderRadius: BorderRadius.circular(
                            JepretYukRadii.pill,
                          ),
                        ),
                        child: Text(
                          '${PhotoTemplate.all.length} desain',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: JepretYukColors.primaryPressed,
                                letterSpacing: 0.2,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _hasPhotos
                        ? '${widget.photoPaths!.length} foto siap disusun.'
                        : 'Lihat pilihan template untuk strip fotomu.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: JepretYukColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                children: [
                  _CollectionChip(
                    label: 'Semua',
                    selected: _collection == null,
                    onTap: () => setState(() => _collection = null),
                  ),
                  for (final collection in TemplateCollection.values)
                    _CollectionChip(
                      label: collection.label,
                      selected: _collection == collection,
                      onTap: () => setState(() => _collection = collection),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 16,
                childAspectRatio: 0.62,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final template = templates[index];
                  return _TemplateCard(
                    template: template,
                    photoCount: widget.photoPaths?.length ?? 4,
                    enabled: _hasPhotos,
                    onTap: () => _openTemplate(template),
                  );
                },
                childCount: templates.length,
              ),
            ),
          ),
          if (!_hasPhotos)
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
              sliver: SliverToBoxAdapter(
                child: _BrowseOnlyNote(),
              ),
            ),
        ],
      ),
    );
  }
}

class _CollectionChip extends StatelessWidget {
  const _CollectionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        side: BorderSide(
          color: selected ? JepretYukColors.primary : JepretYukColors.border,
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.photoCount,
    required this.enabled,
    required this.onTap,
  });

  final PhotoTemplate template;
  final int photoCount;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: TemplateThumbnail(
                        template: template,
                        photoCount: photoCount,
                        borderColor: enabled
                            ? JepretYukColors.primary
                            : JepretYukColors.border,
                        borderWidth: enabled ? 2 : 1,
                        patternDensity: 1.2,
                      ),
                    ),
                    if (template.badge != null)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: JepretYukColors.ink,
                            borderRadius: BorderRadius.circular(
                              JepretYukRadii.pill,
                            ),
                          ),
                          child: Text(
                            template.badge!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                template.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    size: 11,
                    color: JepretYukColors.muted,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      '$photoCount foto • ${template.category}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrowseOnlyNote extends StatelessWidget {
  const _BrowseOnlyNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(JepretYukSpacing.md),
      decoration: BoxDecoration(
        color: JepretYukColors.surfaceTint,
        borderRadius: BorderRadius.circular(JepretYukRadii.card),
        border: Border.all(color: JepretYukColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: JepretYukColors.primary,
            size: 20,
          ),
          const SizedBox(width: JepretYukSpacing.sm),
          Expanded(
            child: Text(
              'Ambil foto dulu untuk menerapkan template ke hasil jepretanmu.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
