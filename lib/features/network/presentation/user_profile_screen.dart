import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../profile/data/profile_service.dart';
import '../../profile/data/user_profile.dart';
import '../../profile/presentation/profile_view.dart';
import 'connect_button.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key, required this.uid, required this.me});

  final String uid;
  final User me;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _service = ProfileService();
  late final Stream<UserProfile?> _stream = _service.watchProfile(widget.uid);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: StreamBuilder<UserProfile?>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load this profile.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = snapshot.data;
          if (profile == null) {
            return const Center(child: Text('This profile no longer exists.'));
          }
          return ProfileBody(
            profile: profile,
            showEmail: false,
            action: widget.uid == widget.me.uid
                ? null
                : ConnectButton(me: widget.me.uid, other: widget.uid),
          );
        },
      ),
    );
  }
}
