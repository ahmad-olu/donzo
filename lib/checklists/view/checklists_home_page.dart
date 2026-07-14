import 'dart:async';

import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/history/history.dart';
import 'package:donezo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ChecklistsHomePage extends ConsumerWidget {
  const ChecklistsHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final checklists = ref.watch(checklistsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: checklists.when(
        data: (items) {
          if (items.isEmpty) {
            return const _EmptyChecklistState();
          }

          return _ChecklistList(items: items);
        },
        error: (error, stackTrace) => _ErrorState(
          message: l10n.checklistsLoadError,
          onRetry: () => ref.invalidate(checklistsControllerProvider),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          unawaited(
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CreateChecklistPage(),
              ),
            ),
          );
        },
        tooltip: l10n.createChecklistAction,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ChecklistList extends StatelessWidget {
  const _ChecklistList({required this.items});

  final List<Checklist> items;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      itemBuilder: (context, index) {
        return _ChecklistCard(checklist: items[index]);
      },
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemCount: items.length,
    );
  }
}

class _ChecklistCard extends ConsumerWidget {
  const _ChecklistCard({required this.checklist});

  final Checklist checklist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final progress = checklist.completionPercentage;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          unawaited(
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ChecklistDetailPage(checklistId: checklist.id),
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      checklist.title,
                      style: textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.deleteChecklistAction,
                    onPressed: () {
                      unawaited(_confirmDelete(context, ref));
                    },
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.checklistProgress(
                  checklist.completedCount,
                  checklist.totalCount,
                ),
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.homeResetPolicy(
                  _resetPolicyLabel(l10n, checklist.resetPolicy),
                ),
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              _LastCompletedText(checklistId: checklist.id),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress),
            ],
          ),
        ),
      ),
    );
  }

  String _resetPolicyLabel(AppLocalizations l10n, ResetPolicy policy) {
    return switch (policy.type) {
      ResetPolicyType.manual => l10n.resetPolicyManual,
      ResetPolicyType.onClose => l10n.resetPolicyOnClose,
      ResetPolicyType.daily => l10n.resetPolicyDaily,
      ResetPolicyType.weekly => l10n.resetPolicyWeekly,
      ResetPolicyType.custom => l10n.resetPolicyCustom,
    };
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.deleteChecklistConfirmTitle),
          content: Text(l10n.deleteChecklistConfirmMessage(checklist.title)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancelAction),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.deleteAction),
            ),
          ],
        );
      },
    );

    if (confirmed ?? false) {
      await ref
          .read(checklistsControllerProvider.notifier)
          .deleteChecklist(checklist.id);
    }
  }
}

class _LastCompletedText extends ConsumerWidget {
  const _LastCompletedText({required this.checklistId});

  final String checklistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final sessions = ref.watch(recentCompletionSessionsProvider(checklistId));
    final style = textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return sessions.when(
      data: (items) {
        final latest = items.firstOrNull;
        final text = latest == null
            ? l10n.homeLastCompletedEmpty
            : l10n.homeLastCompleted(
                _dateFormatter(context).format(latest.completedAt),
              );

        return Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(text, style: style),
        );
      },
      error: (error, stackTrace) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(l10n.homeHistoryLoadError, style: style),
      ),
      loading: () => const SizedBox.shrink(),
    );
  }

  DateFormat _dateFormatter(BuildContext context) {
    return DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_jm();
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(context.l10n.retryAction),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChecklistState extends StatelessWidget {
  const _EmptyChecklistState();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.checklist,
              size: 56,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              l10n.emptyChecklistTitle,
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.emptyChecklistMessage,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
