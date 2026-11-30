import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radii.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/platform/desktop_files.dart';
import '../../../core/utils/app_messages.dart';
import '../../../core/utils/page_padding.dart';
import '../../../data/repositories/schedule_repository.dart';

/// Export hub, grouped into categories. Only "Excel templates" for now.
class ImportExportPage extends StatefulWidget {
  const ImportExportPage({super.key});

  @override
  State<ImportExportPage> createState() => _ImportExportPageState();
}

class _ImportExportPageState extends State<ImportExportPage> {
  final _schedule = getIt<ScheduleRepository>();
  String? _downloadingVariant;

  Future<void> _export(String variant, String fileName) async {
    setState(() => _downloadingVariant = variant);
    try {
      final bytes = await _schedule.downloadBarChartTemplate(variant: variant);
      if (!mounted) return;
      if (bytes.isEmpty) {
        showAppMessage(
          context,
          'Template download requires API mode (connect to the backend server).',
        );
        return;
      }
      final file = await saveToDownloadsAndOpen(fileName, bytes);
      if (!mounted) return;
      showSuccessAlert(context, 'Saved to ${file.path}');
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, 'Could not export template. $e');
    } finally {
      if (mounted) setState(() => _downloadingVariant = null);
    }
  }

  Widget _card(_Template t) => _TemplateCard(
    template: t,
    busy: _downloadingVariant == t.variant,
    disabled: _downloadingVariant != null,
    onExport: () => _export(t.variant, t.fileName),
  );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: pagePadding(context),
      children: [
        _Category(
          title: 'Excel templates',
          subtitle:
              'Blank DPWH workbooks with built-in formulas, ready to fill '
              'out in Excel and import back into a project.',
          children: [for (final t in _templates) _card(t)],
        ),
        // Add more _Category sections (e.g. project exports) below.
      ],
    );
  }
}

class _Template {
  const _Template({
    required this.variant,
    required this.fileName,
    required this.title,
    required this.badge,
    required this.icon,
    required this.description,
    required this.includes,
  });

  final String variant;
  final String fileName;
  final String title;
  final String badge;
  final IconData icon;
  final String description;
  final List<String> includes;
}

const _templates = [
  _Template(
    variant: 'original',
    fileName: 'DPWH_Bar_Chart_Original_Template.xlsx',
    title: 'Original Gantt Chart',
    badge: 'DPWH SF-INFR-41',
    icon: Icons.view_timeline_outlined,
    description:
        'Bar Chart schedule for new projects. Save a copy when revising for '
        'a Variation Order.',
    includes: [
      'Items of Work with duration & day to start',
      'Conditional-format Gantt bars',
      'Weighted S-Curve',
    ],
  ),
  _Template(
    variant: 'dupa',
    fileName: 'DPWH_DUPA_Template.xlsx',
    title: 'DUPA',
    badge: 'Sections A–J',
    icon: Icons.receipt_long_outlined,
    description:
        'Detailed Unit Price Analysis. Duplicate the DUPA tab once per Item '
        'of Work.',
    includes: [
      'Labor (A), Equipment (B), Materials (C)',
      'Direct cost, OCM, profit & VAT (D–I)',
      'Total adjusted & unit cost (J)',
    ],
  ),
];

/// A titled group of cards laid out in a responsive grid.
class _Category extends StatelessWidget {
  const _Category({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: AppRadii.smAll,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 760 ? 2 : 1;
              // Rows of [cols] cards; IntrinsicHeight + stretch gives every
              // card in a row the height of the tallest one.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i += cols) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.lg),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var j = i; j < i + cols; j++) ...[
                            if (j > i) const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              child: j < children.length
                                  ? children[j]
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.busy,
    required this.disabled,
    required this.onExport,
  });

  final _Template template;
  final bool busy;
  final bool disabled;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: cs.onSurfaceVariant,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: 0.14),
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: Icon(template.icon, color: cs.onPrimaryContainer),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(template.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: AppRadii.smAll,
                        ),
                        child: Text(
                          template.badge,
                          style: const TextStyle(
                            color: AppColors.brandGoldText,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(template.description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            for (final line in template.includes)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(line, style: muted)),
                  ],
                ),
              ),
            // Pushes the export footer to the bottom so both cards align.
            const Spacer(),
            const Divider(height: AppSpacing.xl),
            Row(
              children: [
                const Icon(Icons.description_outlined, size: 16),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    template.fileName,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                FilledButton.icon(
                  onPressed: disabled ? null : onExport,
                  icon: busy
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Export .xlsx'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
