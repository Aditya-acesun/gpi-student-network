import 'package:cloud_firestore/cloud_firestore.dart';

import '../../profile/data/user_profile.dart';

enum SearchField { name, college, skill }

class DiscoverService {
  DiscoverService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Future<List<UserProfile>> search({
    required String selfUid,
    required SearchField field,
    required String query,
  }) async {
    final q = query.trim().toLowerCase();
    Query<Map<String, dynamic>> ref = _db.collection('users');

    if (q.isNotEmpty) {
      switch (field) {
        case SearchField.name:
          ref = ref
              .where('nameLower', isGreaterThanOrEqualTo: q)
              .where('nameLower', isLessThan: '$q\uf8ff');
        case SearchField.college:
          ref = ref
              .where('collegeLower', isGreaterThanOrEqualTo: q)
              .where('collegeLower', isLessThan: '$q\uf8ff');
        case SearchField.skill:
          ref = ref.where('skillsLower', arrayContains: q);
      }
    }

    final snap = await ref.limit(30).get();
    return snap.docs
        .map((d) => UserProfile.fromMap(d.data()))
        .where((p) => p.uid.isNotEmpty && p.uid != selfUid)
        .toList();
  }
}
