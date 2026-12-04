import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../data/models/project_assignment.dart';
import '../viewmodels/project_overview_viewmodel.dart';
import 'projects_ui.dart';

/// Team roster on shadcn: avatar, name and role, a badge only when the
/// person has not accepted yet, remove as a ghost icon button.
class ProjectsTeamCard extends StatelessWidget {
  const ProjectsTeamCard({
    super.key,
    required this.team,
    this.onAdd,
    this.onRemove,
    this.canRemove,
  });

  final List<TeamMember> team;
  final VoidCallback? onAdd;
  final ValueChanged<TeamMember>? onRemove;
  final bool Function(TeamMember member)? canRemove;

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final tt = theme.textTheme;

    return ProjectsSectionCard(
      title: 'Team',
      description: team.isEmpty
          ? null
          : '${team.length} ${team.length == 1 ? 'person' : 'people'}',
      flush: true,
      trailing: onAdd == null
          ? null
          : ShadButton.outline(
              size: ShadButtonSize.sm,
              onPressed: onAdd,
              leading: const Icon(LucideIcons.userPlus, size: 14),
              child: const Text('Add'),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (team.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text('No one is assigned yet.', style: tt.muted),
            ),
          for (final (i, m) in team.indexed) ...[
            if (i > 0) const ShadSeparator.horizontal(margin: EdgeInsets.zero),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  ShadAvatar(
                    null,
                    size: const Size.square(36),
                    placeholder: Center(
                      child: Text(
                        _initials(m.user?.fullName ?? '?'),
                        style: tt.small.copyWith(fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.user?.fullName ?? 'Unknown user',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.small.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          [
                            m.assignment.roleOnProject.label,
                            ?m.assignment.note,
                          ].join(' · '),
                          style: tt.muted.copyWith(fontSize: 13),
                        ),
                        if (m.assignment.response !=
                            RequestResponse.accepted) ...[
                          const SizedBox(height: AppSpacing.xs + 2),
                          m.assignment.response == RequestResponse.declined
                              ? ShadBadge.destructive(
                                  child: Text(m.assignment.response.label),
                                )
                              : ShadBadge.outline(
                                  child: Text(m.assignment.response.label),
                                ),
                        ],
                      ],
                    ),
                  ),
                  if (onRemove != null && (canRemove?.call(m) ?? true)) ...[
                    const SizedBox(width: AppSpacing.xs),
                    ShadTooltip(
                      builder: (_) => const Text('Remove from team'),
                      child: ShadIconButton.ghost(
                        icon: const Icon(LucideIcons.userMinus, size: 16),
                        onPressed: () => onRemove!(m),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
