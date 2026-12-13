import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/format.dart';
import '../../profile/data/profile_service.dart';
import '../../profile/data/user_profile.dart';
import '../data/connection.dart';
import '../data/connection_service.dart';
import 'user_profile_screen.dart';

class NetworkView extends StatefulWidget {
  const NetworkView({super.key, required this.user, required this.connections});

  final User user;
  final Stream<List<Connection>> connections;

  @override
  State<NetworkView> createState() => _NetworkViewState();
}

class _NetworkViewState extends State<NetworkView> {
  final _service = ConnectionService();

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      _show('Something went wrong. Please try again.');
    }
  }

  Widget _header(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _requestsTab(List<Connection> received, List<Connection> sent) {
    final me = widget.user.uid;
    if (received.isEmpty && sent.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No pending requests.\nFind students in the Discover tab.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView(
      children: [
        if (received.isNotEmpty) _header('Received'),
        for (final c in received)
          _PersonTile(
            key: ValueKey('r-${c.id}'),
            uid: c.otherUid(me),
            me: widget.user,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Accept',
                  icon: const Icon(Icons.check_circle_outline),
                  onPressed: () => _run(
                    () => _service.accept(me: me, other: c.otherUid(me)),
                  ),
                ),
                IconButton(
                  tooltip: 'Decline',
                  icon: const Icon(Icons.cancel_outlined),
                  onPressed: () => _run(
                    () => _service.remove(me: me, other: c.otherUid(me)),
                  ),
                ),
              ],
            ),
          ),
        if (sent.isNotEmpty) _header('Sent'),
        for (final c in sent)
          _PersonTile(
            key: ValueKey('s-${c.id}'),
            uid: c.otherUid(me),
            me: widget.user,
            trailing: TextButton(
              onPressed: () =>
                  _run(() => _service.remove(me: me, other: c.otherUid(me))),
              child: const Text('Cancel'),
            ),
          ),
      ],
    );
  }

  Widget _connectionsTab(List<Connection> accepted) {
    if (accepted.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No connections yet.\nSend a request from the Discover tab.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final me = widget.user.uid;
    return ListView(
      children: [
        for (final c in accepted)
          _PersonTile(
            key: ValueKey('c-${c.id}'),
            uid: c.otherUid(me),
            me: widget.user,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = widget.user.uid;
    return StreamBuilder<List<Connection>>(
      stream: widget.connections,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load your network.'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final all = [...(snapshot.data ?? const <Connection>[])]
          ..sort(
            (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
              a.createdAt ?? DateTime.now(),
            ),
          );
        final received = all
            .where((c) => !c.isAccepted && c.receiverId == me)
            .toList();
        final sent = all
            .where((c) => !c.isAccepted && c.requesterId == me)
            .toList();
        final accepted = all.where((c) => c.isAccepted).toList();

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    tabs: [
                      Tab(text: 'Requests (${received.length})'),
                      Tab(text: 'Connections (${accepted.length})'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _requestsTab(received, sent),
                        _connectionsTab(accepted),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One person in a list. Loads their profile once and keeps the stream
/// stable, so the list does not flicker when other rows change.
class _PersonTile extends StatefulWidget {
  const _PersonTile({
    super.key,
    required this.uid,
    required this.me,
    this.trailing,
  });

  final String uid;
  final User me;
  final Widget? trailing;

  @override
  State<_PersonTile> createState() => _PersonTileState();
}

class _PersonTileState extends State<_PersonTile> {
  late final Stream<UserProfile?> _stream = ProfileService().watchProfile(
    widget.uid,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder<UserProfile?>(
      stream: _stream,
      builder: (context, snapshot) {
        final p = snapshot.data;
        final name = (p == null || p.name.isEmpty) ? 'Student' : p.name;
        final subtitle = p == null
            ? null
            : [p.course, p.college].where((s) => s.isNotEmpty).join(' · ');
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              initialsOf(p?.name ?? ''),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          title: Text(name),
          subtitle: (subtitle == null || subtitle.isEmpty)
              ? null
              : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: widget.trailing,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => UserProfileScreen(uid: widget.uid, me: widget.me),
            ),
          ),
        );
      },
    );
  }
}
