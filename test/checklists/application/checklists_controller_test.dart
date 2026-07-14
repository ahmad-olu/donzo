import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/history/history.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_checklist_repository.dart';
import '../../helpers/fake_history_repository.dart';

void main() {
  group('ChecklistsController', () {
    test('does not create a checklist with empty parsed items', () async {
      final repository = FakeChecklistRepository();
      final container = ProviderContainer(
        overrides: [
          checklistRepositoryProvider.overrideWith((ref) => repository),
          historyRepositoryProvider.overrideWith(
            (ref) => FakeHistoryRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(checklistsControllerProvider.future);

      await container
          .read(checklistsControllerProvider.notifier)
          .createChecklist(title: 'Empty', rawItemsText: ' \n\n ');

      expect(repository.savedChecklists, isEmpty);
    });

    test('does not create a checklist with too many parsed items', () async {
      final repository = FakeChecklistRepository();
      final container = ProviderContainer(
        overrides: [
          checklistRepositoryProvider.overrideWith((ref) => repository),
          historyRepositoryProvider.overrideWith(
            (ref) => FakeHistoryRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(checklistsControllerProvider.future);

      await container
          .read(checklistsControllerProvider.notifier)
          .createChecklist(
            title: 'Too large',
            rawItemsText: _oversizedRawItemsText(),
          );

      expect(repository.savedChecklists, isEmpty);
    });

    test(
      'does not overwrite an existing checklist with empty parsed items',
      () async {
        final now = DateTime(2026, 7, 14);
        final repository = FakeChecklistRepository(
          initialChecklists: [
            Checklist(
              id: 'checklist-id',
              title: 'Pack bag',
              rawItemsText: 'Laptop\nCharger',
              createdAt: now,
              updatedAt: now,
              items: const [
                ChecklistItem(id: 'item-1', text: 'Laptop'),
                ChecklistItem(id: 'item-2', text: 'Charger'),
              ],
            ),
          ],
        );
        final container = ProviderContainer(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith(
              (ref) => FakeHistoryRepository(),
            ),
          ],
        );
        addTearDown(container.dispose);
        await container.read(checklistsControllerProvider.future);

        await container
            .read(checklistsControllerProvider.notifier)
            .updateChecklist(
              checklistId: 'checklist-id',
              title: 'Empty',
              rawItemsText: ' \n\n ',
              resetPolicy: const ResetPolicy.daily(),
              reminderTriggers: const [],
            );

        final checklist = repository.savedChecklists.single;
        expect(checklist.title, 'Pack bag');
        expect(checklist.rawItemsText, 'Laptop\nCharger');
        expect(checklist.items, hasLength(2));
        expect(checklist.resetPolicy.type, ResetPolicyType.manual);
      },
    );

    test(
      'does not overwrite an existing checklist with too many parsed items',
      () async {
        final now = DateTime(2026, 7, 14);
        final repository = FakeChecklistRepository(
          initialChecklists: [
            Checklist(
              id: 'checklist-id',
              title: 'Pack bag',
              rawItemsText: 'Laptop\nCharger',
              createdAt: now,
              updatedAt: now,
              items: const [
                ChecklistItem(id: 'item-1', text: 'Laptop'),
                ChecklistItem(id: 'item-2', text: 'Charger'),
              ],
            ),
          ],
        );
        final container = ProviderContainer(
          overrides: [
            checklistRepositoryProvider.overrideWith((ref) => repository),
            historyRepositoryProvider.overrideWith(
              (ref) => FakeHistoryRepository(),
            ),
          ],
        );
        addTearDown(container.dispose);
        await container.read(checklistsControllerProvider.future);

        await container
            .read(checklistsControllerProvider.notifier)
            .updateChecklist(
              checklistId: 'checklist-id',
              title: 'Too large',
              rawItemsText: _oversizedRawItemsText(),
              resetPolicy: const ResetPolicy.daily(),
              reminderTriggers: const [],
            );

        final checklist = repository.savedChecklists.single;
        expect(checklist.title, 'Pack bag');
        expect(checklist.rawItemsText, 'Laptop\nCharger');
        expect(checklist.items, hasLength(2));
        expect(checklist.resetPolicy.type, ResetPolicyType.manual);
      },
    );
  });
}

String _oversizedRawItemsText() {
  return List.generate(
    ChecklistItemParser.maxItemCount + 1,
    (index) => 'Item $index',
  ).join('\n');
}
