enum EntryKind { project, achievement }

/// One project or achievement on a profile.
class ProfileEntry {
  const ProfileEntry({
    required this.title,
    this.description = '',
    this.link = '',
  });

  final String title;
  final String description;
  final String link;

  factory ProfileEntry.fromMap(Map<String, dynamic> m) => ProfileEntry(
    title: m['title'] as String? ?? '',
    description: m['description'] as String? ?? '',
    link: m['link'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'link': link,
  };
}

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.college = '',
    this.course = '',
    this.bio = '',
    this.skills = const [],
    this.projects = const [],
    this.achievements = const [],
  });

  final String uid;
  final String name;
  final String email;
  final String college;
  final String course;
  final String bio;
  final List<String> skills;
  final List<ProfileEntry> projects;
  final List<ProfileEntry> achievements;

  static List<ProfileEntry> _entries(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => ProfileEntry.fromMap(Map<String, dynamic>.from(m)))
        .where((e) => e.title.isNotEmpty)
        .toList();
  }

  /// Builds a profile from a Firestore document. Missing fields get defaults,
  /// so accounts created before a field existed still load.
  factory UserProfile.fromMap(Map<String, dynamic> data) {
    return UserProfile(
      uid: data['uid'] as String? ?? '',
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      college: data['college'] as String? ?? '',
      course: data['course'] as String? ?? '',
      bio: data['bio'] as String? ?? '',
      skills: List<String>.from(data['skills'] as List? ?? const []),
      projects: _entries(data['projects']),
      achievements: _entries(data['achievements']),
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'name': name,
    'email': email,
    'college': college,
    'course': course,
    'bio': bio,
    'skills': skills,
    'projects': projects.map((e) => e.toMap()).toList(),
    'achievements': achievements.map((e) => e.toMap()).toList(),
    // Lowercase copies used for search.
    'nameLower': name.toLowerCase(),
    'collegeLower': college.toLowerCase(),
    'skillsLower': skills.map((s) => s.toLowerCase()).toList(),
  };

  UserProfile copyWith({
    String? name,
    String? college,
    String? course,
    String? bio,
    List<String>? skills,
    List<ProfileEntry>? projects,
    List<ProfileEntry>? achievements,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      name: name ?? this.name,
      college: college ?? this.college,
      course: course ?? this.course,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      projects: projects ?? this.projects,
      achievements: achievements ?? this.achievements,
    );
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final second = parts.length > 1 ? parts.last[0] : '';
    return (first + second).toUpperCase();
  }

  /// "Flutter, Python,  flutter" -> ["Flutter", "Python"]
  static List<String> parseSkills(String raw) {
    final seen = <String>{};
    final result = <String>[];
    for (final part in raw.split(',')) {
      final skill = part.trim();
      if (skill.isEmpty) continue;
      if (seen.add(skill.toLowerCase())) result.add(skill);
    }
    return result;
  }
}
