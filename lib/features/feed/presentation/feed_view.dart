import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/feed_service.dart';
import '../data/post.dart';
import 'comments_screen.dart';
import 'create_post_screen.dart';
import 'post_card.dart';

class FeedView extends StatefulWidget {
  const FeedView({super.key, required this.user});

  final User user;

  @override
  State<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<FeedView> {
  final _service = FeedService();
  late final Stream<List<Post>> _stream = _service.watchFeed();

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleLike(Post post) async {
    try {
      await _service.setLike(
        postId: post.id,
        uid: widget.user.uid,
        like: !post.isLikedBy(widget.user.uid),
      );
    } catch (_) {
      _show('Could not update your like.');
    }
  }

  Future<void> _confirmDelete(Post post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete post?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.deletePost(post.id);
    } catch (_) {
      _show('Could not delete the post.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CreatePostScreen(user: widget.user),
          ),
        ),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Post'),
      ),
      body: StreamBuilder<List<Post>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load the feed.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final posts = snapshot.data ?? const <Post>[];
          if (posts.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No posts yet. Be the first to share something!',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                itemCount: posts.length,
                itemBuilder: (context, i) {
                  final post = posts[i];
                  return PostCard(
                    post: post,
                    currentUid: widget.user.uid,
                    onToggleLike: () => _toggleLike(post),
                    onComment: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CommentsScreen(post: post, user: widget.user),
                      ),
                    ),
                    onDelete: () => _confirmDelete(post),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
