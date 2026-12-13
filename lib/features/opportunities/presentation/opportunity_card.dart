import 'package:flutter/material.dart';

import '../../../core/utils/format.dart';
import '../data/opportunity.dart';

class OpportunityCard extends StatelessWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    required this.isSaved,
    required this.isOwner,
    required this.onToggleSave,
    required this.onApply,
    required this.onDelete,
  });

  final Opportunity opportunity;
  final bool isSaved;
  final bool isOwner;
  final VoidCallback onToggleSave;
  final VoidCallback onApply;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final o = opportunity;
    final orgLine = [
      o.organization,
      o.location,
    ].where((s) => s.isNotEmpty).join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(OpportunityType.label(o.type)),
                  visualDensity: VisualDensity.compact,
                ),
                if (o.isClosed) ...[
                  const SizedBox(width: 8),
                  Text(
                    'Closed',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                const Spacer(),
                if (isOwner)
                  PopupMenuButton<String>(
                    tooltip: 'More',
                    onSelected: (_) => onDelete(),
                    itemBuilder: (_) => const [
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Delete listing'),
                      ),
                    ],
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                o.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (orgLine.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2, right: 8),
                child: Text(orgLine, style: theme.textTheme.bodyMedium),
              ),
            if (o.deadline != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'Deadline: ${formatDate(o.deadline!)}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (o.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8, right: 8),
                child: Text(
                  o.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton(
                  tooltip: isSaved ? 'Remove from saved' : 'Save',
                  onPressed: onToggleSave,
                  icon: Icon(
                    isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color: isSaved ? theme.colorScheme.primary : null,
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilledButton.tonalIcon(
                    onPressed: onApply,
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
