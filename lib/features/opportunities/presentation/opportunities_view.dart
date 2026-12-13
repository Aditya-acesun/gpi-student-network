import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/opportunity.dart';
import '../data/opportunity_service.dart';
import 'add_opportunity_screen.dart';
import 'opportunity_card.dart';

class OpportunitiesView extends StatefulWidget {
  const OpportunitiesView({super.key, required this.user});

  final User user;

  @override
  State<OpportunitiesView> createState() => _OpportunitiesViewState();
}

class _OpportunitiesViewState extends State<OpportunitiesView> {
  static const _filters = <(String, String)>[
    ('all', 'All'),
    (OpportunityType.internship, 'Internships'),
    (OpportunityType.job, 'Jobs'),
    (OpportunityType.hackathon, 'Hackathons'),
    (OpportunityType.event, 'Events'),
    ('saved', 'Saved'),
  ];

  final _service = OpportunityService();
  late final Stream<List<Opportunity>> _opportunities = _service.watchLatest();
  late final Stream<Set<String>> _saved = _service.watchSavedIds(
    widget.user.uid,
  );

  String _filter = 'all';

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleSave(Opportunity o, bool currentlySaved) async {
    try {
      await _service.setSaved(
        uid: widget.user.uid,
        opportunityId: o.id,
        saved: !currentlySaved,
      );
    } catch (_) {
      _show('Could not update your saved list.');
    }
  }

  /// Links are typed in by other users, so only plain web links are opened.
  Future<void> _apply(Opportunity o) async {
    final uri = Uri.tryParse(o.applyUrl);
    final safe =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    if (!safe) {
      _show('This link is not valid.');
      return;
    }
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) _show('Could not open the link.');
    } catch (_) {
      _show('Could not open the link.');
    }
  }

  Future<void> _confirmDelete(Opportunity o) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete listing?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.delete(o.id);
    } catch (_) {
      _show('Could not delete the listing.');
    }
  }

  Widget _filterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          for (final (value, label) in _filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(label),
                selected: _filter == value,
                onSelected: (_) => setState(() => _filter = value),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddOpportunityScreen(user: widget.user),
          ),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Share'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _filterBar(),
              Expanded(
                child: StreamBuilder<List<Opportunity>>(
                  stream: _opportunities,
                  builder: (context, oppSnap) {
                    return StreamBuilder<Set<String>>(
                      stream: _saved,
                      builder: (context, savedSnap) {
                        if (oppSnap.hasError || savedSnap.hasError) {
                          return const Center(
                            child: Text('Could not load opportunities.'),
                          );
                        }
                        if (!oppSnap.hasData || !savedSnap.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final savedIds = savedSnap.data!;
                        final items = oppSnap.data!.where((o) {
                          if (_filter == 'all') return true;
                          if (_filter == 'saved') {
                            return savedIds.contains(o.id);
                          }
                          return o.type == _filter;
                        }).toList();

                        if (items.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                _filter == 'saved'
                                    ? "You haven't saved anything yet."
                                    : 'Nothing here yet. Share the first one!',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                          itemCount: items.length,
                          itemBuilder: (context, i) {
                            final o = items[i];
                            final isSaved = savedIds.contains(o.id);
                            return OpportunityCard(
                              opportunity: o,
                              isSaved: isSaved,
                              isOwner: o.postedBy == widget.user.uid,
                              onToggleSave: () => _toggleSave(o, isSaved),
                              onApply: () => _apply(o),
                              onDelete: () => _confirmDelete(o),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
