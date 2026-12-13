import 'package:cloud_firestore/cloud_firestore.dart';

class OpportunityType {
  static const internship = 'internship';
  static const job = 'job';
  static const hackathon = 'hackathon';
  static const event = 'event';

  static const all = [internship, job, hackathon, event];

  static String label(String type) {
    switch (type) {
      case internship:
        return 'Internship';
      case job:
        return 'Job';
      case hackathon:
        return 'Hackathon';
      case event:
        return 'Event';
      default:
        return 'Other';
    }
  }
}

class Opportunity {
  const Opportunity({
    required this.id,
    required this.title,
    required this.organization,
    required this.type,
    required this.applyUrl,
    required this.postedBy,
    required this.createdAt,
    this.location = '',
    this.description = '',
    this.deadline,
  });

  final String id;
  final String title;
  final String organization;
  final String type;
  final String location;
  final String description;
  final String applyUrl;
  final DateTime? deadline;
  final String postedBy;
  final DateTime? createdAt;

  factory Opportunity.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Opportunity(
      id: doc.id,
      title: d['title'] as String? ?? '',
      organization: d['organization'] as String? ?? '',
      type: d['type'] as String? ?? '',
      location: d['location'] as String? ?? '',
      description: d['description'] as String? ?? '',
      applyUrl: d['applyUrl'] as String? ?? '',
      deadline: (d['deadline'] as Timestamp?)?.toDate(),
      postedBy: d['postedBy'] as String? ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// The deadline is a date, so it stays open until the end of that day.
  bool get isClosed =>
      deadline != null &&
      DateTime.now().isAfter(deadline!.add(const Duration(days: 1)));
}
