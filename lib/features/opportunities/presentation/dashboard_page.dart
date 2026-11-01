import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/seek_refresh_bookmarklet.dart';
import '../domain/job_posting.dart';
import 'widgets/opportunity_card.dart';

enum _JobSort { lowestPace, fewestApplicants, mostApplicants, newest, original }

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    required this.repository,
    required this.themeMode,
    required this.onThemeModeChanged,
    super.key,
  });

  final JobRepository repository;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  JobFamily? _family;
  JobRegion? _region;
  SeniorityBand? _seniority;
  EligibilityKind? _eligibility;
  _JobSort _sort = _JobSort.lowestPace;
  bool _onlyReportedCounts = false;
  bool _hideClosed = true;
  bool _reloadingJobs = false;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<JobPosting> get _filteredJobs {
    final query = _searchController.text.trim().toLowerCase();
    final jobs = widget.repository.getJobs().where((job) {
      if (_family != null && job.family != _family) return false;
      if (_region != null && job.region != _region) return false;
      if (_seniority != null && job.seniority != _seniority) return false;
      if (_hideClosed && job.isActive == false) return false;
      if (_eligibility != null &&
          !job.requirements.any(
            (requirement) => requirement.kind == _eligibility,
          )) {
        return false;
      }
      if (_onlyReportedCounts && job.competition.reportedCount == null) {
        return false;
      }
      if (query.isEmpty) return true;
      final searchable = <String>[
        job.title,
        job.employer,
        job.location,
        job.region.label,
        job.family.label,
        job.specialisation,
        ...job.skills,
        ...job.backgroundTags,
        ...job.requirements.map((requirement) => requirement.label),
      ].join(' ').toLowerCase();
      return searchable.contains(query);
    }).toList();

    switch (_sort) {
      case _JobSort.lowestPace:
        jobs.sort((a, b) {
          final now = DateTime.now();
          final aRate = a.estimatedApplicantsPerDayAt(now);
          final bRate = b.estimatedApplicantsPerDayAt(now);
          if (aRate == null) return bRate == null ? 0 : 1;
          if (bRate == null) return -1;
          return aRate.compareTo(bRate);
        });
        break;
      case _JobSort.fewestApplicants:
        jobs.sort((a, b) {
          final aCount = a.competition.reportedCount;
          final bCount = b.competition.reportedCount;
          if (aCount == null) return bCount == null ? 0 : 1;
          if (bCount == null) return -1;
          return aCount.compareTo(bCount);
        });
        break;
      case _JobSort.newest:
        jobs.sort((a, b) => b.postedAt.compareTo(a.postedAt));
        break;
      case _JobSort.mostApplicants:
        jobs.sort((a, b) {
          final aCount = a.competition.reportedCount;
          final bCount = b.competition.reportedCount;
          if (aCount == null) return bCount == null ? 0 : 1;
          if (bCount == null) return -1;
          return bCount.compareTo(aCount);
        });
        break;
      case _JobSort.original:
        break;
    }
    return jobs;
  }

  @override
  Widget build(BuildContext context) {
    final jobs = _filteredJobs;
    final allJobs = widget.repository.getJobs();
    final countReported = allJobs
        .where((job) => job.competition.reportedCount != null)
        .length;
    final lowVolume = allJobs
        .where((job) => job.competition.volumeLabel?.toLowerCase() == 'low')
        .length;
    final staleSnapshots = allJobs.where((job) {
      return DateTime.now().difference(job.competition.checkedAt) >
          const Duration(days: 2);
    }).length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 22,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.radar_rounded,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 21,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Opportunity Radar',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Reload jobs from the bundled SEEK JSON',
            onPressed: _reloadingJobs ? null : _reloadJobDataset,
            icon: _reloadingJobs
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.dataset_outlined),
          ),
          IconButton(
            tooltip: 'Refresh SEEK snapshots',
            onPressed: _showRefreshGuide,
            icon: const Icon(Icons.sync_rounded),
          ),
          IconButton(
            tooltip: Theme.of(context).brightness == Brightness.dark
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: () => widget.onThemeModeChanged(
              Theme.of(context).brightness == Brightness.dark
                  ? ThemeMode.light
                  : ThemeMode.dark,
            ),
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          PopupMenuButton<ThemeMode>(
            tooltip: 'Theme settings',
            initialValue: widget.themeMode,
            onSelected: widget.onThemeModeChanged,
            icon: const Icon(Icons.more_vert_rounded),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: ThemeMode.light,
                child: ListTile(
                  leading: Icon(Icons.light_mode_outlined),
                  title: Text('Light'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: ThemeMode.dark,
                child: ListTile(
                  leading: Icon(Icons.dark_mode_outlined),
                  title: Text('Dark'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: ThemeMode.system,
                child: ListTile(
                  leading: Icon(Icons.settings_brightness_outlined),
                  title: Text('Use device setting'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SelectionArea(
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontalPadding = constraints.maxWidth < 600
                  ? 16.0
                  : 28.0;
              // Keep the viewport full width so scrolling also works in the margins.
              final sidePadding =
                  horizontalPadding +
                  (constraints.maxWidth > 1180
                      ? (constraints.maxWidth - 1180) / 2
                      : 0);
              return ScrollConfiguration(
                behavior: const MaterialScrollBehavior().copyWith(
                  scrollbars: false,
                ),
                child: Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  interactive: true,
                  thickness: 8,
                  radius: const Radius.circular(8),
                  child: CustomScrollView(
                    key: const PageStorageKey('opportunity-dashboard'),
                    controller: _scrollController,
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          sidePadding,
                          20,
                          sidePadding,
                          0,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _PageHeading(),
                              const SizedBox(height: 20),
                              _MarketRatioPreview(),
                              const SizedBox(height: 16),
                              _SnapshotNotice(
                                countReported: countReported,
                                staleSnapshots: staleSnapshots,
                              ),
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  _MetricCard(
                                    icon: Icons.work_outline_rounded,
                                    value: '${allJobs.length}',
                                    label: 'tracked listings',
                                  ),
                                  _MetricCard(
                                    icon: Icons.analytics_outlined,
                                    value: '$countReported',
                                    label: 'with a reported count',
                                  ),
                                  _MetricCard(
                                    icon: Icons.trending_down_rounded,
                                    value: '$lowVolume',
                                    label: 'labelled “Low” by SEEK',
                                    accent: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 26),
                              Text(
                                'Explore roles',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 12),
                              _buildFilters(context),
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 12,
                                runSpacing: 6,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    '${jobs.length} ${jobs.length == 1 ? 'role' : 'roles'} match your filters',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  if (jobs.isNotEmpty)
                                    Text(
                                      'Sorted by ${_sortLabel(_sort).toLowerCase()}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: sidePadding),
                        sliver: jobs.isEmpty
                            ? const SliverToBoxAdapter(child: _EmptyState())
                            : SliverList.builder(
                                itemCount: jobs.length,
                                itemBuilder: (context, index) {
                                  final job = jobs[index];
                                  return Padding(
                                    key: ValueKey(job.seekUrl),
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: OpportunityCard(
                                      job: job,
                                      onOpen: () => _openJob(job),
                                    ),
                                  );
                                },
                              ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          sidePadding,
                          6,
                          sidePadding,
                          48,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            'Applicant snapshots change. Check the SEEK ad before applying; older listings may already be closed.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: 'Search title, skill, licence, or employer',
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(_searchController.clear),
                  ),
          ),
        ),
        const SizedBox(height: 13),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All families'),
              selected: _family == null,
              onSelected: (_) => setState(() => _family = null),
            ),
            ...JobFamily.values.map((family) {
              return ChoiceChip(
                label: Text(family.label),
                selected: _family == family,
                onSelected: (_) =>
                    setState(() => _family = _family == family ? null : family),
              );
            }),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 190,
              child: DropdownButtonFormField<JobRegion?>(
                key: ValueKey(_region),
                initialValue: _region,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Location'),
                items: [
                  const DropdownMenuItem<JobRegion?>(
                    value: null,
                    child: Text('All Australia'),
                  ),
                  ...JobRegion.values
                      .where((region) => region != JobRegion.unknown)
                      .map(
                        (region) => DropdownMenuItem<JobRegion?>(
                          value: region,
                          child: Text(
                            region.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                ],
                onChanged: (value) => setState(() => _region = value),
              ),
            ),
            SizedBox(
              width: 180,
              child: DropdownButtonFormField<SeniorityBand?>(
                key: ValueKey(_seniority),
                initialValue: _seniority,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Seniority'),
                items: [
                  const DropdownMenuItem<SeniorityBand?>(
                    value: null,
                    child: Text('All levels'),
                  ),
                  ...SeniorityBand.values.map(
                    (level) => DropdownMenuItem<SeniorityBand?>(
                      value: level,
                      child: Text(level.label, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _seniority = value),
              ),
            ),
            SizedBox(
              width: 205,
              child: DropdownButtonFormField<EligibilityKind?>(
                key: ValueKey(_eligibility),
                initialValue: _eligibility,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Eligibility'),
                items: [
                  const DropdownMenuItem<EligibilityKind?>(
                    value: null,
                    child: Text('Any requirement'),
                  ),
                  ...EligibilityKind.values.map(
                    (kind) => DropdownMenuItem<EligibilityKind?>(
                      value: kind,
                      child: Text(kind.label, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _eligibility = value),
              ),
            ),
            SizedBox(
              width: 290,
              child: DropdownButtonFormField<_JobSort>(
                key: ValueKey(_sort),
                initialValue: _sort,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Sort by'),
                items: _JobSort.values
                    .map(
                      (sort) => DropdownMenuItem(
                        value: sort,
                        child: Text(_sortLabel(sort)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _sort = value);
                },
              ),
            ),
            if (_searchController.text.isNotEmpty ||
                _family != null ||
                _region != null ||
                _seniority != null ||
                _eligibility != null ||
                _onlyReportedCounts ||
                !_hideClosed)
              TextButton.icon(
                onPressed: () => setState(() {
                  _searchController.clear();
                  _family = null;
                  _region = null;
                  _seniority = null;
                  _eligibility = null;
                  _onlyReportedCounts = false;
                  _hideClosed = true;
                }),
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Reset filters'),
              ),
            FilterChip(
              avatar: Icon(
                Icons.numbers_rounded,
                size: 18,
                color: _onlyReportedCounts
                    ? theme.colorScheme.onSecondaryContainer
                    : theme.colorScheme.onSurfaceVariant,
              ),
              label: const Text('Count shown only'),
              selected: _onlyReportedCounts,
              onSelected: (selected) =>
                  setState(() => _onlyReportedCounts = selected),
            ),
            FilterChip(
              avatar: Icon(
                Icons.check_circle_outline_rounded,
                size: 18,
                color: _hideClosed
                    ? theme.colorScheme.onSecondaryContainer
                    : theme.colorScheme.onSurfaceVariant,
              ),
              label: const Text('Hide SEEK-closed listings'),
              selected: _hideClosed,
              onSelected: (selected) => setState(() => _hideClosed = selected),
            ),
          ],
        ),
      ],
    );
  }

  String _sortLabel(_JobSort sort) => switch (sort) {
    _JobSort.lowestPace => 'Lowest applicants / day',
    _JobSort.fewestApplicants => 'Fewest applicants',
    _JobSort.mostApplicants => 'Most applicants',
    _JobSort.newest => 'Most recently posted',
    _JobSort.original => 'Sample order',
  };

  void _showRefreshGuide() {
    showDialog<void>(
      context: context,
      builder: (context) => _RefreshGuideDialog(
        repository: widget.repository,
        onApplied: () => setState(() {}),
      ),
    );
  }

  Future<void> _reloadJobDataset() async {
    setState(() => _reloadingJobs = true);
    try {
      final count = await widget.repository.reloadDataset();
      if (!mounted) return;
      setState(() => _reloadingJobs = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Loaded $count jobs from the local dataset.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _reloadingJobs = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not reload the SEEK dataset: $error')),
      );
    }
  }

  Future<void> _openJob(JobPosting job) async {
    final uri = Uri.tryParse(job.seekUrl);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this listing.')),
      );
    }
  }
}

class _RefreshGuideDialog extends StatefulWidget {
  const _RefreshGuideDialog({
    required this.repository,
    required this.onApplied,
  });

  final JobRepository repository;
  final VoidCallback onApplied;

  @override
  State<_RefreshGuideDialog> createState() => _RefreshGuideDialogState();
}

class _RefreshGuideDialogState extends State<_RefreshGuideDialog> {
  final _jsonController = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  Future<void> _copyBookmarklet() async {
    final script = buildSeekRefreshBookmarklet(widget.repository.getJobs());
    await Clipboard.setData(ClipboardData(text: script));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('SEEK refresh bookmark copied.')),
    );
  }

  Future<void> _pasteClipboard() async {
    try {
      final content = await Clipboard.getData('text/plain');
      if (!mounted) return;
      if (content?.text == null || content!.text!.isEmpty) {
        setState(
          () => _error = 'Clipboard is empty. Run the SEEK bookmark first.',
        );
        return;
      }
      setState(() {
        _jsonController.text = content.text!;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error = 'Could not read the clipboard. Paste the JSON below.',
      );
    }
  }

  Future<void> _applySnapshot() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final updated = await widget.repository.importRefreshJson(
        _jsonController.text,
      );
      if (!mounted) return;
      widget.onApplied();
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Updated $updated SEEK listing snapshots.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error is FormatException
            ? error.message
            : 'Could not save this refresh. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final jobs = widget.repository.getJobs();
    final idsInBookmark = jobs
        .where((job) => job.id.startsWith('seek-'))
        .length;

    return AlertDialog(
      icon: const Icon(Icons.sync_rounded),
      title: const Text('Refresh SEEK snapshots'),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This local dashboard cannot read SEEK pages directly because the browser blocks cross-site requests. A bookmark runs the fetch from SEEK itself, then you import its result here.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _copyBookmarklet,
                icon: const Icon(Icons.content_copy_rounded),
                label: const Text('Copy refresh bookmarklet'),
              ),
              const SizedBox(height: 10),
              Text(
                'One-time setup: add the copied text as a Chrome bookmark URL. To refresh, open any SEEK Australia page and click that bookmark. It checks $idsInBookmark tracked listings in your browser session and copies a JSON snapshot.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Then return here, paste the copied snapshot, and apply it. The dashboard saves refresh history in this browser so the next check can show how the count changed.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _pasteClipboard,
                  icon: const Icon(Icons.content_paste_rounded),
                  label: const Text('Paste refreshed JSON'),
                ),
              ),
              TextField(
                controller: _jsonController,
                minLines: 4,
                maxLines: 8,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
                decoration: const InputDecoration(
                  labelText: 'SEEK refresh JSON',
                  hintText: 'Paste the snapshot copied by the bookmarklet',
                  alignLabelWithHint: true,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        FilledButton.icon(
          onPressed: _busy ? null : _applySnapshot,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_rounded),
          label: const Text('Apply update'),
        ),
      ],
    );
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Find the right opening,\nnot just the lowest count.',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w900,
            height: 1.08,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Explore roles across Australia in software, ECE, health, field service, trades and labour. Compare requirements and SEEK’s reported applicant snapshots.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _MarketRatioPreview extends StatelessWidget {
  const _MarketRatioPreview();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.colorScheme.primary, width: 1.5),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(
            Icons.balance_rounded,
            size: 26,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          SizedBox(
            width: 280,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Skill market ratio · planned',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Compare jobs ÷ applicants for the same skill, location and time window.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Waiting for comparable market data',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SnapshotNotice extends StatelessWidget {
  const _SnapshotNotice({
    required this.countReported,
    required this.staleSnapshots,
  });

  final int countReported;
  final int staleSnapshots;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'SEEK shows a per-listing count for $countReported roles. These snapshots do not tell us how many applicants are qualified or unique. SEEK does not document the exact counting rules for this field.${staleSnapshots > 0 ? ' $staleSnapshots listings have not been refreshed in over 2 days.' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    this.accent = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 190),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: accent
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: accent
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.primary,
          ),
          const SizedBox(width: 11),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(label, style: theme.textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(
            Icons.manage_search_rounded,
            size: 34,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(
            'No roles match these filters',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try another family, level, or search term.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
