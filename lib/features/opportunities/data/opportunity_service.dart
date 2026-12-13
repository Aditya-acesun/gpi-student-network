import 'package:cloud_firestore/cloud_firestore.dart';

import 'opportunity.dart';

class OpportunityService {
  OpportunityService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('opportunities');

  CollectionReference<Map<String, dynamic>> _saved(String uid) =>
      _db.collection('users').doc(uid).collection('saved');

  Stream<List<Opportunity>> watchLatest({int limit = 100}) {
    return _col
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(Opportunity.fromDoc).toList());
  }

  /// Ids of the opportunities this user has saved.
  Stream<Set<String>> watchSavedIds(String uid) {
    return _saved(uid)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.id).toSet());
  }

  Future<void> create({
    required String uid,
    required String fallbackName,
    required String title,
    required String organization,
    required String type,
    required String applyUrl,
    String location = '',
    String description = '',
    DateTime? deadline,
  }) async {
    final profile = await _db.collection('users').doc(uid).get();
    final name = (profile.data()?['name'] as String?)?.trim();

    await _col.add({
      'title': title.trim(),
      'organization': organization.trim(),
      'type': type,
      'location': location.trim(),
      'description': description.trim(),
      'applyUrl': applyUrl.trim(),
      'deadline': deadline == null ? null : Timestamp.fromDate(deadline),
      'postedBy': uid,
      'postedByName': (name == null || name.isEmpty) ? fallbackName : name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> setSaved({
    required String uid,
    required String opportunityId,
    required bool saved,
  }) {
    final ref = _saved(uid).doc(opportunityId);
    return saved
        ? ref.set({'savedAt': FieldValue.serverTimestamp()})
        : ref.delete();
  }

  Future<void> delete(String opportunityId) => _col.doc(opportunityId).delete();
}
