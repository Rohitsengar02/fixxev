enum TechnicianStatus { active, offline, onJob, onLeave }

class Technician {
  final String id;
  final String name;
  final String title; // Skill Badge (Battery / Mechanical etc)
  final double rating;
  final int experienceYears; // 3 yrs
  final int jobsToday;
  final int jobsInProgress;
  final int jobsCompleted;
  final TechnicianStatus status;
  final List<String> skills; // Battery Module, Software Diagnostics etc.
  final String phone;
  final String email;

  Technician({
    required this.id,
    required this.name,
    required this.title,
    required this.rating,
    required this.experienceYears,
    required this.jobsToday,
    required this.jobsInProgress,
    required this.jobsCompleted,
    required this.status,
    required this.skills,
    this.phone = '+91 9876543210',
    this.email = 'tech@fixxev.com',
  });
}
