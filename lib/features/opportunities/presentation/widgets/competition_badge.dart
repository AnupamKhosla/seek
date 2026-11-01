import 'package:flutter/material.dart';

import '../../../../app/job_market_theme.dart';
import '../../domain/job_posting.dart';

class CompetitionBadge extends StatelessWidget {
  const CompetitionBadge({required this.job, super.key});

  final JobPosting job;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snapshot = job.competition;
    final count = snapshot.reportedCount;
    final label = count == null ? 'Count not shown' : 'SEEK reports $count';
    final background = JobMarketTheme.volumeBackground(
      context,
      snapshot.volumeLabel,
    );
    final foreground = JobMarketTheme.volumeForeground(
      context,
      snapshot.volumeLabel,
    );

    return Tooltip(
      message:
          '${snapshot.scopeNote} Activity per day uses the change between refreshes when available; otherwise it divides the current count by the rounded posting age. It is a sorting clue, not a forecast.',
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              snapshot.volumeLabel ?? 'Applicant volume',
              style: theme.textTheme.labelMedium?.copyWith(color: foreground),
            ),
            const SizedBox(height: 5),
            Text(
              job.activitySummaryAt(DateTime.now()),
              softWrap: true,
              style: theme.textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
