import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/profile_service.dart';
import '../data/user_profile.dart';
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
class ProfileBody extends StatelessWidget {
  const ProfileBody({
    super.key,
    required this.profile,
    this.action,
    this.showEmail = true,
  });

  final UserProfile profile;
  final Widget? action;
  final bool showEmail;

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
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
