import 'package:donezo/checklists/checklists.dart';
import 'package:donezo/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateChecklistPage extends ConsumerStatefulWidget {
  const CreateChecklistPage({super.key});

  @override
  ConsumerState<CreateChecklistPage> createState() =>
      _CreateChecklistPageState();
}

class _CreateChecklistPageState extends ConsumerState<CreateChecklistPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _itemsController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _itemsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await ref
        .read(checklistsControllerProvider.notifier)
        .createChecklist(
          title: _titleController.text,
          rawItemsText: _itemsController.text,
        );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSaving = ref.watch(checklistsControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.createChecklistTitle)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.checklistTitleLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.checklistTitleRequired;
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _itemsController,
                minLines: 10,
                maxLines: 18,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  alignLabelWithHint: true,
                  labelText: l10n.checklistItemsLabel,
                  helperMaxLines: 6,
                  helperText: l10n.checklistItemsHelper,
                  hintText: l10n.checklistItemsHint,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  final items = ref
                      .read(checklistItemParserProvider)
                      .parse(value ?? '');
                  if (items.isEmpty) {
                    return l10n.checklistItemsRequired;
                  }

                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isSaving ? null : _save,
                child: Text(l10n.saveChecklistAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
