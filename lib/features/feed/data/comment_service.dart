import 'package:cloud_firestore/cloud_firestore.dart';

import 'comment.dart';

class CommentService {
  CommentService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _post(String postId) =>
      _db.collection('posts').doc(postId);

  /// Oldest first, so conversations read top to bottom.
  Stream<List<Comment>> watchComments(String postId) {
    return _post(postId)
        .collection('comments')
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs.map(Comment.fromDoc).toList());
  }

  /// A batch applies both writes together or not at all.
  Future<void> addComment({
    required String postId,
    required String uid,
    required String fallbackName,
    required String text,
  }) async {
    final profile = await _db.collection('users').doc(uid).get();
    final name = (profile.data()?['name'] as String?)?.trim();

    final commentRef = _post(postId).collection('comments').doc();
    final batch = _db.batch();
    batch.set(commentRef, {
      'authorId': uid,
      'authorName': (name == null || name.isEmpty) ? fallbackName : name,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(_post(postId), {'commentCount': FieldValue.increment(1)});
    await batch.commit();
  }

  Future<void> deleteComment({
    required String postId,
    required String commentId,
  }) async {
    final batch = _db.batch();
    batch.delete(_post(postId).collection('comments').doc(commentId));
    batch.update(_post(postId), {'commentCount': FieldValue.increment(-1)});
    await batch.commit();
  }
}
