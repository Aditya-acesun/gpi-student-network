import 'package:flutter/material.dart';

import '../../../core/utils/links.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../data/user_profile.dart';

Future<ProfileEntry?> showAddEntryDialog(BuildContext context, EntryKind kind) {
  return showDialog<ProfileEntry>(
    context: context,
    builder: (_) => _AddEntryDialog(kind: kind),
  );
}

class _AddEntryDialog extends StatefulWidget {
  const _AddEntryDialog({required this.kind});

  final EntryKind kind;

  @override
  State<_AddEntryDialog> createState() => _AddEntryDialogState();
}

class _AddEntryDialogState extends State<_AddEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _link = TextEditingController();

  bool get _isProject => widget.kind == EntryKind.project;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _link.dispose();
    super.dispose();
  }

  String? _validateLink(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    return isSafeWebUrl(normalizeWebUrl(value)) ? null : 'Enter a valid link';
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final link = _link.text.trim();
    Navigator.of(context).pop(
      ProfileEntry(
        title: _title.text.trim(),
        description: _description.text.trim(),
        link: (_isProject && link.isNotEmpty) ? normalizeWebUrl(link) : '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isProject ? 'Add project' : 'Add achievement'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: _title,
                  label: _isProject ? 'Project name' : 'Achievement',
                  maxLength: 80,
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(v, 'Title'),
                ),
                const SizedBox(height: 8),
                AppTextField(
                  controller: _description,
                  label: _isProject
                      ? 'Description (optional)'
                      : 'Details (optional)',
                  maxLines: 3,
                  maxLength: 300,
                ),
                if (_isProject) ...[
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _link,
                    label: 'Link, e.g. GitHub (optional)',
                    keyboardType: TextInputType.url,
                    validator: _validateLink,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
