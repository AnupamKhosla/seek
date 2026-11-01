enum JobFamily {
  softwareIt,
  engineeringEce,
  healthNursing,
  tradesFieldService,
  productionLabour,
}

enum JobRegion { australiaWide, act, nsw, nt, qld, sa, tas, vic, wa, unknown }

extension JobRegionLabel on JobRegion {
  String get label => switch (this) {
    JobRegion.australiaWide => 'Australia wide',
    JobRegion.act => 'ACT',
    JobRegion.nsw => 'NSW',
    JobRegion.nt => 'NT',
    JobRegion.qld => 'Queensland',
    JobRegion.sa => 'South Australia',
    JobRegion.tas => 'Tasmania',
    JobRegion.vic => 'Victoria',
    JobRegion.wa => 'Western Australia',
    JobRegion.unknown => 'Region not stated',
  };
}

JobRegion inferJobRegion(String location) {
  final text = location.toLowerCase();
  if (text.contains('australia-wide') || text.contains('nationwide')) {
    return JobRegion.australiaWide;
  }
  if (RegExp(r'\bact\b|canberra').hasMatch(text)) return JobRegion.act;
  if (RegExp(
    r'\bnsw\b|new south wales|sydney|newcastle|wollongong|port macquarie',
  ).hasMatch(text)) {
    return JobRegion.nsw;
  }
  if (RegExp(r'\bnt\b|northern territory|darwin').hasMatch(text)) {
    return JobRegion.nt;
  }
  if (RegExp(r'\bqld\b|queensland|brisbane|gold coast|toowoomba|beaud')
      .hasMatch(text)) {
    return JobRegion.qld;
  }
  if (RegExp(r'\bsa\b|south australia|adelaide').hasMatch(text)) {
    return JobRegion.sa;
  }
  if (RegExp(r'\btas\b|tasmania|launceston|hobart').hasMatch(text)) {
    return JobRegion.tas;
  }
  if (RegExp(r'\bvic\b|victoria|melbourne|ballarat').hasMatch(text)) {
    return JobRegion.vic;
  }
  if (RegExp(r'\bwa\b|western australia|perth').hasMatch(text)) {
    return JobRegion.wa;
  }
  return JobRegion.unknown;
}

extension JobFamilyLabel on JobFamily {
  String get label {
    switch (this) {
      case JobFamily.softwareIt:
        return 'Software & IT';
      case JobFamily.engineeringEce:
        return 'Engineering & ECE';
      case JobFamily.healthNursing:
        return 'Health & Nursing';
      case JobFamily.tradesFieldService:
        return 'Trades & Field Service';
      case JobFamily.productionLabour:
        return 'Production & Labour';
    }
  }
}

enum SeniorityBand { entry, junior, mid, senior, lead, notStated }

extension SeniorityBandLabel on SeniorityBand {
  String get label {
    switch (this) {
      case SeniorityBand.entry:
        return 'Entry / Apprentice';
      case SeniorityBand.junior:
        return 'Junior';
      case SeniorityBand.mid:
        return 'Mid';
      case SeniorityBand.senior:
        return 'Senior';
      case SeniorityBand.lead:
        return 'Lead';
      case SeniorityBand.notStated:
        return 'Not stated';
    }
  }
}

enum SeniorityEvidence { title, description, notStated }

enum EligibilityKind {
  workRights,
  citizenship,
  licence,
  registration,
  clearance,
  qualification,
  experience,
  driverLicence,
  travel,
}

extension EligibilityKindLabel on EligibilityKind {
  String get label {
    switch (this) {
      case EligibilityKind.workRights:
        return 'Work rights';
      case EligibilityKind.citizenship:
        return 'Citizenship';
      case EligibilityKind.licence:
        return 'Licence';
      case EligibilityKind.registration:
        return 'Registration';
      case EligibilityKind.clearance:
        return 'Clearance';
      case EligibilityKind.qualification:
        return 'Qualification';
      case EligibilityKind.experience:
        return 'Experience';
      case EligibilityKind.driverLicence:
        return 'Driver licence';
      case EligibilityKind.travel:
        return 'Travel';
    }
  }
}

enum RequirementStatus { required, eligibleToObtain, preferred, verify }

extension RequirementStatusLabel on RequirementStatus {
  String get label {
    switch (this) {
      case RequirementStatus.required:
        return 'Required';
      case RequirementStatus.eligibleToObtain:
        return 'Can obtain';
      case RequirementStatus.preferred:
        return 'Preferred';
      case RequirementStatus.verify:
        return 'Check advert';
    }
  }
}

class EligibilityRequirement {
  const EligibilityRequirement({
    required this.kind,
    required this.status,
    required this.label,
    required this.evidence,
  });

  final EligibilityKind kind;
  final RequirementStatus status;
  final String label;
  final String evidence;
}

class CompetitionSnapshot {
  const CompetitionSnapshot({
    required this.checkedAt,
    required this.source,
    required this.scopeNote,
    this.reportedCount,
    this.volumeLabel,
  });

  /// The value returned by SEEK's page response. Null means unreported, not 0.
  final int? reportedCount;
  final String? volumeLabel;
  final DateTime checkedAt;
  final String source;
  final String scopeNote;
}

class JobPosting {
  JobPosting({
    required this.id,
    required this.title,
    required this.employer,
    required this.location,
    required this.family,
    required this.specialisation,
    required this.seniority,
    required this.seniorityEvidence,
    required this.postedAge,
    required this.competition,
    required this.seekUrl,
    required this.skills,
    required this.requirements,
    this.backgroundTags = const <String>[],
    this.payNote,
    this.externalApply = false,
    List<CompetitionSnapshot>? competitionHistory,
    DateTime? postedAt,
    this.postedAgeNote,
    JobRegion? region,
    this.isActive,
  }) : postedAt = postedAt ?? inferPostedAt(postedAge, competition.checkedAt),
       region = region ?? inferJobRegion(location),
       competitionHistory = List<CompetitionSnapshot>.unmodifiable(
         competitionHistory ?? <CompetitionSnapshot>[competition],
       );

  final String id;
  final String title;
  final String employer;
  final String location;
  final JobFamily family;
  final String specialisation;
  final SeniorityBand seniority;
  final SeniorityEvidence seniorityEvidence;
  final String postedAge;
  final DateTime postedAt;
  final String? postedAgeNote;
  final JobRegion region;

  /// True/false only after a SEEK page refresh; null means status is unverified.
  final bool? isActive;
  final CompetitionSnapshot competition;
  final List<CompetitionSnapshot> competitionHistory;
  final String seekUrl;
  final List<String> skills;
  final List<EligibilityRequirement> requirements;

  /// Candidate backgrounds that may be relevant to this role, not hard gates.
  final List<String> backgroundTags;
  final String? payNote;
  final bool externalApply;

  double? estimatedApplicantsPerDayAt(DateTime now) {
    final count = competition.reportedCount;
    if (count == null) return null;

    final snapshots =
        competitionHistory
            .where((snapshot) => snapshot.reportedCount != null)
            .toList()
          ..sort((a, b) => a.checkedAt.compareTo(b.checkedAt));
    if (snapshots.length >= 2) {
      final latest = snapshots.last;
      final previous = snapshots[snapshots.length - 2];
      final elapsedDays =
          latest.checkedAt.difference(previous.checkedAt).inMinutes / 1440;
      final increase = latest.reportedCount! - previous.reportedCount!;
      if (elapsedDays >= 0.25 && increase >= 0) return increase / elapsedDays;
    }

    if (postedAgeNote != null) return null;

    // A stored count only describes the listing at the time it was checked.
    // Dividing by today's age would make stale snapshots look less competitive.
    final ageDays = competition.checkedAt.difference(postedAt).inMinutes / 1440;
    return count / (ageDays < 0.25 ? 0.25 : ageDays);
  }

  String activitySummaryAt(DateTime now) {
    final count = competition.reportedCount;
    if (count == null) return 'Applicant count not shown';
    if (postedAgeNote != null && competitionHistory.length < 2) {
      return 'Posting age needs verification · check SEEK before ranking';
    }

    final age = competition.checkedAt.isAfter(postedAt)
        ? competition.checkedAt.difference(postedAt)
        : Duration.zero;
    final snapshots =
        competitionHistory
            .where((snapshot) => snapshot.reportedCount != null)
            .toList()
          ..sort((a, b) => a.checkedAt.compareTo(b.checkedAt));
    if (snapshots.length >= 2) {
      final latest = snapshots.last;
      final previous = snapshots[snapshots.length - 2];
      final delta = latest.reportedCount! - previous.reportedCount!;
      final window = latest.checkedAt.difference(previous.checkedAt);
      if (window >= const Duration(hours: 6)) {
        final windowLabel = formatPostedAge(window);
        if (delta > 0) {
          final pace = (delta / (window.inMinutes / 1440)).toStringAsFixed(1);
          final ageContext = age >= const Duration(days: 14) && count <= 20
              ? ' · still low after ${formatPostedAge(age)}'
              : '';
          return '+$delta since the last check · about $pace per day$ageContext';
        }
        if (delta == 0 && window >= const Duration(hours: 18)) {
          if (age >= const Duration(days: 14) && count <= 20) {
            return 'No increase in $windowLabel · only $count after ${formatPostedAge(age)}; verify the ad is open';
          }
          return 'No count change in $windowLabel · verify the ad is active';
        }
        if (delta < 0) return 'Count decreased · the source may have reset it';
      }
    }

    if (age < const Duration(days: 1)) {
      return 'Fresh listing · the count may rise quickly';
    }

    if (age >= const Duration(days: 14) && count <= 20) {
      return 'Only $count reported after ${formatPostedAge(age)} · confirm it is still open';
    }

    final pace = estimatedApplicantsPerDayAt(now);
    if (pace == null) return 'Applicant activity unavailable';
    if (pace <= 1) {
      return 'Quiet at last check · about ${pace.toStringAsFixed(1)} per day';
    }
    return 'About ${pace.toStringAsFixed(1)} reported applicants per day';
  }

  JobPosting copyWith({
    CompetitionSnapshot? competition,
    List<CompetitionSnapshot>? competitionHistory,
    DateTime? postedAt,
    String? postedAge,
    String? postedAgeNote,
    bool clearPostedAgeNote = false,
    bool? isActive,
    bool clearActiveStatus = false,
  }) {
    return JobPosting(
      id: id,
      title: title,
      employer: employer,
      location: location,
      region: region,
      family: family,
      specialisation: specialisation,
      seniority: seniority,
      seniorityEvidence: seniorityEvidence,
      postedAge: postedAge ?? this.postedAge,
      postedAt: postedAt ?? this.postedAt,
      postedAgeNote: clearPostedAgeNote
          ? null
          : postedAgeNote ?? this.postedAgeNote,
      competition: competition ?? this.competition,
      competitionHistory: competitionHistory ?? this.competitionHistory,
      seekUrl: seekUrl,
      skills: skills,
      requirements: requirements,
      backgroundTags: backgroundTags,
      payNote: payNote,
      externalApply: externalApply,
      isActive: clearActiveStatus ? null : isActive ?? this.isActive,
    );
  }
}

DateTime inferPostedAt(String label, DateTime checkedAt) {
  final value = RegExp(
    r'(\d+)\s*(minutes?|mins?|m|hours?|hrs?|h|days?|d|weeks?|wks?|w)\s*ago',
    caseSensitive: false,
  ).firstMatch(label);
  if (value == null) return checkedAt;
  final amount = int.parse(value.group(1)!);
  final unit = value.group(2)!.toLowerCase();
  final duration = switch (unit) {
    'm' ||
    'min' ||
    'mins' ||
    'minute' ||
    'minutes' => Duration(minutes: amount),
    'h' || 'hr' || 'hrs' || 'hour' || 'hours' => Duration(hours: amount),
    'd' || 'day' || 'days' => Duration(days: amount),
    _ => Duration(days: amount * 7),
  };
  return checkedAt.subtract(duration);
}

String formatPostedAge(Duration age) {
  if (age.inDays >= 7) {
    final weeks = age.inDays ~/ 7;
    return '$weeks ${weeks == 1 ? 'week' : 'weeks'}';
  }
  if (age.inDays >= 1) {
    return '${age.inDays} ${age.inDays == 1 ? 'day' : 'days'}';
  }
  if (age.inHours >= 1) {
    return '${age.inHours} ${age.inHours == 1 ? 'hour' : 'hours'}';
  }
  return '${age.inMinutes.clamp(1, 59)} minutes';
}

abstract interface class JobRepository {
  List<JobPosting> getJobs();
  Future<void> loadSavedRefreshes();
  Future<int> reloadDataset();
  Future<int> importRefreshJson(String json);
}

/// An aggregate market snapshot for one normalised skill and market segment.
///
/// This is intentionally separate from [CompetitionSnapshot], which describes
/// one listing's reported count. Do not populate this from a hand-picked set of
/// adverts: the source must define the job and applicant populations.
class SkillMarketSnapshot {
  const SkillMarketSnapshot({
    required this.skill,
    required this.location,
    required this.periodLabel,
    required this.jobCount,
    required this.applicantCount,
    required this.source,
    required this.checkedAt,
    required this.scopeNote,
  });

  final String skill;
  final String location;
  final String periodLabel;
  final int jobCount;
  final int applicantCount;
  final String source;
  final DateTime checkedAt;
  final String scopeNote;

  /// Jobs per applicant for the same skill, location, period and source.
  /// A larger value means more jobs per reported applicant in that dataset.
  double? get jobsPerApplicant =>
      applicantCount > 0 ? jobCount / applicantCount : null;
}
