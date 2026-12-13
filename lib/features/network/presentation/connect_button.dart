import 'package:flutter/material.dart';

import '../data/connection.dart';
import '../data/connection_service.dart';

class ConnectButton extends StatefulWidget {
  const ConnectButton({super.key, required this.me, required this.other});

  final String me;
  final String other;

  @override
  State<ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<ConnectButton> {
  final _service = ConnectionService();
  late final Stream<Connection?> _stream = _service.watchWith(
    widget.me,
    widget.other,
  );
  bool _busy = false;

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      _show('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmRemove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove connection?'),
        content: const Text('You can send a new request later.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _run(() => _service.remove(me: widget.me, other: widget.other));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Connection?>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text(
            'Could not load connection status.',
            textAlign: TextAlign.center,
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 48);
        }

        final c = snapshot.data;

        if (c == null) {
          return FilledButton.icon(
            onPressed: _busy
                ? null
                : () => _run(
                    () => _service.sendRequest(
                      me: widget.me,
                      other: widget.other,
                    ),
                  ),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Connect'),
          );
        }

        if (c.isAccepted) {
          return OutlinedButton.icon(
            onPressed: _busy ? null : _confirmRemove,
            icon: const Icon(Icons.check),
            label: const Text('Connected'),
          );
        }

        if (c.requesterId == widget.me) {
          return OutlinedButton.icon(
            onPressed: _busy
                ? null
                : () => _run(
                    () => _service.remove(me: widget.me, other: widget.other),
                  ),
            icon: const Icon(Icons.hourglass_top),
            label: const Text('Request sent · Cancel'),
          );
        }

        // A request someone sent to me.
        return Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _busy
                    ? null
                    : () => _run(
                        () =>
                            _service.accept(me: widget.me, other: widget.other),
                      ),
                child: const Text('Accept'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _run(
                        () =>
                            _service.remove(me: widget.me, other: widget.other),
                      ),
                child: const Text('Decline'),
              ),
            ),
          ],
        );
      },
    );
  }
}
