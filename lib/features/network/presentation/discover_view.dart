import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/format.dart';
import '../../profile/data/user_profile.dart';
import '../data/discover_service.dart';
import 'user_profile_screen.dart';

class DiscoverView extends StatefulWidget {
  const DiscoverView({super.key, required this.user});

  final User user;

  @override
  State<DiscoverView> createState() => _DiscoverViewState();
}

class _DiscoverViewState extends State<DiscoverView> {
  final _service = DiscoverService();
  final _controller = TextEditingController();
  SearchField _field = SearchField.name;
  Timer? _debounce;
  List<UserProfile> _results = const [];
  bool _loading = true;
  bool _error = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _run);
  }

  Future<void> _run() async {
    // Only the newest search is allowed to update the screen.
    final id = ++_requestId;
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final found = await _service.search(
        selfUid: widget.user.uid,
        field: _field,
        query: _controller.text,
      );
      if (!mounted || id != _requestId) return;
      setState(() {
        _results = found;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  String get _hint {
    switch (_field) {
      case SearchField.name:
        return 'Search by name';
      case SearchField.college:
        return 'Search by college';
      case SearchField.skill:
        return 'Search by skill (e.g. flutter)';
    }
  }

  Widget _buildResults() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error) {
      return const Center(child: Text('Could not load students.'));
    }
    if (_results.isEmpty) {
      return Center(
        child: Text(
          _controller.text.trim().isEmpty
              ? 'No other students have joined yet.'
              : 'No students found.',
        ),
      );
    }
    final theme = Theme.of(context);
    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, i) {
        final p = _results[i];
        final line1 = [
          p.course,
          p.college,
        ].where((s) => s.isNotEmpty).join(' · ');
        final line2 = p.skills.take(3).join(', ');
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              initialsOf(p.name),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          title: Text(p.name.isEmpty ? 'Student' : p.name),
          subtitle: (line1.isEmpty && line2.isEmpty)
              ? null
              : Text(
                  [line1, line2].where((s) => s.isNotEmpty).join('\n'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
          isThreeLine: line1.isNotEmpty && line2.isNotEmpty,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => UserProfileScreen(uid: p.uid, me: widget.user),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _controller,
                onChanged: _onChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: _hint,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<SearchField>(
                segments: const [
                  ButtonSegment(value: SearchField.name, label: Text('Name')),
                  ButtonSegment(
                    value: SearchField.college,
                    label: Text('College'),
                  ),
                  ButtonSegment(value: SearchField.skill, label: Text('Skill')),
                ],
                selected: {_field},
                onSelectionChanged: (s) {
                  setState(() => _field = s.first);
                  _run();
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }
}
