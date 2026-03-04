import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'find_replace_provider.dart';

class FindReplacePanel extends ConsumerStatefulWidget {
  final VoidCallback? onClose;

  const FindReplacePanel({
    super.key,
    this.onClose,
  });

  @override
  ConsumerState<FindReplacePanel> createState() => _FindReplacePanelState();
}

class _FindReplacePanelState extends ConsumerState<FindReplacePanel> {
  final _findController = TextEditingController();
  final _replaceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = ref.read(findReplaceProvider);
    _findController.text = state.findPattern;
    _replaceController.text = state.replaceText;
  }

  @override
  void dispose() {
    _findController.dispose();
    _replaceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(findReplaceProvider);
    final notifier = ref.read(findReplaceProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Find row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _findController,
                  decoration: InputDecoration(
                    hintText: 'Find (regex)',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    errorText: state.isValidPattern ? null : 'Invalid regex',
                    suffixIcon: state.hasMatches
                        ? Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Text(
                              '${state.currentMatchIndex + 1}/${state.matchCount}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          )
                        : null,
                    suffixIconConstraints: const BoxConstraints(
                      minHeight: 20,
                    ),
                  ),
                  onChanged: notifier.setFindPattern,
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.keyboard_arrow_up, size: 20),
                tooltip: 'Previous match',
                onPressed: state.hasMatches ? notifier.previousMatch : null,
              ),
              IconButton(
                icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                tooltip: 'Next match',
                onPressed: state.hasMatches ? notifier.nextMatch : null,
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                tooltip: 'Close',
                onPressed: () {
                  notifier.clear();
                  widget.onClose?.call();
                },
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Replace row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _replaceController,
                  decoration: const InputDecoration(
                    hintText: 'Replace',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onChanged: notifier.setReplaceText,
                ),
              ),
              const SizedBox(width: 4),
              TextButton(
                onPressed: state.canReplace ? notifier.replaceCurrent : null,
                child: const Text('Replace'),
              ),
              TextButton(
                onPressed: state.canReplace ? notifier.replaceAll : null,
                child: const Text('All'),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Flags row
          Row(
            children: [
              _FlagChip(
                label: 'Aa',
                tooltip: 'Case insensitive',
                selected: state.flags.caseInsensitive,
                onSelected: (_) => notifier.toggleCaseInsensitive(),
              ),
              const SizedBox(width: 4),
              _FlagChip(
                label: 'M',
                tooltip: 'Multiline (^ and \$ match line starts/ends)',
                selected: state.flags.multiline,
                onSelected: (_) => notifier.toggleMultiline(),
              ),
              const SizedBox(width: 4),
              _FlagChip(
                label: '.*',
                tooltip: 'Dot matches newline',
                selected: state.flags.dotAll,
                onSelected: (_) => notifier.toggleDotAll(),
              ),
              const Spacer(),
              if (state.patternError != null)
                Expanded(
                  child: Text(
                    state.patternError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlagChip extends StatelessWidget {
  final String label;
  final String tooltip;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  const _FlagChip({
    required this.label,
    required this.tooltip,
    required this.selected,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: selected,
        onSelected: onSelected,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
    );
  }
}
