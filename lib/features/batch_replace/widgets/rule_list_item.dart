import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../../data/models/replacement_rule.dart';

class RuleListItem extends StatelessWidget {
  final ReplacementRule rule;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleEnabled;

  const RuleListItem({
    super.key,
    required this.rule,
    this.isSelected = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onToggleEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(rule.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onEdit?.call(),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            icon: Icons.edit,
            label: 'Edit',
          ),
          SlidableAction(
            onPressed: (_) => onDelete?.call(),
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
            icon: Icons.delete,
            label: 'Delete',
          ),
        ],
      ),
      child: ListTile(
        leading: Checkbox(
          value: isSelected,
          onChanged: (_) => onTap?.call(),
        ),
        title: Text(
          rule.name,
          style: TextStyle(
            decoration: rule.isEnabled ? null : TextDecoration.lineThrough,
            color: rule.isEnabled ? null : Theme.of(context).disabledColor,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pattern: ${rule.pattern}',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: rule.isValidPattern
                    ? null
                    : Theme.of(context).colorScheme.error,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Replace: ${rule.replacement.isEmpty ? "(empty)" : rule.replacement}',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!rule.isValidPattern)
              Tooltip(
                message: rule.patternError ?? 'Invalid pattern',
                child: Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                  size: 20,
                ),
              ),
            IconButton(
              icon: Icon(
                rule.isEnabled
                    ? Icons.visibility
                    : Icons.visibility_off,
                size: 20,
              ),
              onPressed: onToggleEnabled,
              tooltip: rule.isEnabled ? 'Disable' : 'Enable',
            ),
            const Icon(Icons.drag_handle),
          ],
        ),
        onTap: onTap,
        isThreeLine: true,
      ),
    );
  }
}
