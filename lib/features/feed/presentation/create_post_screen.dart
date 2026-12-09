import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../data/feed_service.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key, required this.user});

  final User user;

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _text = TextEditingController();
  final _service = FeedService();
  bool _posting = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _posting = true);
    try {
      await _service.createPost(
        uid: widget.user.uid,
        fallbackName: widget.user.displayName ?? widget.user.email ?? 'Student',
        text: _text.text,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      _show('Could not publish your post. Please try again.');
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New post')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _text,
                      label: 'What do you want to share?',
                      maxLines: 6,
                      maxLength: 1000,
                      validator: (v) => Validators.required(v, 'Post'),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _posting ? null : _submit,
                      child: _posting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Post'),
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
