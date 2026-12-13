import 'package:cloud_firestore/cloud_firestore.dart';

import 'user_profile.dart';

class ProfileService {
  ProfileService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  /// Live updates: emits a new value whenever the document changes.
  Stream<UserProfile?> watchProfile(String uid) {
    return _doc(uid)
        .snapshots()
        .map((snap) => snap.exists ? UserProfile.fromMap(snap.data()!) : null);
  }

  /// merge: true updates only these fields and keeps the rest (like createdAt).
  Future<void> updateProfile(UserProfile profile) {
    return _doc(profile.uid).set(profile.toMap(), SetOptions(merge: true));
  }

  /// Replaces the projects or achievements list, leaving everything else.
  Future<void> saveEntries({
    required String uid,
    required EntryKind kind,
    required List<ProfileEntry> entries,
  }) {
    final field = kind == EntryKind.project ? 'projects' : 'achievements';
    return _doc(uid).set({
      field: entries.map((e) => e.toMap()).toList(),
    }, SetOptions(merge: true));
  }
}
