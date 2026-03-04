import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/regex_template.dart';
import 'templates_provider.dart';

class TemplatesScreen extends ConsumerStatefulWidget {
  const TemplatesScreen({super.key});

  @override
  ConsumerState<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends ConsumerState<TemplatesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(templatesProvider);
    final notifier = ref.read(templatesProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Templates'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: notifier.refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search templates...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          notifier.setSearchQuery('');
                        },
                      )
                    : null,
                isDense: true,
              ),
              onChanged: notifier.setSearchQuery,
            ),
          ),

          // Category filter
          if (state.categories.isNotEmpty)
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: state.selectedCategory == null,
                    onSelected: (_) => notifier.setCategory(null),
                  ),
                  const SizedBox(width: 8),
                  ...state.categories.map((category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(_formatCategory(category)),
                          selected: state.selectedCategory == category,
                          onSelected: (_) => notifier.setCategory(category),
                        ),
                      )),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // Templates list
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.filteredTemplates.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.library_books,
                              size: 64,
                              color: Theme.of(context).disabledColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              state.searchQuery.isNotEmpty
                                  ? 'No matching templates'
                                  : 'No templates available',
                              style: TextStyle(
                                color: Theme.of(context).disabledColor,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: state.filteredTemplates.length,
                        itemBuilder: (context, index) {
                          final template = state.filteredTemplates[index];
                          return _TemplateListItem(
                            template: template,
                            onAddToRules: () async {
                              await notifier.addTemplateToRules(template);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${template.name} added to rules',
                                    ),
                                  ),
                                );
                              }
                            },
                            onDelete: template.isBuiltIn
                                ? null
                                : () => notifier.deleteTemplate(template.id!),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTemplateEditor(context, ref, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatCategory(String category) {
    return category[0].toUpperCase() + category.substring(1);
  }

  void _showTemplateEditor(
    BuildContext context,
    WidgetRef ref,
    RegexTemplate? template,
  ) {
    showDialog(
      context: context,
      builder: (context) => _TemplateEditorDialog(
        template: template,
        onSave: (newTemplate) async {
          final notifier = ref.read(templatesProvider.notifier);
          if (template == null) {
            await notifier.createTemplate(newTemplate);
          } else {
            await notifier.updateTemplate(newTemplate);
          }
        },
      ),
    );
  }
}

class _TemplateListItem extends StatelessWidget {
  final RegexTemplate template;
  final VoidCallback onAddToRules;
  final VoidCallback? onDelete;

  const _TemplateListItem({
    required this.template,
    required this.onAddToRules,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        title: Row(
          children: [
            Expanded(child: Text(template.name)),
            if (template.isBuiltIn)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Built-in',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (template.description != null)
              Text(
                template.description!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 4),
            Text(
              'Pattern: ${template.pattern}',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (template.replacement.isNotEmpty)
              Text(
                'Replace: ${template.replacement}',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: onAddToRules,
              tooltip: 'Add to rules',
            ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
                tooltip: 'Delete',
              ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }
}

class _TemplateEditorDialog extends StatefulWidget {
  final RegexTemplate? template;
  final ValueChanged<RegexTemplate> onSave;

  const _TemplateEditorDialog({
    this.template,
    required this.onSave,
  });

  @override
  State<_TemplateEditorDialog> createState() => _TemplateEditorDialogState();
}

class _TemplateEditorDialogState extends State<_TemplateEditorDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _patternController;
  late final TextEditingController _replacementController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _categoryController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.template?.name ?? '');
    _patternController =
        TextEditingController(text: widget.template?.pattern ?? '');
    _replacementController =
        TextEditingController(text: widget.template?.replacement ?? '');
    _descriptionController =
        TextEditingController(text: widget.template?.description ?? '');
    _categoryController =
        TextEditingController(text: widget.template?.category ?? 'general');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _patternController.dispose();
    _replacementController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameController.text.isEmpty || _patternController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and pattern are required')),
      );
      return;
    }

    final now = DateTime.now();
    final template = RegexTemplate(
      id: widget.template?.id,
      name: _nameController.text,
      pattern: _patternController.text,
      replacement: _replacementController.text,
      description: _descriptionController.text.isEmpty
          ? null
          : _descriptionController.text,
      category: _categoryController.text.isEmpty
          ? 'general'
          : _categoryController.text.toLowerCase(),
      isBuiltIn: false,
      createdAt: widget.template?.createdAt ?? now,
      updatedAt: now,
    );

    widget.onSave(template);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.template == null ? 'New Template' : 'Edit Template'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _patternController,
              decoration: const InputDecoration(labelText: 'Pattern (regex)'),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _replacementController,
              decoration: const InputDecoration(labelText: 'Replacement'),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _categoryController,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
