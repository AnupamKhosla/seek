import 'package:flutter/material.dart';

import '../../../../app/job_market_theme.dart';
import '../../domain/job_posting.dart';
import 'competition_badge.dart';

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({required this.job, required this.onOpen, super.key});

  final JobPosting job;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final titleBlock = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${job.employer} · ${job.location}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    );
                    final badge = CompetitionBadge(job: job);
                    if (constraints.maxWidth < 620) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          titleBlock,
                          const SizedBox(height: 12),
                          badge,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: titleBlock),
                        const SizedBox(width: 12),
                        badge,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    _InfoTag(
                      icon: Icons.grid_view_rounded,
                      label: job.family.label,
                    ),
                    _InfoTag(
                      icon: Icons.stairs_rounded,
                      label: job.seniority.label,
                    ),
                    _InfoTag(
                      icon: Icons.category_outlined,
                      label: job.specialisation,
                    ),
                    ...job.backgroundTags.map(
                      (background) => _InfoTag(
                        icon: Icons.school_outlined,
                        label: '$background relevant',
                      ),
                    ),
                    if (job.payNote != null)
                      _InfoTag(
                        icon: Icons.payments_outlined,
                        label: job.payNote!,
                      ),
                  ],
                ),
                if (job.requirements.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: job.requirements.take(3).map((requirement) {
                      return _RequirementTag(requirement: requirement);
                    }).toList(),
                  ),
                ],
                if (job.skills.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Skills  ',
                          style: theme.textTheme.labelMedium,
                        ),
                        TextSpan(
                          text: job.skills.take(6).join('  ·  '),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 15),
                Divider(height: 1, color: theme.colorScheme.outlineVariant),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 10,
                  spacing: 16,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        Text(
                          'Posted ${formatPostedAge(DateTime.now().difference(job.postedAt))} ago · checked ${_shortDate(job.competition.checkedAt)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (job.postedAgeNote != null)
                          Tooltip(
                            message: job.postedAgeNote!,
                            child: Icon(
                              Icons.help_outline_rounded,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        if (job.isActive == false)
                          Text(
                            'Reported closed',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        else if (job.isActive == null)
                          Text(
                            'Status unverified',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    SelectionContainer.disabled(
                      child: OutlinedButton.icon(
                        onPressed: onOpen,
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: const Text('Open on SEEK'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: ExcludeSemantics(
              child: Container(
                width: 4,
                color: JobMarketTheme.volumeAccent(
                  context,
                  job.competition.volumeLabel,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _shortDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _RequirementTag extends StatelessWidget {
  const _RequirementTag({required this.requirement});

  final EligibilityRequirement requirement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRequired = requirement.status == RequirementStatus.required;
    return Tooltip(
      message: '${requirement.status.label}: ${requirement.evidence}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: JobMarketTheme.requirementBackground(
            context,
            required: isRequired,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isRequired
                  ? Icons.assignment_late_outlined
                  : Icons.fact_check_outlined,
              size: 14,
              color: JobMarketTheme.requirementForeground(
                context,
                required: isRequired,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '${requirement.label} · ${requirement.status.label}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: JobMarketTheme.requirementForeground(
                  context,
                  required: isRequired,
                ),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
