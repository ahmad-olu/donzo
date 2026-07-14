import 'dart:async';

import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/history/history.dart';
import 'package:donezo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChecklistDetailPage extends ConsumerWidget {
  const ChecklistDetailPage({required this.checklistId, super.key});

  final String checklistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final checklists = ref.watch(checklistsControllerProvider);

    return checklists.when(
      data: (items) {
        final checklist = _findChecklist(items, checklistId);
        if (checklist == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.appTitle)),
            body: Center(child: Text(l10n.checklistNotFound)),
          );
        }

        return _ChecklistDetailView(checklist: checklist);
      },
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle)),
        body: Center(child: Text(l10n.checklistsLoadError)),
      ),
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Checklist? _findChecklist(List<Checklist> checklists, String id) {
    for (final checklist in checklists) {
      if (checklist.id == id) {
        return checklist;
      }
    }

    return null;
  }
}

class _ChecklistDetailView extends ConsumerStatefulWidget {
  const _ChecklistDetailView({required this.checklist});

  final Checklist checklist;

  @override
  ConsumerState<_ChecklistDetailView> createState() =>
      _ChecklistDetailViewState();
}

class _ChecklistDetailViewState extends ConsumerState<_ChecklistDetailView> {
  bool _didApplyOnCloseReset = false;

  Checklist get checklist => widget.checklist;

  Future<void> _applyOnCloseResetIfNeeded() async {
    if (_didApplyOnCloseReset) {
      return;
    }

    if (checklist.resetPolicy.type != ResetPolicyType.onClose) {
      return;
    }

    _didApplyOnCloseReset = true;
    await ref
        .read(checklistsControllerProvider.notifier)
        .resetChecklist(checklist.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          unawaited(_applyOnCloseResetIfNeeded());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            checklist.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              tooltip: l10n.historyAction,
              onPressed: () {
                unawaited(
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ChecklistHistoryPage(
                        checklistId: checklist.id,
                        checklistTitle: checklist.title,
                      ),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.history),
            ),
            IconButton(
              tooltip: l10n.editChecklistAction,
              onPressed: () {
                unawaited(
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CreateChecklistPage(checklist: checklist),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Text(
                l10n.checklistProgress(
                  checklist.completedCount,
                  checklist.totalCount,
                ),
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: checklist.completionPercentage),
              const SizedBox(height: 16),
              for (final item in checklist.items)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: item.isChecked,
                  title: Text(
                    item.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    semanticsLabel: l10n.checklistItemSemanticLabel(
                      item.text,
                      item.isChecked
                          ? l10n.checklistItemCheckedState
                          : l10n.checklistItemUncheckedState,
                    ),
                    style: item.isChecked
                        ? TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            decoration: TextDecoration.lineThrough,
                          )
                        : null,
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (value) {
                    unawaited(
                      ref
                          .read(checklistsControllerProvider.notifier)
                          .toggleItem(
                            checklistId: checklist.id,
                            itemId: item.id,
                            isChecked: value ?? false,
                          ),
                    );
                  },
                ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () {
                  unawaited(
                    ref
                        .read(checklistsControllerProvider.notifier)
                        .resetChecklist(checklist.id),
                  );
                },
                icon: const Icon(Icons.refresh),
                label: Text(l10n.resetNowAction),
              ),
              const SizedBox(height: 24),
              _HistorySummary(checklistId: checklist.id),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistorySummary extends ConsumerWidget {
  const _HistorySummary({required this.checklistId});

  final String checklistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recentSessions = ref.watch(
      recentCompletionSessionsProvider(checklistId),
    );
    final monthlySessions = ref.watch(
      currentMonthCompletionSessionsProvider(checklistId),
    );

    return recentSessions.when(
      data: (recentItems) {
        if (recentItems.isEmpty) {
          return Text(l10n.historySummaryEmpty);
        }

        return monthlySessions.when(
          data: (monthItems) {
            return Text(
              l10n.historySummary(
                monthItems.length,
                (recentItems.first.completionPercentage * 100).round(),
              ),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            );
          },
          error: (error, stackTrace) => Text(l10n.historySummaryError),
          loading: () => const SizedBox.shrink(),
        );
      },
      error: (error, stackTrace) => Text(l10n.historySummaryError),
      loading: () => const SizedBox.shrink(),
    );
  }
}
