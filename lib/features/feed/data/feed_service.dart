import 'package:cloud_firestore/cloud_firestore.dart';

import 'post.dart';

class FeedService {
  FeedService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _posts =>
      _db.collection('posts');

  /// Live list of the newest posts.
  Stream<List<Post>> watchFeed({int limit = 50}) {
    return _posts
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(Post.fromDoc).toList());
  }

  Future<void> createPost({
    required String uid,
    required String fallbackName,
    required String text,
  }) async {
    // Read the author's profile once so the post carries their current name.
    final profile = await _db.collection('users').doc(uid).get();
    final data = profile.data() ?? {};
    final name = (data['name'] as String?)?.trim();

    await _posts.add({
      'authorId': uid,
      'authorName': (name == null || name.isEmpty) ? fallbackName : name,
      'authorCollege': data['college'] as String? ?? '',
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'likedBy': <String>[],
      'commentCount': 0,
    });
  }

  /// arrayUnion / arrayRemove make the change atomic and safe to repeat.
  Future<void> setLike({
    required String postId,
    required String uid,
    required bool like,
  }) {
    return _posts.doc(postId).update({
      'likedBy': like
          ? FieldValue.arrayUnion([uid])
          : FieldValue.arrayRemove([uid]),
    });
  }

  Future<void> deletePost(String postId) => _posts.doc(postId).delete();
}
