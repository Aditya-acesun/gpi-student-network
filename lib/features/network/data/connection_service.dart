import 'package:cloud_firestore/cloud_firestore.dart';

import 'connection.dart';

class ConnectionService {
  ConnectionService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('connections');

  /// Same id for (a, b) and (b, a), so a pair can only have one document.
  static String idFor(String a, String b) {
    final sorted = [a, b]..sort();
    return '${sorted[0]}_${sorted[1]}';
  }

  /// Status between me and one other person (null = no connection).
  Stream<Connection?> watchWith(String me, String other) {
    return _col
        .doc(idFor(me, other))
        .snapshots()
        .map((s) => s.exists ? Connection.fromDoc(s) : null);
  }

  /// Everything involving me. Used by the Network tab in the next step.
  Stream<List<Connection>> watchMine(String me) {
    return _col
        .where('users', arrayContains: me)
        .snapshots()
        .map((snap) => snap.docs.map(Connection.fromDoc).toList());
  }

  /// A transaction checks "does it exist?" and writes in one safe step, so a
  /// second request can never overwrite one that already exists.
  Future<void> sendRequest({required String me, required String other}) async {
    if (me == other) return;
    final ref = _col.doc(idFor(me, other));
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (snap.exists) return;
      tx.set(ref, {
        'users': [me, other],
        'requesterId': me,
        'receiverId': other,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> accept({required String me, required String other}) {
    return _col.doc(idFor(me, other)).update({'status': 'accepted'});
  }

  /// Used to decline, cancel a request, or remove a connection.
  Future<void> remove({required String me, required String other}) {
    return _col.doc(idFor(me, other)).delete();
  }
}
