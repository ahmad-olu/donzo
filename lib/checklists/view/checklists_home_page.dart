import 'package:donezo/l10n/l10n.dart';
import 'package:flutter/material.dart';

class ChecklistsHomePage extends StatelessWidget {
  const ChecklistsHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: const _EmptyChecklistState(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: l10n.createChecklistAction,
        child: const Icon(Icons.add),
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
