import 'package:donezo/history/history.dart';
import 'package:donezo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ChecklistHistoryPage extends ConsumerWidget {
  const ChecklistHistoryPage({
    required this.checklistId,
    required this.checklistTitle,
    super.key,
  });

  final String checklistId;
  final String checklistTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sessions = ref.watch(completionSessionsProvider(checklistId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle(checklistTitle))),
      body: SafeArea(
        child: sessions.when(
          data: (items) {
            if (items.isEmpty) {
              return Center(child: Text(l10n.historyEmpty));
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final session = items[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _dateFormatter(context).format(session.completedAt),
                  ),
                  trailing: Text(
                    l10n.historyPercentage(
                      (session.completionPercentage * 100).round(),
                    ),
                  ),
                );
              },
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemCount: items.length,
            );
          },
          error: (error, stackTrace) => Center(
            child: Text(l10n.historyLoadError),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  DateFormat _dateFormatter(BuildContext context) {
    return DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_jm();
  }
}
