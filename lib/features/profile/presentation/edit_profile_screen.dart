import 'package:flutter/material.dart';

import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../data/profile_service.dart';
import '../data/user_profile.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = ProfileService();

  late final _name = TextEditingController(text: widget.profile.name);
  late final _college = TextEditingController(text: widget.profile.college);
  late final _course = TextEditingController(text: widget.profile.course);
  late final _bio = TextEditingController(text: widget.profile.bio);
  late final _skills = TextEditingController(
    text: widget.profile.skills.join(', '),
  );

  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _college.dispose();
    _course.dispose();
    _bio.dispose();
    _skills.dispose();
    super.dispose();
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _validateSkills(String? value) {
    final skills = UserProfile.parseSkills(value ?? '');
    if (skills.length > 15) return 'Add at most 15 skills';
    if (skills.any((s) => s.length > 30)) {
      return 'Each skill can be at most 30 characters';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _service.updateProfile(
        widget.profile.copyWith(
          name: _name.text.trim(),
          college: _college.text.trim(),
          course: _course.text.trim(),
          bio: _bio.text.trim(),
          skills: UserProfile.parseSkills(_skills.text),
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      _show('Could not save your profile. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _name,
                      label: 'Full name',
                      icon: Icons.person_outline,
                      maxLength: 60,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.required(v, 'Name'),
                    ),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _college,
                      label: 'College / University',
                      icon: Icons.school_outlined,
                      maxLength: 100,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _course,
                      label: 'Course (e.g. B.Tech AI & DS)',
                      icon: Icons.menu_book_outlined,
                      maxLength: 100,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _skills,
                      label: 'Skills',
                      hint: 'Flutter, Python, SQL',
                      icon: Icons.build_outlined,
                      textInputAction: TextInputAction.next,
                      validator: _validateSkills,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Separate skills with commas.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _bio,
                      label: 'Bio',
                      maxLines: 4,
                      maxLength: 300,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
