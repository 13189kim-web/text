import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'batch_replace_provider.dart';
import 'widgets/diff_preview_widget.dart';
import 'widgets/rule_editor_dialog.dart';
import 'widgets/rule_list_item.dart';

class BatchReplaceScreen extends ConsumerWidget {
  const BatchReplaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(batchReplaceProvider);
    final notifier = ref.read(batchReplaceProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Batch Replace'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: notifier.refresh,
            tooltip: 'Refresh rules',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'selectAll':
                  notifier.selectAllRules();
                  break;
                case 'deselectAll':
                  notifier.deselectAllRules();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'selectAll',
                child: Text('Select All'),
              ),
              const PopupMenuItem(
                value: 'deselectAll',
                child: Text('Deselect All'),
              ),
            ],
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Error message
                if (state.error != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Theme.of(context).colorScheme.error,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.error!,
                            style: TextStyle(
                              color:
                                  Theme.of(context).colorScheme.onErrorContainer,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: notifier.clearError,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),

                // Rules list
                Expanded(
                  flex: 2,
                  child: state.rules.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.rule,
                                size: 64,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              const Text('No replacement rules'),
                              const SizedBox(height: 8),
                              FilledButton.icon(
                                onPressed: () => _showRuleEditor(
                                    context, ref, null),
                                icon: const Icon(Icons.add),
                                label: const Text('Add Rule'),
                              ),
                            ],
                          ),
                        )
                      : ReorderableListView.builder(
                          itemCount: state.rules.length,
                          onReorder: (oldIndex, newIndex) {
                            if (newIndex > oldIndex) newIndex--;
                            final ruleIds = state.rules.map((r) => r.id!).toList();
                            final id = ruleIds.removeAt(oldIndex);
                            ruleIds.insert(newIndex, id);
                            notifier.reorderRules(ruleIds);
                          },
                          itemBuilder: (context, index) {
                            final rule = state.rules[index];
                            return RuleListItem(
                              key: ValueKey(rule.id),
                              rule: rule,
                              isSelected: state.selectedRules.contains(rule),
                              onTap: () => notifier.toggleRuleSelection(rule),
                              onEdit: () =>
                                  _showRuleEditor(context, ref, rule),
                              onDelete: () =>
                                  _showDeleteConfirmation(context, ref, rule),
                              onToggleEnabled: () async {
                                final updated = rule.copyWith(
                                  isEnabled: !rule.isEnabled,
                                  updatedAt: DateTime.now(),
                                );
                                await notifier.updateRule(updated);
                              },
                            );
                          },
                        ),
                ),

                // Divider with preview button
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    border: Border(
                      top: BorderSide(color: Theme.of(context).dividerColor),
                      bottom: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${state.selectedRules.length} rules selected',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Spacer(),
                      if (state.hasPreview)
                        Text(
                          '${state.totalReplacements} replacements',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      const SizedBox(width: 8),
                      FilledButton.tonal(
                        onPressed: state.selectedRules.isNotEmpty
                            ? notifier.generatePreview
                            : null,
                        child: const Text('Preview'),
                      ),
                    ],
                  ),
                ),

                // Preview panel
                Expanded(
                  flex: 3,
                  child: state.hasPreview
                      ? Column(
                          children: [
                            Expanded(
                              child: DiffPreviewWidget(diff: state.diffResult!),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: notifier.clearPreview,
                                      child: const Text('Cancel'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: state.hasChanges
                                          ? () async {
                                              await notifier.applyChanges();
                                              if (context.mounted) {
                                                Navigator.pop(context);
                                              }
                                            }
                                          : null,
                                      child: state.isApplying
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text('Apply'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : const Center(
                          child: Text(
                            'Select rules and click Preview to see changes',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showRuleEditor(context, ref, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showRuleEditor(
    BuildContext context,
    WidgetRef ref,
    dynamic rule,
  ) {
    showDialog(
      context: context,
      builder: (context) => RuleEditorDialog(
        rule: rule,
        onSave: (newRule) async {
          final notifier = ref.read(batchReplaceProvider.notifier);
          if (rule == null) {
            await notifier.createRule(newRule);
          } else {
            await notifier.updateRule(newRule);
          }
        },
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    dynamic rule,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Rule'),
        content: Text('Are you sure you want to delete "${rule.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(batchReplaceProvider.notifier).deleteRule(rule.id);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
