import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/format.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../data/opportunity.dart';
import '../data/opportunity_service.dart';

class AddOpportunityScreen extends StatefulWidget {
  const AddOpportunityScreen({super.key, required this.user});

  final User user;

  @override
  State<AddOpportunityScreen> createState() => _AddOpportunityScreenState();
}

class _AddOpportunityScreenState extends State<AddOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = OpportunityService();
  final _title = TextEditingController();
  final _organization = TextEditingController();
  final _location = TextEditingController();
  final _description = TextEditingController();
  final _link = TextEditingController();

  String _type = OpportunityType.internship;
  DateTime? _deadline;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _organization.dispose();
    _location.dispose();
    _description.dispose();
    _link.dispose();
    super.dispose();
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// "example.com/apply" -> "https://example.com/apply"
  String _normalizeUrl(String raw) {
    final value = raw.trim();
    final hasScheme =
        value.startsWith('http://') || value.startsWith('https://');
    return hasScheme ? value : 'https://$value';
  }

  String? _validateLink(String? value) {
    if (value == null || value.trim().isEmpty)
      return 'Application link is required';
    final uri = Uri.tryParse(_normalizeUrl(value));
    final ok =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.contains('.');
    return ok ? null : 'Enter a valid link';
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _service.create(
        uid: widget.user.uid,
        fallbackName: widget.user.displayName ?? widget.user.email ?? 'Student',
        title: _title.text,
        organization: _organization.text,
        type: _type,
        applyUrl: _normalizeUrl(_link.text),
        location: _location.text,
        description: _description.text,
        deadline: _deadline,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      _show('Could not publish the listing. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Share an opportunity')),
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
                    DropdownButtonFormField<String>(
                      initialValue: _type,
                      decoration: const InputDecoration(labelText: 'Type'),
                      items: [
                        for (final t in OpportunityType.all)
                          DropdownMenuItem(
                            value: t,
                            child: Text(OpportunityType.label(t)),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _type = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _title,
                      label: 'Title (e.g. Flutter Intern)',
                      maxLength: 100,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.required(v, 'Title'),
                    ),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _organization,
                      label: 'Company / Organizer',
                      maxLength: 80,
                      textInputAction: TextInputAction.next,
                      validator: (v) => Validators.required(v, 'Organization'),
                    ),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _location,
                      label: 'Location (optional, e.g. Remote)',
                      maxLength: 80,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: _link,
                      label: 'Application link',
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.next,
                      validator: _validateLink,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _description,
                      label: 'Description (optional)',
                      maxLines: 4,
                      maxLength: 500,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickDeadline,
                            icon: const Icon(Icons.event),
                            label: Text(
                              _deadline == null
                                  ? 'Add deadline (optional)'
                                  : 'Deadline: ${formatDate(_deadline!)}',
                            ),
                          ),
                        ),
                        if (_deadline != null)
                          IconButton(
                            tooltip: 'Remove deadline',
                            onPressed: () => setState(() => _deadline = null),
                            icon: const Icon(Icons.close),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saving ? null : _submit,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Publish'),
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
