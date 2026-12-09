import 'package:flutter/material.dart';

import '../../../core/utils/format.dart';
import '../data/post.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.currentUid,
    required this.onToggleLike,
    required this.onComment,
    required this.onDelete,
  });

  final Post post;
  final String currentUid;
  final VoidCallback onToggleLike;
  final VoidCallback onComment;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final liked = post.isLikedBy(currentUid);
    final isOwner = post.authorId == currentUid;
    final meta = [
      if (post.authorCollege.isNotEmpty) post.authorCollege,
      timeAgo(post.createdAt),
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primary,
                  child: Text(
                    initialsOf(post.authorName),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName.isEmpty ? 'Student' : post.authorName,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(meta, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                if (isOwner)
                  PopupMenuButton<String>(
                    tooltip: 'More',
                    onSelected: (_) => onDelete(),
                    itemBuilder: (_) => const [
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Delete post'),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(post.text),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton(
                  tooltip: liked ? 'Unlike' : 'Like',
                  onPressed: onToggleLike,
                  icon: Icon(
                    liked ? Icons.favorite : Icons.favorite_border,
                    color: liked ? Colors.redAccent : null,
                  ),
                ),
                Text('${post.likeCount}'),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Comments',
                  onPressed: onComment,
                  icon: const Icon(Icons.mode_comment_outlined),
                ),
                Text('${post.commentCount}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}