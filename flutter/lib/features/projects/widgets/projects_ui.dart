import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../data/models/project.dart';

/// shadcn/ui building blocks shared by the projects screens.

/// Project status as a shadcn badge: solid for active work, secondary for
/// finished, destructive when the client asked for changes, outline while
/// waiting on someone.
class ProjectsStatusBadge extends StatelessWidget {
  const ProjectsStatusBadge({super.key, required this.status});

  final ProjectStatus status;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      status.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return switch (status) {
      ProjectStatus.ongoing => ShadBadge(child: label),
      ProjectStatus.completed ||
      ProjectStatus.closed => ShadBadge.secondary(child: label),
      ProjectStatus.changesRequested => ShadBadge.destructive(child: label),
      ProjectStatus.requested ||
      ProjectStatus.siteEngineerPending ||
      ProjectStatus.accepted ||
      ProjectStatus.onHold => ShadBadge.outline(child: label),
    };
  }
}

/// [ShadProgress] with an optional tick marking planned progress. Values are
/// 0–1.
class ProjectsProgressBar extends StatelessWidget {
  const ProjectsProgressBar({
    super.key,
    required this.value,
    this.planned,
    this.height = 8,
    this.semanticsLabel,
  });

  final double value;
  final double? planned;
  final double height;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final cs = ShadTheme.of(context).colorScheme;
    final v = value.clamp(0.0, 1.0).toDouble();
    final p = planned?.clamp(0.0, 1.0).toDouble();
    return Semantics(
      label: semanticsLabel,
      value: '${(v * 100).round()}%',
      child: SizedBox(
        height: height + (p == null ? 0 : 8),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ShadProgress(value: v, minHeight: height),
            if (p != null)
              Align(
                alignment: Alignment(p * 2 - 1, 0),
                child: Container(
                  width: 2,
                  decoration: BoxDecoration(
                    color: cs.mutedForeground,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A [ShadCard] section: compact title and description, optional trailing
/// control, then the body. Use [flush] for edge-to-edge lists.
class ProjectsSectionCard extends StatelessWidget {
  const ProjectsSectionCard({
    super.key,
    required this.title,
    this.description,
    this.trailing,
    required this.child,
    this.flush = false,
  });

  final String title;
  final String? description;
  final Widget? trailing;
  final Widget child;
  final bool flush;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final header = Padding(
      padding: flush
          ? const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.lg,
            )
          : const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.large),
                if (description != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(description!, style: theme.textTheme.muted),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.md),
            Flexible(child: trailing!),
          ],
        ],
      ),
    );
    return ShadCard(
      padding: flush ? EdgeInsets.zero : const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (flush) const ShadSeparator.horizontal(margin: EdgeInsets.zero),
          child,
        ],
      ),
    );
  }
}

/// A clickable shadcn card surface: pointer cursor and a stronger border on
/// hover (desktop), plain tap on touch.
class ProjectsClickableCard extends StatefulWidget {
  const ProjectsClickableCard({
    super.key,
    required this.onTap,
    required this.child,
    this.footer,
  });

  final VoidCallback onTap;
  final Widget child;

  /// Sits under a separator, outside the tap target (e.g. its own buttons).
  final Widget? footer;

  @override
  State<ProjectsClickableCard> createState() => _ProjectsClickableCardState();
}

class _ProjectsClickableCardState extends State<ProjectsClickableCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final cs = theme.colorScheme;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: cs.card,
          borderRadius: theme.radius,
          border: Border.all(
            color: _hover
                ? cs.mutedForeground.withValues(alpha: 0.5)
                : cs.border,
          ),
          boxShadow: _hover
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: theme.radius,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onTap,
                  child: widget.child,
                ),
              ),
              if (widget.footer != null) ...[
                const ShadSeparator.horizontal(margin: EdgeInsets.zero),
                widget.footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
