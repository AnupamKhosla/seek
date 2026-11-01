import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/job_posting.dart';

/// The dashboard reads jobs through a source interface. A database-backed
/// source can replace the bundled JSON source without changing the UI.
abstract interface class JobDatasetSource {
  Future<List<JobPosting>> loadJobs({bool forceReload = false});
}

class AssetSeekJobDatasetSource implements JobDatasetSource {
  AssetSeekJobDatasetSource({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  static const assetPath = 'data/seek_collection.json';
  final AssetBundle _bundle;

  @override
  Future<List<JobPosting>> loadJobs({bool forceReload = false}) async {
    if (forceReload) _bundle.evict(assetPath);
    final rawJson = await _bundle.loadString(assetPath, cache: false);
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic> || decoded['items'] is! List) {
      throw const FormatException(
        'Expected data/seek_collection.json with an items list.',
      );
    }

    final records = (decoded['items'] as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(_jobFromJson)
        .toList(growable: true);
    final expectedCount = decoded['uniqueJobCount'];
    if (expectedCount is int && expectedCount != records.length) {
      throw FormatException(
        'The SEEK dataset declares $expectedCount jobs but contains ${records.length}.',
      );
    }
    if (records.isEmpty) {
      throw const FormatException('The SEEK dataset contains no job records.');
    }

    final ids = <String>{};
    for (final record in records) {
      if (!ids.add(record.id)) {
        throw FormatException('Duplicate SEEK job ID: ${record.id}.');
      }
    }
    return List<JobPosting>.unmodifiable(records);
  }

  JobPosting _jobFromJson(Map<String, dynamic> json) {
    final id = _requiredString(json, 'id');
    final title = _requiredString(json, 'title');
    final employer = _requiredString(json, 'employer');
    final location = _requiredString(json, 'location');
    final seekUrl = _requiredString(json, 'seekUrl');
    final count = json['count'];
    final checkedAt = DateTime.tryParse('${json['checkedAt']}');
    final listedAt = DateTime.tryParse('${json['listedAt']}');
    final postedAge = json['postedAge']?.toString() ?? 'Age not stated';
    if (count is! int || count < 0 || checkedAt == null) {
      throw FormatException('Invalid applicant count or capture time for $id.');
    }

    final classifications = _stringList(json['classifications']);
    final skillMentions = _mapList(json['skillMentions']);
    final skills = skillMentions
        .map((mention) => mention['skill']?.toString() ?? '')
        .where((skill) => skill.isNotEmpty)
        .toSet()
        .toList(growable: false);
    final eligibilityMentions = _mapList(json['eligibilityMentions']);
    final requirements = eligibilityMentions
        .map((mention) {
          final kind = _eligibilityKind(mention['type']?.toString());
          final label = kind.label;
          final evidence =
              mention['evidenceExcerpt']?.toString() ??
              'The listing mentions this condition; check the advert to confirm whether it is required or preferred.';
          return EligibilityRequirement(
            kind: kind,
            status: RequirementStatus.verify,
            label: '$label · verify advert',
            evidence: evidence,
          );
        })
        .toList(growable: false);

    final rawSalary = json['salary'];
    final salary = rawSalary is Map<String, dynamic>
        ? rawSalary['label']?.toString()
        : rawSalary?.toString();
    final exactVolume = json['volumeLabel']?.toString();
    final regionFamily = _jobFamily(json['family']?.toString());
    final seniority = _seniority(title);
    final topSkills = skills.take(3).join(' · ');
    final specialisation = topSkills.isNotEmpty
        ? topSkills
        : classifications.isNotEmpty
        ? classifications.first
        : regionFamily.label;

    return JobPosting(
      id: id,
      title: title,
      employer: employer,
      location: location,
      family: regionFamily,
      specialisation: specialisation,
      seniority: seniority.$1,
      seniorityEvidence: seniority.$2,
      postedAge: postedAge,
      postedAt: listedAt ?? inferPostedAt(postedAge, checkedAt),
      competition: CompetitionSnapshot(
        reportedCount: count,
        volumeLabel: _normaliseVolume(exactVolume),
        checkedAt: checkedAt,
        source: 'SEEK Australia job detail page',
        scopeNote:
            'SEEK reported $count applicants for this advert at ${checkedAt.toIso8601String()}. SEEK does not document whether counts represent unique or qualified people.',
      ),
      competitionHistory: [
        CompetitionSnapshot(
          reportedCount: count,
          volumeLabel: _normaliseVolume(exactVolume),
          checkedAt: checkedAt,
          source: 'SEEK Australia job detail page',
          scopeNote:
              'SEEK reported $count applicants for this advert at ${checkedAt.toIso8601String()}. SEEK does not document whether counts represent unique or qualified people.',
        ),
      ],
      seekUrl: seekUrl,
      skills: skills,
      requirements: requirements,
      backgroundTags: const [],
      payNote: salary == null || salary == 'NA' ? null : salary,
      isActive: json['active'] is bool ? json['active'] as bool : null,
    );
  }

  String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key]?.toString().trim();
    if (value == null || value.isEmpty) {
      throw FormatException('SEEK dataset record is missing $key.');
    }
    return value;
  }

  List<String> _stringList(dynamic value) => value is List
      ? value.map((item) => item.toString()).toList(growable: false)
      : const [];

  List<Map<String, dynamic>> _mapList(dynamic value) => value is List
      ? value.whereType<Map<String, dynamic>>().toList(growable: false)
      : const [];

  JobFamily _jobFamily(String? value) => switch (value) {
    'engineeringEce' => JobFamily.engineeringEce,
    'healthNursing' => JobFamily.healthNursing,
    'tradesFieldService' => JobFamily.tradesFieldService,
    'productionLabour' => JobFamily.productionLabour,
    _ => JobFamily.softwareIt,
  };

  EligibilityKind _eligibilityKind(String? value) => switch (value) {
    'workRights' => EligibilityKind.workRights,
    'citizenship' => EligibilityKind.citizenship,
    'clearance' => EligibilityKind.clearance,
    'qualification' => EligibilityKind.qualification,
    'registration' => EligibilityKind.registration,
    'driverLicence' => EligibilityKind.driverLicence,
    'travel' => EligibilityKind.travel,
    'experience' => EligibilityKind.experience,
    _ => EligibilityKind.licence,
  };

  (SeniorityBand, SeniorityEvidence) _seniority(String title) {
    final text = title.toLowerCase();
    if (RegExp(r'\b(apprentice|trainee|graduate)\b').hasMatch(text)) {
      return (SeniorityBand.entry, SeniorityEvidence.title);
    }
    if (RegExp(r'\b(junior|entry[- ]level|associate)\b').hasMatch(text)) {
      return (SeniorityBand.junior, SeniorityEvidence.title);
    }
    if (RegExp(r'\b(mid|intermediate)\b').hasMatch(text)) {
      return (SeniorityBand.mid, SeniorityEvidence.title);
    }
    if (RegExp(r'\b(principal|staff|lead|head|director|manager)\b')
        .hasMatch(text)) {
      return (SeniorityBand.lead, SeniorityEvidence.title);
    }
    if (RegExp(r'\bsenior\b').hasMatch(text)) {
      return (SeniorityBand.senior, SeniorityEvidence.title);
    }
    return (SeniorityBand.notStated, SeniorityEvidence.notStated);
  }

  String? _normaliseVolume(String? value) {
    final text = value?.toLowerCase() ?? '';
    if (text.contains('low')) return 'Low';
    if (text.contains('medium')) return 'Medium';
    if (text.contains('high')) return 'High';
    return null;
  }
}

/// Combines the bundled job collection with locally saved SEEK count refreshes.
/// The UI depends on [JobRepository], not on JSON, preferences, or a database.
class SeekJobRepository implements JobRepository {
  SeekJobRepository({
    JobDatasetSource? source,
    SharedPreferencesAsync? preferences,
  }) : _source = source ?? AssetSeekJobDatasetSource(),
       _preferences = preferences ?? SharedPreferencesAsync();

  static const _refreshHistoryKey = 'opportunity_radar_seek_refresh_history_v1';

  final JobDatasetSource _source;
  final SharedPreferencesAsync _preferences;
  List<JobPosting> _currentJobs = [];
  bool _loaded = false;

  @override
  List<JobPosting> getJobs() => List<JobPosting>.unmodifiable(_currentJobs);

  @override
  Future<void> loadSavedRefreshes() async {
    if (_loaded) return;
    await _loadDataset(forceReload: false);
    await _replaySavedRefreshes();
    _loaded = true;
  }

  @override
  Future<int> reloadDataset() async {
    await _loadDataset(forceReload: true);
    await _replaySavedRefreshes();
    _loaded = true;
    return _currentJobs.length;
  }

  Future<void> _loadDataset({required bool forceReload}) async {
    _currentJobs = List<JobPosting>.of(
      await _source.loadJobs(forceReload: forceReload),
    );
  }

  Future<void> _replaySavedRefreshes() async {
    final savedImports = await _preferences.getStringList(_refreshHistoryKey);
    for (final savedImport in savedImports ?? const <String>[]) {
      try {
        _applyRefreshJson(savedImport);
      } on FormatException {
        // Ignore invalid legacy snapshots and retain the checked-in dataset.
      }
    }
  }

  @override
  Future<int> importRefreshJson(String json) async {
    await loadSavedRefreshes();
    final updated = _applyRefreshJson(json);
    if (updated == 0) {
      throw const FormatException(
        'No refreshed records matched the loaded SEEK dataset.',
      );
    }
    final savedImports =
        await _preferences.getStringList(_refreshHistoryKey) ?? <String>[];
    savedImports.add(json);
    if (savedImports.length > 30) {
      savedImports.removeRange(0, savedImports.length - 30);
    }
    await _preferences.setStringList(_refreshHistoryKey, savedImports);
    return updated;
  }

  int _applyRefreshJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic> ||
        decoded['schemaVersion'] != 1 ||
        decoded['items'] is! List) {
      throw const FormatException(
        'Expected a SEEK refresh export with schemaVersion 1 and an items list.',
      );
    }

    final defaultCheckedAt =
        DateTime.tryParse('${decoded['checkedAt']}') ?? DateTime.now();
    final jobsById = {
      for (var index = 0; index < _currentJobs.length; index++)
        _currentJobs[index].id: index,
    };
    var updated = 0;

    for (final rawItem in decoded['items'] as List<dynamic>) {
      if (rawItem is! Map<String, dynamic>) continue;
      final id = rawItem['id']?.toString();
      final index = id == null ? null : jobsById[id];
      if (index == null || rawItem['error'] != null) continue;

      final job = _currentJobs[index];
      final checkedAt =
          DateTime.tryParse('${rawItem['checkedAt']}') ?? defaultCheckedAt;
      if (checkedAt.isBefore(job.competition.checkedAt)) continue;
      final countValue = rawItem['count'] ?? rawItem['applicantCount'];
      final count = countValue is num ? countValue.toInt() : null;
      final volume = _normaliseVolume(rawItem['volumeLabel']?.toString());
      final snapshot = CompetitionSnapshot(
        reportedCount: count != null && count >= 0 ? count : null,
        volumeLabel: volume,
        checkedAt: checkedAt,
        source: 'SEEK browser refresh script',
        scopeNote: 'Count copied from SEEK listing data at refresh time. Exact counting rules are not publicly documented.',
      );

      final history = List<CompetitionSnapshot>.of(job.competitionHistory);
      if (history.isNotEmpty &&
          history.last.checkedAt.isAtSameMomentAs(snapshot.checkedAt)) {
        history[history.length - 1] = snapshot;
      } else {
        history.add(snapshot);
      }
      if (history.length > 12) history.removeRange(0, history.length - 12);

      final postedAge = rawItem['postedAge']?.toString();
      final postedAt = postedAge == null
          ? job.postedAt
          : inferPostedAt(postedAge, checkedAt);
      _currentJobs[index] = job.copyWith(
        competition: snapshot,
        competitionHistory: history,
        postedAge: postedAge,
        postedAt: postedAt,
        clearPostedAgeNote: postedAge != null,
        isActive: rawItem['active'] is bool
            ? rawItem['active'] as bool
            : job.isActive,
      );
      updated++;
    }
    return updated;
  }

  String? _normaliseVolume(String? value) {
    final text = value?.toLowerCase() ?? '';
    if (text.contains('low')) return 'Low';
    if (text.contains('medium')) return 'Medium';
    if (text.contains('high')) return 'High';
    return null;
  }
}
