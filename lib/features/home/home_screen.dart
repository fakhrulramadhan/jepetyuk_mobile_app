import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/primary_button.dart';
import '../templates/photo_template.dart';
import '../templates/template_thumbnail.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onStart,
    required this.onBrowseTemplates,
    super.key,
  });

  final VoidCallback onStart;
  final VoidCallback onBrowseTemplates;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          JepretYukSpacing.lg,
          JepretYukSpacing.sm,
          JepretYukSpacing.lg,
          JepretYukSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _BrandHeader(),
            const SizedBox(height: JepretYukSpacing.lg),
            _HeroPanel(onStart: onStart),
            const SizedBox(height: JepretYukSpacing.xl),
            _SectionTitle(
              title: 'Mulai dari sini',
              actionLabel: 'Lihat semua',
              onAction: onBrowseTemplates,
            ),
            const SizedBox(height: JepretYukSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.camera_alt_rounded,
                    title: 'Mulai foto',
                    subtitle: 'Bikin strip fotomu',
                    tint: JepretYukColors.primary,
                    onTap: onStart,
                  ),
                ),
                const SizedBox(width: JepretYukSpacing.md),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.grid_view_rounded,
                    title: 'Template',
                    subtitle: 'Pilih gaya favorit',
                    tint: JepretYukColors.jade,
                    onTap: onBrowseTemplates,
                  ),
                ),
              ],
            ),
            const SizedBox(height: JepretYukSpacing.xl),
            const _SectionTitle(title: 'Lagi hits minggu ini'),
            const SizedBox(height: JepretYukSpacing.md),
            SizedBox(
              height: 208,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: 5,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: JepretYukSpacing.sm),
                itemBuilder: (context, index) {
                  final template = PhotoTemplate.all[index];
                  return _FeaturedTemplate(
                    template: template,
                    onTap: onBrowseTemplates,
                  );
                },
              ),
            ),
            const SizedBox(height: JepretYukSpacing.xl),
            const _HowItWorks(),
            const SizedBox(height: JepretYukSpacing.lg),
            const _FriendlyNote(),
          ],
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Drop the promo pill on very narrow widths so the wordmark stays whole.
        final showPromo = constraints.maxWidth >= 360;
        return Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: JepretYukColors.sunsetGradient,
                borderRadius: BorderRadius.circular(17),
                boxShadow: JepretYukShadows.soft,
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: JepretYukSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'JepretYuk',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  Text(
                    'Photo booth kecil untuk momen besar',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (showPromo)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: JepretYukColors.surface,
                  borderRadius: BorderRadius.circular(JepretYukRadii.pill),
                  border: Border.all(color: JepretYukColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 13,
                      color: JepretYukColors.marigold,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Gratis',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: JepretYukColors.inkSoft,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: JepretYukColors.heroGradient,
        borderRadius: BorderRadius.circular(JepretYukRadii.panel),
        boxShadow: JepretYukShadows.lifted,
      ),
      child: Stack(
        children: [
          // Soft decorative blobs behind the content.
          Positioned(
            right: -40,
            top: -30,
            child: _Blob(
              size: 150,
              color: Colors.white.withValues(alpha: 0.35),
            ),
          ),
          Positioned(
            left: -50,
            bottom: -60,
            child: _Blob(
              size: 170,
              color: JepretYukColors.primary.withValues(alpha: 0.12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(JepretYukSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(
                            JepretYukRadii.pill,
                          ),
                        ),
                        child: Text(
                          'MOMENMU, GAYA KAMU',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: JepretYukColors.primaryPressed,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.9,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(width: JepretYukSpacing.xs),
                    const _SparkleRow(),
                  ],
                ),
                const SizedBox(height: JepretYukSpacing.md),
                Text(
                  'Senyum dulu, yuk!',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: JepretYukSpacing.xs),
                Text(
                  'Abadikan momen seru jadi strip foto yang siap disimpan.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: JepretYukColors.ink.withValues(alpha: 0.76),
                  ),
                ),
                const SizedBox(height: JepretYukSpacing.lg),
                const _PhotoStripDecoration(),
                const SizedBox(height: JepretYukSpacing.lg),
                PrimaryButton(
                  label: 'Mulai Jepret',
                  icon: Icons.camera_alt_rounded,
                  onPressed: onStart,
                ),
                const SizedBox(height: JepretYukSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      size: 14,
                      color: JepretYukColors.inkSoft,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Tanpa daftar • hasil langsung tersimpan',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: JepretYukColors.inkSoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _SparkleRow extends StatelessWidget {
  const _SparkleRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          const Padding(
            padding: EdgeInsets.only(left: 2),
            child: Icon(
              Icons.star_rounded,
              size: 14,
              color: JepretYukColors.marigold,
            ),
          ),
      ],
    );
  }
}

/// Three overlapping strips fanned out like a photobooth print.
class _PhotoStripDecoration extends StatelessWidget {
  const _PhotoStripDecoration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 168,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _strip(
            angle: -0.16,
            offset: const Offset(-58, 6),
            colors: const [Color(0xFFFFBFA9), Color(0xFFFFD6B0)],
            label: 'squad',
          ),
          _strip(
            angle: 0.16,
            offset: const Offset(58, 6),
            colors: const [Color(0xFFC9B5EF), Color(0xFFB7D8F5)],
            label: 'bestie',
          ),
          _strip(
            angle: -0.02,
            offset: const Offset(0, -6),
            colors: const [Color(0xFFFF9E7A), Color(0xFFF5A524)],
            label: 'just for fun!',
            elevated: true,
          ),
        ],
      ),
    );
  }

  Widget _strip({
    required double angle,
    required Offset offset,
    required List<Color> colors,
    required String label,
    bool elevated = false,
  }) {
    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 116,
          padding: const EdgeInsets.fromLTRB(7, 7, 7, 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: elevated ? JepretYukShadows.lifted : JepretYukShadows.soft,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++) ...[
                Container(
                  height: 40,
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [colors[i % colors.length], colors[(i + 1) % colors.length]],
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    i == 1
                        ? Icons.favorite_rounded
                        : Icons.photo_camera_front_rounded,
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 18,
                  ),
                ),
              ],
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: JepretYukColors.muted,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!),
                const SizedBox(width: 2),
                const Icon(Icons.arrow_forward_rounded, size: 16),
              ],
            ),
          ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(JepretYukSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: tint, size: 22),
              ),
              const SizedBox(height: JepretYukSpacing.sm),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: JepretYukSpacing.xxs),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedTemplate extends StatelessWidget {
  const _FeaturedTemplate({required this.template, required this.onTap});

  final PhotoTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 132,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(JepretYukRadii.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TemplateThumbnail(
                template: template,
                photoCount: 4,
                showTagline: false,
                radius: 16,
                patternDensity: 1.4,
              ),
            ),
            const SizedBox(height: JepretYukSpacing.xs),
            Text(
              template.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontSize: 13),
            ),
            Text(
              template.category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    const steps = [
      (Icons.camera_alt_outlined, 'Jepret', 'Ambil 1–4 foto'),
      (Icons.auto_fix_high_outlined, 'Pilih gaya', 'Template & motif'),
      (Icons.download_rounded, 'Simpan', 'Galeri atau bagikan'),
    ];
    return Container(
      padding: const EdgeInsets.all(JepretYukSpacing.md),
      decoration: BoxDecoration(
        color: JepretYukColors.surfaceTint,
        borderRadius: BorderRadius.circular(JepretYukRadii.card),
        border: Border.all(color: JepretYukColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cara kerjanya',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: JepretYukSpacing.md),
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: JepretYukColors.borderStrong,
                    ),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: JepretYukColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: JepretYukColors.border),
                        ),
                        child: Icon(
                          steps[i].$1,
                          size: 19,
                          color: JepretYukColors.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        steps[i].$2,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        steps[i].$3,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _FriendlyNote extends StatelessWidget {
  const _FriendlyNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(JepretYukSpacing.md),
      decoration: BoxDecoration(
        color: JepretYukColors.surface,
        borderRadius: BorderRadius.circular(JepretYukRadii.card),
        border: Border.all(color: JepretYukColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: JepretYukColors.lavender.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: JepretYukColors.lavender,
              size: 20,
            ),
          ),
          const SizedBox(width: JepretYukSpacing.sm),
          Expanded(
            child: Text(
              'Simpan kenangan manis dalam beberapa jepretan.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
