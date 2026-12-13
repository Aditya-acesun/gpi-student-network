import 'package:cloud_firestore/cloud_firestore.dart';

class Connection {
  const Connection({
    required this.id,
    required this.users,
    required this.requesterId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final List<String> users;
  final String requesterId;
  final String receiverId;
  final String status;
  final DateTime? createdAt;

  factory Connection.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Connection(
      id: doc.id,
      users: List<String>.from(d['users'] as List? ?? const []),
      requesterId: d['requesterId'] as String? ?? '',
      receiverId: d['receiverId'] as String? ?? '',
      status: d['status'] as String? ?? 'pending',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  bool get isAccepted => status == 'accepted';

  String otherUid(String me) =>
      users.firstWhere((u) => u != me, orElse: () => '');
}
