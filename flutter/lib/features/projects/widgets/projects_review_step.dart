import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/planned_material.dart';
import '../../../shared/widgets/app_info_row.dart';
import '../../../shared/widgets/app_location_map.dart';

/// Wizard step 4: everything entered, with a way back to each step, and
/// what happens when the request is sent.
class ProjectsReviewStep extends StatelessWidget {
  const ProjectsReviewStep({
    super.key,
    required this.isNew,
    required this.code,
    required this.name,
    required this.clientName,
    required this.siteEngineerName,
    required this.start,
    required this.end,
    required this.location,
    required this.pin,
    required this.contract,
    required this.downPaymentPct,
    required this.retentionPct,
    required this.categories,
    this.barChartPreview,
    required this.onEdit,
  });

  final bool isNew;
  final String code;
  final String name;
  final String clientName;
  final String? siteEngineerName;
  final DateTime start;
  final DateTime end;
  final String location;
  final LatLng? pin;
  final double contract;
  final double downPaymentPct;
  final double retentionPct;
  final List<(String, double)> categories;
  final ItemsExcelPreview? barChartPreview;
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    Widget section(String title, int step, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ShadButton.link(
              size: ShadButtonSize.sm,
              onPressed: () => onEdit(step),
              leading: const Icon(LucideIcons.pencil, size: 14),
              child: const Text('Edit'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ...children,
      ],
    );
    final divider = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: const ShadSeparator.horizontal(margin: EdgeInsets.zero),
    );
    final allocated = categories.fold(0.0, (s, c) => s + c.$2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        section('Project details', 0, [
          AppInfoRow(label: 'Code', value: code.trim().toUpperCase()),
          AppInfoRow(label: 'Name', value: name.trim()),
          AppInfoRow(label: 'Client', value: clientName),
          if (siteEngineerName != null)
            AppInfoRow(label: 'Site engineer', value: siteEngineerName!),
          AppInfoRow(
            label: 'Schedule',
            value:
                '${Formatters.dateRange(start, end)} · '
                '${end.difference(start).inDays} days',
          ),
        ]),
        divider,
        section('Site location', 1, [
          AppInfoRow(label: 'Location', value: location.trim()),
          if (pin != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: shad.radius,
              child: IgnorePointer(
                child: AppLocationMap(pin: pin, height: 180),
              ),
            ),
          ] else
            const AppInfoRow(label: 'Map pin', value: 'Not placed'),
        ]),
        divider,
        section('Budget', 2, [
          AppInfoRow(
            label: 'Contract amount',
            value: Formatters.peso(contract),
          ),
          AppInfoRow(
            label: 'Down payment',
            value: '${downPaymentPct.toStringAsFixed(0)}%',
          ),
          AppInfoRow(
            label: 'Retention',
            value: '${retentionPct.toStringAsFixed(0)}%',
          ),
          if (isNew) ...[
            const Divider(height: AppSpacing.xl),
            if (barChartPreview != null && barChartPreview!.items.isNotEmpty)
              AppInfoRow(
                label: 'Bar Chart items',
                value:
                    '${barChartPreview!.items.length} items'
                    '${barChartPreview!.sheet != null ? ' · Sheet ${barChartPreview!.sheet}' : ''}',
              )
            else if (categories.isEmpty)
              const AppInfoRow(label: 'Categories', value: 'None yet')
            else ...[
              for (final (n, a) in categories)
                AppInfoRow(label: n, value: Formatters.peso(a)),
              AppInfoRow(
                label: 'Allocated',
                value:
                    '${Formatters.peso(allocated)} of '
                    '${Formatters.peso(contract)}',
              ),
            ],
          ],
        ]),
        if (isNew) ...[
          const SizedBox(height: AppSpacing.xxl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: shad.colorScheme.muted,
              borderRadius: shad.radius,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What happens next',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final (i, line) in [
                  '$clientName gets the project request and can accept, ask '
                      'for changes or decline.',
                  'Once they accept, ${siteEngineerName ?? 'the site engineer'} '
                      'gets it.',
                  'When both accept, you can start the project.',
                ].indexed)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.surface,
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          child: Text(
                            '${i + 1}',
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            line,
                            style: textTheme.bodyMedium?.copyWith(height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
