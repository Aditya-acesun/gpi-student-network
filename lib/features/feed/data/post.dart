import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.authorCollege = '',
    this.likedBy = const [],
    this.commentCount = 0,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String authorCollege;
  final String text;
  final DateTime? createdAt;
  final List<String> likedBy;
  final int commentCount;

  factory Post.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Post(
      id: doc.id,
      authorId: d['authorId'] as String? ?? '',
      authorName: d['authorName'] as String? ?? '',
      authorCollege: d['authorCollege'] as String? ?? '',
      text: d['text'] as String? ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      likedBy: List<String>.from(d['likedBy'] as List? ?? const []),
      commentCount: (d['commentCount'] as num?)?.toInt() ?? 0,
    );
  }

  int get likeCount => likedBy.length;

  bool isLikedBy(String uid) => likedBy.contains(uid);
}
