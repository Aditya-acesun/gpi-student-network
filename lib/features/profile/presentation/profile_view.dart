import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/links.dart';
import '../data/profile_service.dart';
import '../data/user_profile.dart';
import 'add_entry_dialog.dart';
import 'edit_profile_screen.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key, required this.user});

  final User user;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _service = ProfileService();
  late final Stream<UserProfile?> _stream = _service.watchProfile(
    widget.user.uid,
  );

  /// Used if the Firestore document is missing for any reason.
  UserProfile _fallback() => UserProfile(
    uid: widget.user.uid,
    name: widget.user.displayName ?? '',
    email: widget.user.email ?? '',
  );

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<ProfileEntry> _listFor(UserProfile p, EntryKind kind) =>
      kind == EntryKind.project ? p.projects : p.achievements;

  Future<void> _add(EntryKind kind, UserProfile profile) async {
    final current = _listFor(profile, kind);
    if (current.length >= 10) {
      _show('You can add up to 10 items here.');
      return;
    }
    final entry = await showAddEntryDialog(context, kind);
    if (entry == null) return;
    try {
      await _service.saveEntries(
        uid: widget.user.uid,
        kind: kind,
        entries: [...current, entry],
      );
    } catch (_) {
      _show('Could not save. Please try again.');
    }
  }

  Future<void> _remove(EntryKind kind, int index, UserProfile profile) async {
    final updated = [..._listFor(profile, kind)];
    if (index < 0 || index >= updated.length) return;
    updated.removeAt(index);
    try {
      await _service.saveEntries(
        uid: widget.user.uid,
        kind: kind,
        entries: updated,
      );
    } catch (_) {
      _show('Could not remove the item. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load your profile.'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final profile = snapshot.data ?? _fallback();
        return ProfileBody(
          profile: profile,
          onAdd: (kind) => _add(kind, profile),
          onRemove: (kind, i) => _remove(kind, i, profile),
          action: FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => EditProfileScreen(profile: profile),
              ),
            ),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit profile'),
          ),
        );
      },
    );
  }
}

/// Shared layout for your own profile and other students' profiles.
/// Without onAdd / onRemove it is read-only.
class ProfileBody extends StatelessWidget {
  const ProfileBody({
    super.key,
    required this.profile,
    this.action,
    this.showEmail = true,
    this.onAdd,
    this.onRemove,
  });

  final UserProfile profile;
  final Widget? action;
  final bool showEmail;
  final void Function(EntryKind kind)? onAdd;
  final void Function(EntryKind kind, int index)? onRemove;

  Widget _entriesSection({
    required String title,
    required EntryKind kind,
    required List<ProfileEntry> entries,
    required String emptyOwn,
    required String emptyOther,
  }) {
    final editable = onAdd != null;
    return _Section(
      title: title,
      trailing: editable
          ? IconButton(
              tooltip: 'Add',
              icon: const Icon(Icons.add),
              onPressed: () => onAdd!(kind),
            )
          : null,
      child: entries.isEmpty
          ? Text(editable ? emptyOwn : emptyOther)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < entries.length; i++)
                  _EntryTile(
                    entry: entries[i],
                    onDelete: onRemove == null
                        ? null
                        : () => onRemove!(kind, i),
                  ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = [
      profile.course,
      profile.college,
    ].where((s) => s.isNotEmpty).join(' · ');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: CircleAvatar(
                    radius: 44,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      profile.initials,
                      style: const TextStyle(
                        fontSize: 28,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  profile.name.isEmpty ? 'Student' : profile.name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                if (showEmail) ...[
                  const SizedBox(height: 4),
                  Text(
                    profile.email,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (action != null) ...[const SizedBox(height: 16), action!],
                const SizedBox(height: 16),
                _Section(
                  title: 'About',
                  child: Text(
                    profile.bio.isEmpty ? 'No bio added yet.' : profile.bio,
                  ),
                ),
                _Section(
                  title: 'Skills',
                  child: profile.skills.isEmpty
                      ? const Text('No skills added yet.')
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final skill in profile.skills)
                              Chip(label: Text(skill)),
                          ],
                        ),
                ),
                _entriesSection(
                  title: 'Projects',
                  kind: EntryKind.project,
                  entries: profile.projects,
                  emptyOwn: 'Show what you have built. Tap + to add a project.',
                  emptyOther: 'No projects added yet.',
                ),
                _entriesSection(
                  title: 'Achievements',
                  kind: EntryKind.achievement,
                  entries: profile.achievements,
                  emptyOwn:
                      'Hackathons, certifications, awards. Tap + to add one.',
                  emptyOther: 'No achievements added yet.',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, this.onDelete});

  final ProfileEntry entry;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Remove',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
            ],
          ),
          if (entry.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(entry.description),
            ),
          if (entry.link.isNotEmpty)
            TextButton.icon(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () async {
                final opened = await openWebLink(entry.link);
                if (!opened && context.mounted) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(content: Text('Could not open the link.')),
                    );
                }
              },
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('Open link'),
            ),
        ],
      ),
    );
  }
}
