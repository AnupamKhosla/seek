import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/job_posting.dart';

class SampleJobRepository implements JobRepository {
  static const _refreshHistoryKey = 'opportunity_radar_seek_refresh_history_v1';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  final List<JobPosting> _currentJobs = List<JobPosting>.of(_seededJobs);
  bool _savedRefreshesLoaded = false;

  static final DateTime _checkedAt = DateTime(2026, 10, 31);

  static CompetitionSnapshot _seekCount(int? count, String? label) {
    return CompetitionSnapshot(
      reportedCount: count,
      volumeLabel: label,
      checkedAt: _checkedAt,
      source: 'SEEK listing response',
      scopeNote: 'Per-listing count field; exact counting rules are not publicly documented.',
    );
  }

  static const _citizenship = EligibilityRequirement(
    kind: EligibilityKind.citizenship,
    status: RequirementStatus.required,
    label: 'Australian citizenship',
    evidence: 'The advert says Australian citizenship is required.',
  );

  static const _baselineClearance = EligibilityRequirement(
    kind: EligibilityKind.clearance,
    status: RequirementStatus.eligibleToObtain,
    label: 'Baseline clearance',
    evidence: 'The advert asks for the ability to obtain Baseline clearance.',
  );

  static const _nurseRegistration = EligibilityRequirement(
    kind: EligibilityKind.registration,
    status: RequirementStatus.required,
    label: 'Nursing registration',
    evidence: 'Australian nursing practice requires registration with the relevant National Board.',
  );

  static final List<JobPosting> _jobs = <JobPosting>[
    JobPosting(
      id: 'seek-95598420',
      title: 'Senior Mobile Engineer – React Native',
      employer: 'CBUS Super',
      location: 'Melbourne VIC · Hybrid',
      family: JobFamily.softwareIt,
      specialisation: 'Mobile · React Native',
      seniority: SeniorityBand.senior,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '1 day ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95598420',
      skills: ['React Native', 'TypeScript', 'JavaScript'],
      requirements: [],
      backgroundTags: ['Software engineering', 'ECE'],
    ),
    JobPosting(
      id: 'seek-95519040',
      title: 'Senior Drupal Developer',
      employer: 'Talent · Federal Government client',
      location: 'Melbourne VIC · Hybrid',
      family: JobFamily.softwareIt,
      specialisation: 'Web · Drupal / PHP',
      seniority: SeniorityBand.senior,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '4 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95519040',
      skills: ['Drupal', 'PHP', 'CMS'],
      requirements: [_citizenship, _baselineClearance],
      backgroundTags: ['Software engineering'],
      externalApply: false,
    ),
    JobPosting(
      id: 'seek-95591605',
      title: 'Full Stack Developer',
      employer: 'Ready Media',
      location: 'Port Melbourne VIC',
      family: JobFamily.softwareIt,
      specialisation: 'Web · Laravel / PHP',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '1 day ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95591605',
      skills: ['Laravel', 'PHP', 'React', 'MySQL'],
      requirements: [],
      backgroundTags: ['Software engineering'],
    ),
    JobPosting(
      id: 'seek-95608600',
      title: 'Hardware Engineer',
      employer: 'MTData',
      location: 'Mulgrave VIC',
      family: JobFamily.engineeringEce,
      specialisation: 'Hardware · Embedded systems',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '22 hours ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95608600',
      skills: [
        'PCB design',
        'Microcontroller firmware',
        'Embedded Linux',
        'Testing',
      ],
      requirements: [],
      backgroundTags: ['ECE', 'Embedded software'],
    ),
    JobPosting(
      id: 'seek-95509820',
      title: 'Embedded Software Engineer',
      employer: 'On Q Recruitment · medical technology',
      location: 'Melbourne VIC',
      family: JobFamily.engineeringEce,
      specialisation: 'Firmware · Medical devices',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.description,
      postedAge: '4 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95509820',
      skills: ['C/C++', 'ARM', 'RTOS', 'Embedded Linux'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.experience,
          status: RequirementStatus.required,
          label: 'Commercial embedded experience',
          evidence: 'The advert asks for strong commercial experience.',
        ),
      ],
      backgroundTags: ['ECE', 'Software engineering'],
    ),
    JobPosting(
      id: 'seek-95454731',
      title: 'Embedded Software Engineer',
      employer: 'Allume Energy',
      location: 'Abbotsford VIC · Hybrid',
      family: JobFamily.engineeringEce,
      specialisation: 'Embedded · Clean energy',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '8 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95454731',
      skills: ['Embedded software', 'Energy technology'],
      requirements: [],
      backgroundTags: ['ECE', 'Embedded software'],
      payNote: '\$110k–\$120k + super',
    ),
    JobPosting(
      id: 'seek-95562500',
      title: 'Electrical Engineer',
      employer: 'Private advertiser',
      location: 'Port Melbourne VIC',
      family: JobFamily.engineeringEce,
      specialisation: 'Electrical · Manufacturing',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '2 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95562500',
      skills: ['Electrical engineering', 'Manufacturing'],
      requirements: [],
      backgroundTags: ['ECE'],
    ),
    JobPosting(
      id: 'seek-95204358',
      title: 'Power Electronics Engineer',
      employer: 'Private advertiser',
      location: 'Burwood VIC',
      family: JobFamily.engineeringEce,
      specialisation: 'Power electronics · R&D',
      seniority: SeniorityBand.mid,
      seniorityEvidence: SeniorityEvidence.description,
      postedAge: '19 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95204358',
      skills: ['Circuit design', 'Schematic capture', 'PCB layout'],
      requirements: [],
      backgroundTags: ['ECE'],
    ),
    JobPosting(
      id: 'seek-95404124',
      title: 'Senior Robotics/Automation Engineer – Technical Lead',
      employer: 'Arlec Australia',
      location: 'Scoresby VIC',
      family: JobFamily.engineeringEce,
      specialisation: 'Robotics · Automation',
      seniority: SeniorityBand.lead,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '10 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95404124',
      skills: ['Robotics', 'Automation', 'Systems integration'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.experience,
          status: RequirementStatus.required,
          label: 'Senior robotics/automation experience',
          evidence: 'The advert title specifies a senior technical lead.',
        ),
      ],
      backgroundTags: ['ECE', 'Automation'],
    ),
    JobPosting(
      id: 'seek-95450737',
      title: 'Registered Nurse Immuniser – 2027 Season',
      employer: 'Australian Vaccine Services',
      location: 'Melbourne metro and regional VIC',
      family: JobFamily.healthNursing,
      specialisation: 'Nursing · Immunisation',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '8 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95450737',
      skills: ['Registered nursing', 'Immunisation'],
      requirements: [_nurseRegistration],
      externalApply: false,
    ),
    JobPosting(
      id: 'seek-95422397',
      title: 'Registered Nurse – Aged Care (Graduate)',
      employer: 'Knightingale',
      location: 'Kew VIC',
      family: JobFamily.healthNursing,
      specialisation: 'Nursing · Aged care',
      seniority: SeniorityBand.entry,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '9 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95422397',
      skills: ['Registered nursing', 'Aged care'],
      requirements: [_nurseRegistration],
    ),
    JobPosting(
      id: 'seek-95603529',
      title: 'Security Technician – Electronic Security',
      employer: 'Fortis Security',
      location: 'Mount Waverley VIC',
      family: JobFamily.tradesFieldService,
      specialisation: 'CCTV · Access control',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.description,
      postedAge: '1 day ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95603529',
      skills: ['CCTV', 'Access control', 'Fault finding'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.licence,
          status: RequirementStatus.eligibleToObtain,
          label: 'Victorian security equipment installer licence',
          evidence: 'The advert asks for a current licence or eligibility to obtain one.',
        ),
        const EligibilityRequirement(
          kind: EligibilityKind.driverLicence,
          status: RequirementStatus.required,
          label: 'Australian driver licence',
          evidence: 'The advert lists a current driver licence.',
        ),
        const EligibilityRequirement(
          kind: EligibilityKind.experience,
          status: RequirementStatus.required,
          label: 'Installation/service experience',
          evidence:
              'The advert asks for proven electronic security experience.',
        ),
      ],
      backgroundTags: ['ECE', 'IT support'],
    ),
    JobPosting(
      id: 'seek-95260809',
      title: 'Trainee Electronic Security Technician – IT Background',
      employer: 'Fortis Security',
      location: 'Mount Waverley VIC',
      family: JobFamily.tradesFieldService,
      specialisation: 'Electronic security · Trainee',
      seniority: SeniorityBand.entry,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '17 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95260809',
      skills: ['IT fundamentals', 'Security systems', 'Training provided'],
      requirements: [],
      backgroundTags: ['IT', 'ECE'],
    ),
    JobPosting(
      id: 'seek-95305671',
      title: 'Field Service Engineer',
      employer: 'Stryker',
      location: 'Melbourne VIC · Travel',
      family: JobFamily.tradesFieldService,
      specialisation: 'Medical equipment · Field service',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '15 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95305671',
      skills: ['Troubleshooting', 'Medical equipment', 'Customer service'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.driverLicence,
          status: RequirementStatus.required,
          label: 'Current driver licence',
          evidence: 'The advert lists a current driver licence.',
        ),
        const EligibilityRequirement(
          kind: EligibilityKind.travel,
          status: RequirementStatus.required,
          label: 'Travel within Victoria',
          evidence: 'The advert asks for state travel at short notice.',
        ),
      ],
      backgroundTags: ['ECE', 'Field service'],
      externalApply: true,
    ),
    JobPosting(
      id: 'seek-95616702',
      title: 'Construction Labourers, Trade Assistants & Spotters',
      employer: 'Relay Labour Hire',
      location: 'Melbourne VIC',
      family: JobFamily.productionLabour,
      specialisation: 'Construction · Labour / trade assistant',
      seniority: SeniorityBand.entry,
      seniorityEvidence: SeniorityEvidence.description,
      postedAge: '1 hour ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95616702',
      skills: ['General labour', 'Trade assistance', 'Spotting'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.workRights,
          status: RequirementStatus.required,
          label: 'Full Australian work rights',
          evidence:
              'The advert asks applicants to have full Australian work rights.',
        ),
        const EligibilityRequirement(
          kind: EligibilityKind.qualification,
          status: RequirementStatus.preferred,
          label: 'Construction White Card',
          evidence: 'Tickets and licences are described as highly regarded.',
        ),
      ],
      payNote: '\$37–\$40 per hour',
    ),
    JobPosting(
      id: 'seek-95056001',
      title: 'Graduate/Junior Controls Engineer',
      employer: 'CellTec',
      location: 'Truganina VIC',
      family: JobFamily.engineeringEce,
      specialisation: 'Controls · PLC / robotics',
      seniority: SeniorityBand.junior,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '26 days ago',
      competition: _placeholder,
      seekUrl: 'https://au.seek.com/job/95056001',
      skills: ['Siemens PLC', 'Safety systems', 'Robotics'],
      requirements: [],
      backgroundTags: ['ECE', 'Automation'],
      payNote: '\$75k–\$90k',
    ),
    ..._nationalListings(),
  ];

  static final List<JobPosting> _seededJobs = _jobs
      .map((job) {
        final snapshot = _signalFor(job.id);
        return JobPosting(
          id: job.id,
          title: job.title,
          employer: job.employer,
          location: job.location,
          region: job.region,
          family: job.family,
          specialisation: job.specialisation,
          seniority: job.seniority,
          seniorityEvidence: job.seniorityEvidence,
          postedAge: job.postedAge,
          postedAgeNote: job.postedAgeNote,
          postedAt: job.postedAt,
          competition: snapshot,
          competitionHistory: [snapshot],
          seekUrl: job.seekUrl,
          skills: job.skills,
          requirements: job.requirements,
          backgroundTags: job.backgroundTags,
          payNote: job.payNote,
          externalApply: job.externalApply,
          isActive: job.isActive,
        );
      })
      .toList(growable: false);

  static List<JobPosting> _nationalListings() => [
    _national(
      id: '95397618',
      title: 'Software Engineer – Mobile App Developer',
      employer: 'Gallagher',
      location: 'Surrey Hills VIC',
      family: JobFamily.softwareIt,
      specialisation: 'Mobile · React Native',
      seniority: SeniorityBand.junior,
      seniorityEvidence: SeniorityEvidence.description,
      postedAge: '10 days ago',
      postedAgeNote: 'Search showed 19 hours; detail page showed 10 days.',
      skills: ['React Native', 'Mobile development'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.workRights,
          status: RequirementStatus.required,
          label: 'Full Australian work rights',
          evidence: 'The advert asks for full Australian work rights.',
        ),
      ],
      backgrounds: ['Software engineering', 'ECE'],
    ),
    _national(
      id: '94693368',
      title: 'Embedded Software Developer',
      employer: 'Secure Bits',
      location: 'Symonston ACT · Relocation required',
      family: JobFamily.engineeringEce,
      specialisation: 'Embedded · Secure systems',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '24 days ago',
      skills: ['Rust', 'C/C++', 'Python', 'Embedded software'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.citizenship,
          status: RequirementStatus.required,
          label: 'Australian citizenship',
          evidence: 'The advert says Australian citizenship is mandatory.',
        ),
        const EligibilityRequirement(
          kind: EligibilityKind.travel,
          status: RequirementStatus.required,
          label: 'Relocate to Canberra',
          evidence: 'The advert requires relocation to Canberra.',
        ),
      ],
      backgrounds: ['ECE', 'Embedded software'],
    ),
    _national(
      id: '95379405',
      title: 'Controls & Applications Engineer',
      employer: 'Engineering Networks',
      location: 'Brisbane QLD',
      family: JobFamily.engineeringEce,
      specialisation: 'Controls · BESS / PLC',
      seniority: SeniorityBand.mid,
      seniorityEvidence: SeniorityEvidence.description,
      postedAge: '10 days ago',
      skills: ['BESS', 'PLC', 'Python', 'C++'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.workRights,
          status: RequirementStatus.required,
          label: 'Full Australian work rights',
          evidence: 'The advert asks for full Australian work rights.',
        ),
      ],
      backgrounds: ['ECE', 'Automation'],
    ),
    _national(
      id: '95350551',
      title: 'Graduate BMS Engineer',
      employer: 'Oztech',
      location: 'Melbourne VIC',
      family: JobFamily.engineeringEce,
      specialisation: 'Building management systems',
      seniority: SeniorityBand.entry,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '5 days ago',
      skills: ['BMS', 'Controls', 'Building automation'],
      backgrounds: ['ECE', 'Automation'],
    ),
    _national(
      id: '95457742',
      title: 'Electrical & Controls Engineer',
      employer: 'Bush’s Proteins',
      location: 'Beaudesert QLD · Gold Coast region',
      family: JobFamily.engineeringEce,
      specialisation: 'Electrical · Food manufacturing',
      seniority: SeniorityBand.mid,
      seniorityEvidence: SeniorityEvidence.description,
      postedAge: '1 day ago',
      skills: ['PLC', 'SCADA', 'Instrumentation', 'Manufacturing'],
      backgrounds: ['ECE', 'Automation'],
    ),
    _national(
      id: '95511393',
      title: 'Senior Security Technician',
      employer: 'Ktronics',
      location: 'Brookvale NSW · Sydney',
      family: JobFamily.tradesFieldService,
      specialisation: 'Electronic security · Senior',
      seniority: SeniorityBand.senior,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '4 days ago',
      skills: ['Electronic security', 'Installation', 'Service'],
      backgrounds: ['ECE', 'Field service'],
    ),
    _national(
      id: '95471797',
      title: 'Electronic Security Technician',
      employer: 'PMT Security Systems',
      location: 'Perth WA',
      family: JobFamily.tradesFieldService,
      specialisation: 'Electronic security',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '5 days ago',
      skills: ['Security systems', 'Installation', 'Service'],
      backgrounds: ['ECE', 'Field service'],
    ),
    _national(
      id: '95496433',
      title: 'Electronic Security Technician Specialist',
      employer: 'Centec',
      location: 'Flemington VIC · Melbourne',
      family: JobFamily.tradesFieldService,
      specialisation: 'Electronic security',
      seniority: SeniorityBand.senior,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '2 days ago',
      skills: ['Security systems', 'CCTV', 'Access control'],
      backgrounds: ['ECE', 'Field service'],
    ),
    _national(
      id: '95508444',
      title: 'Registered Nurse',
      employer: 'Mercy Health',
      location: 'Ballarat East VIC',
      family: JobFamily.healthNursing,
      specialisation: 'Nursing · General',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '4 days ago',
      skills: ['Registered nursing', 'Patient care'],
      requirements: [_nurseRegistration],
    ),
    _national(
      id: '95508586',
      title: 'Registered Nurse',
      employer: 'Department of Health Tasmania',
      location: 'Launceston TAS',
      family: JobFamily.healthNursing,
      specialisation: 'Nursing · Public health',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '3 days ago',
      skills: ['Registered nursing', 'Patient care'],
      requirements: [_nurseRegistration],
    ),
    _national(
      id: '95571878',
      title: 'Registered Nurse',
      employer: 'Mosman Park Family Practice',
      location: 'Perth WA',
      family: JobFamily.healthNursing,
      specialisation: 'Nursing · General practice',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '2 days ago',
      skills: ['Registered nursing', 'General practice'],
      requirements: [_nurseRegistration],
    ),
    _national(
      id: '95599438',
      title: 'Registered Nurse',
      employer: 'Uniting NSW & ACT',
      location: 'Port Macquarie NSW',
      family: JobFamily.healthNursing,
      specialisation: 'Nursing · Aged care',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '1 day ago',
      skills: ['Registered nursing', 'Aged care'],
      requirements: [_nurseRegistration],
    ),
    _national(
      id: '95598719',
      title: 'Civil Labourers / Pipelayers',
      employer: 'EOC Group',
      location: 'Adelaide SA',
      family: JobFamily.productionLabour,
      specialisation: 'Civil construction · Labour',
      seniority: SeniorityBand.entry,
      seniorityEvidence: SeniorityEvidence.description,
      postedAge: '18 hours ago',
      skills: ['Civil labour', 'Pipe laying'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.qualification,
          status: RequirementStatus.required,
          label: 'White Card',
          evidence: 'The advert lists a White Card requirement.',
        ),
        const EligibilityRequirement(
          kind: EligibilityKind.driverLicence,
          status: RequirementStatus.required,
          label: 'Driver licence and transport',
          evidence:
              'The advert asks for a driver licence and reliable transport.',
        ),
        const EligibilityRequirement(
          kind: EligibilityKind.experience,
          status: RequirementStatus.required,
          label: 'Civil construction experience',
          evidence: 'The advert asks for relevant prior experience.',
        ),
      ],
    ),
    _national(
      id: '95482667',
      title: 'Civil Workers',
      employer: 'Dalys Constructions',
      location: 'Laverton North VIC · Melbourne',
      family: JobFamily.productionLabour,
      specialisation: 'Civil construction · Labour',
      seniority: SeniorityBand.entry,
      seniorityEvidence: SeniorityEvidence.description,
      postedAge: '4 days ago',
      skills: ['Civil labour', 'Plant operation'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.qualification,
          status: RequirementStatus.required,
          label: 'White Card',
          evidence: 'The advert lists a White Card requirement.',
        ),
      ],
    ),
    _national(
      id: '95570073',
      title: 'Civil Labourer / NDD Operator',
      employer: 'Precision Hydro Excavations',
      location: 'Tullamarine VIC · Melbourne',
      family: JobFamily.productionLabour,
      specialisation: 'Civil · Non-destructive digging',
      seniority: SeniorityBand.notStated,
      seniorityEvidence: SeniorityEvidence.notStated,
      postedAge: '1 day ago',
      skills: ['Civil labour', 'NDD operation'],
      backgrounds: ['Field service'],
    ),
    _national(
      id: '95472123',
      title: '1st/2nd Year Electrical Apprentice',
      employer: 'Full Scope Electrical',
      location: 'Minchinbury NSW · Sydney',
      family: JobFamily.tradesFieldService,
      specialisation: 'Electrical · Apprenticeship',
      seniority: SeniorityBand.entry,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '2 days ago',
      skills: ['Electrical', 'Apprenticeship'],
      backgrounds: ['ECE'],
    ),
    _national(
      id: '95409818',
      title: 'Apprentice Electrician',
      employer: 'Precision Industrial Electrical',
      location: 'Toowoomba QLD',
      family: JobFamily.tradesFieldService,
      specialisation: 'Electrical · Apprenticeship',
      seniority: SeniorityBand.entry,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '4 days ago',
      skills: ['Electrical', 'Industrial systems'],
      backgrounds: ['ECE'],
    ),
    _national(
      id: '95282600',
      title: 'Electrical Apprentice',
      employer: 'Progress Rail',
      location: 'Redbank QLD · Brisbane region',
      family: JobFamily.tradesFieldService,
      specialisation: 'Electrical · Apprenticeship',
      seniority: SeniorityBand.entry,
      seniorityEvidence: SeniorityEvidence.title,
      postedAge: '10 days ago',
      skills: ['Electrical', 'Rail systems'],
      backgrounds: ['ECE'],
    ),
    _national(
      id: '95219688',
      title: 'Control Systems Engineer',
      employer: 'IRIS Integration',
      location: 'Virginia QLD · Brisbane',
      family: JobFamily.engineeringEce,
      specialisation: 'Controls · PLC / SCADA',
      seniority: SeniorityBand.mid,
      seniorityEvidence: SeniorityEvidence.description,
      postedAge: '11 days ago',
      skills: ['PLC', 'SCADA', 'Automation'],
      requirements: [
        const EligibilityRequirement(
          kind: EligibilityKind.travel,
          status: RequirementStatus.required,
          label: 'Travel across Australia',
          evidence: 'The advert mentions travel across Australia.',
        ),
      ],
      backgrounds: ['ECE', 'Automation'],
    ),
  ];

  static JobPosting _national({
    required String id,
    required String title,
    required String employer,
    required String location,
    required JobFamily family,
    required String specialisation,
    required SeniorityBand seniority,
    required SeniorityEvidence seniorityEvidence,
    required String postedAge,
    String? postedAgeNote = 'Search result age; check the detail page.',
    required List<String> skills,
    List<EligibilityRequirement> requirements = const [],
    List<String> backgrounds = const [],
  }) {
    return JobPosting(
      id: 'seek-$id',
      title: title,
      employer: employer,
      location: location,
      family: family,
      specialisation: specialisation,
      seniority: seniority,
      seniorityEvidence: seniorityEvidence,
      postedAge: postedAge,
      postedAgeNote: postedAgeNote,
      competition: _seekCount(null, null),
      seekUrl: 'https://au.seek.com/job/$id',
      skills: skills,
      requirements: requirements,
      backgroundTags: backgrounds,
    );
  }

  static CompetitionSnapshot get _placeholder => _seekCount(null, null);

  static CompetitionSnapshot _signalFor(String id) {
    const signals = <String, (int?, String?)>{
      'seek-95598420': (11, 'Low'),
      'seek-95519040': (7, 'Low'),
      'seek-95591605': (91, 'Medium'),
      'seek-95608600': (13, 'Low'),
      'seek-95509820': (60, 'Medium'),
      'seek-95454731': (112, 'Medium'),
      'seek-95562500': (51, 'Medium'),
      'seek-95204358': (44, 'Medium'),
      'seek-95404124': (48, 'Medium'),
      'seek-95450737': (80, 'Medium'),
      'seek-95422397': (281, 'High'),
      'seek-95603529': (2, 'Low'),
      'seek-95260809': (985, 'High'),
      'seek-95616702': (1, 'Low'),
      'seek-95056001': (990, 'High'),
      'seek-95305671': (null, null),
    };
    final signal = signals[id] ?? (null, null);
    return _seekCount(signal.$1, signal.$2);
  }

  @override
  List<JobPosting> getJobs() => List<JobPosting>.unmodifiable(_currentJobs);

  @override
  Future<void> loadSavedRefreshes() async {
    if (_savedRefreshesLoaded) return;
    _savedRefreshesLoaded = true;
    final savedImports = await _preferences.getStringList(_refreshHistoryKey);
    for (final savedImport in savedImports ?? const <String>[]) {
      try {
        _applyRefreshJson(savedImport);
      } on FormatException {
        // Ignore old or manually edited invalid snapshots and keep the seed data.
      }
    }
  }

  @override
  Future<int> importRefreshJson(String json) async {
    await loadSavedRefreshes();
    final updated = _applyRefreshJson(json);
    if (updated == 0) {
      throw const FormatException(
        'No refreshed records matched the job IDs in this shortlist.',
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
      if (index == null) continue;
      if (rawItem['error'] != null) continue;

      final job = _currentJobs[index];
      final checkedAt =
          DateTime.tryParse('${rawItem['checkedAt']}') ?? defaultCheckedAt;
      if (checkedAt.isBefore(job.competition.checkedAt)) continue;
      final countValue = rawItem['count'] ?? rawItem['applicantCount'];
      final count = countValue is num ? countValue.toInt() : null;
      final rawVolume = rawItem['volumeLabel']?.toString();
      final volume = _normaliseVolume(rawVolume);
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
