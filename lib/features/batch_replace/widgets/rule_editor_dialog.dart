import 'package:flutter/material.dart';
import '../../../core/utils/regex_utils.dart';
import '../../../data/models/replacement_rule.dart';

class RuleEditorDialog extends StatefulWidget {
  final ReplacementRule? rule;
  final ValueChanged<ReplacementRule> onSave;

  const RuleEditorDialog({
    super.key,
    this.rule,
    required this.onSave,
  });

  @override
  State<RuleEditorDialog> createState() => _RuleEditorDialogState();
}

class _RuleEditorDialogState extends State<RuleEditorDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _patternController;
  late final TextEditingController _replacementController;
  late RegexFlags _flags;
  String? _patternError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.rule?.name ?? '');
    _patternController = TextEditingController(text: widget.rule?.pattern ?? '');
    _replacementController =
        TextEditingController(text: widget.rule?.replacement ?? '');
    _flags = widget.rule?.regexFlags ?? const RegexFlags();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _patternController.dispose();
    _replacementController.dispose();
    super.dispose();
  }

  void _validatePattern(String pattern) {
    if (pattern.isEmpty) {
      setState(() => _patternError = null);
      return;
    }

    final result = RegexUtils.validatePattern(pattern);
    setState(() {
      _patternError = result.isValid ? null : result.errorMessage;
    });
  }

  void _save() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a name')),
      );
      return;
    }

    if (_patternController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a pattern')),
      );
      return;
    }

    if (_patternError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fix the invalid pattern')),
      );
      return;
    }

    final now = DateTime.now();
    final rule = ReplacementRule(
      id: widget.rule?.id,
      name: _nameController.text,
      pattern: _patternController.text,
      replacement: _replacementController.text,
      flags: _flags.toFlagString(),
      groupId: widget.rule?.groupId,
      sortOrder: widget.rule?.sortOrder ?? 0,
      isEnabled: widget.rule?.isEnabled ?? true,
      createdAt: widget.rule?.createdAt ?? now,
      updatedAt: now,
    );

    widget.onSave(rule);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.rule == null ? 'New Rule' : 'Edit Rule'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Enter rule name',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _patternController,
              decoration: InputDecoration(
                labelText: 'Pattern (regex)',
                hintText: r'e.g., \s{2,}',
                errorText: _patternError,
              ),
              onChanged: _validatePattern,
              maxLines: 2,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _replacementController,
              decoration: const InputDecoration(
                labelText: 'Replacement',
                hintText: r'e.g., (space) or $1',
              ),
              maxLines: 2,
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            const SizedBox(height: 16),
            const Text('Flags:'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('Case insensitive'),
                  selected: _flags.caseInsensitive,
                  onSelected: (v) {
                    setState(() {
                      _flags = _flags.copyWith(caseInsensitive: v);
                    });
                  },
                ),
                FilterChip(
                  label: const Text('Multiline'),
                  selected: _flags.multiline,
                  onSelected: (v) {
                    setState(() {
                      _flags = _flags.copyWith(multiline: v);
                    });
                  },
                ),
                FilterChip(
                  label: const Text('Dot all'),
                  selected: _flags.dotAll,
                  onSelected: (v) {
                    setState(() {
                      _flags = _flags.copyWith(dotAll: v);
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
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
