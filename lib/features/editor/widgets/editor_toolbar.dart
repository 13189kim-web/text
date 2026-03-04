import 'package:flutter/material.dart';

class EditorToolbar extends StatelessWidget {
  final VoidCallback? onUndo;
  final VoidCallback? onRedo;
  final VoidCallback? onFind;
  final VoidCallback? onBatchReplace;
  final VoidCallback? onJosaCorrection;
  final VoidCallback? onOpenFile;
  final VoidCallback? onSaveFile;
  final VoidCallback? onShare;
  final bool canUndo;
  final bool canRedo;
  final bool hasText;

  const EditorToolbar({
    super.key,
    this.onUndo,
    this.onRedo,
    this.onFind,
    this.onBatchReplace,
    this.onJosaCorrection,
    this.onOpenFile,
    this.onSaveFile,
    this.onShare,
    this.canUndo = false,
    this.canRedo = false,
    this.hasText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // File operations
            IconButton(
              icon: const Icon(Icons.folder_open),
              tooltip: 'Open file',
              onPressed: onOpenFile,
            ),
            IconButton(
              icon: const Icon(Icons.save),
              tooltip: 'Save file',
              onPressed: hasText ? onSaveFile : null,
            ),
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Share',
              onPressed: hasText ? onShare : null,
            ),

            const VerticalDivider(width: 16, indent: 8, endIndent: 8),

            // Edit operations
            IconButton(
              icon: const Icon(Icons.undo),
              tooltip: 'Undo',
              onPressed: canUndo ? onUndo : null,
            ),
            IconButton(
              icon: const Icon(Icons.redo),
              tooltip: 'Redo',
              onPressed: canRedo ? onRedo : null,
            ),

            const VerticalDivider(width: 16, indent: 8, endIndent: 8),

            // Search/Replace operations
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Find & Replace',
              onPressed: hasText ? onFind : null,
            ),
            IconButton(
              icon: const Icon(Icons.find_replace),
              tooltip: 'Batch Replace',
              onPressed: hasText ? onBatchReplace : null,
            ),
            IconButton(
              icon: const Icon(Icons.spellcheck),
              tooltip: 'Josa Correction',
              onPressed: hasText ? onJosaCorrection : null,
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
