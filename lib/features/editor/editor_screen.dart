import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/file_utils.dart';
import '../../shared/widgets/app_drawer.dart';
import '../find_replace/find_replace_panel.dart';
import 'controllers/editor_controller.dart';
import 'editor_provider.dart';
import 'widgets/editor_toolbar.dart';
import 'widgets/line_number_widget.dart';

class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final ScrollController _editorScrollController = ScrollController();
  final ScrollController _lineNumberScrollController = ScrollController();
  bool _showFindReplace = false;

  @override
  void initState() {
    super.initState();
    _editorScrollController.addListener(_syncScroll);
  }

  @override
  void dispose() {
    _editorScrollController.removeListener(_syncScroll);
    _editorScrollController.dispose();
    _lineNumberScrollController.dispose();
    super.dispose();
  }

  void _syncScroll() {
    if (_lineNumberScrollController.hasClients) {
      _lineNumberScrollController.jumpTo(_editorScrollController.offset);
    }
  }

  void _toggleFindReplace() {
    setState(() {
      _showFindReplace = !_showFindReplace;
    });
  }

  @override
  Widget build(BuildContext context) {
    final editorController = ref.watch(editorControllerProvider);
    final editorState = ref.watch(editorStateProvider);
    final editorNotifier = ref.read(editorStateProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          editorState.fileName ?? '문서 수정기',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          if (editorController.hasUnsavedChanges)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Modified',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'new':
                  _showNewFileDialog(context, editorController, editorNotifier);
                  break;
                case 'saveAs':
                  editorNotifier.saveFileAs();
                  break;
                case 'settings':
                  Navigator.pushNamed(context, '/settings');
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'new', child: Text('New')),
              const PopupMenuItem(value: 'saveAs', child: Text('Save As')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'settings', child: Text('Settings')),
            ],
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Toolbar
          EditorToolbar(
            canUndo: editorController.canUndo,
            canRedo: editorController.canRedo,
            hasText: editorController.text.isNotEmpty,
            onUndo: editorController.undo,
            onRedo: editorController.redo,
            onFind: _toggleFindReplace,
            onBatchReplace: () => Navigator.pushNamed(context, '/batch-replace'),
            onJosaCorrection: () =>
                Navigator.pushNamed(context, '/josa-correction'),
            onOpenFile: editorNotifier.openFile,
            onSaveFile: editorNotifier.saveFile,
            onShare: editorNotifier.shareText,
          ),

          // Error message
          if (editorState.error != null)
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
                      editorState.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: editorNotifier.clearError,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

          // Find/Replace panel
          if (_showFindReplace)
            FindReplacePanel(
              onClose: _toggleFindReplace,
            ),

          // Editor
          Expanded(
            child: editorState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Line numbers
                      ListenableBuilder(
                        listenable: editorController,
                        builder: (context, _) {
                          return LineNumberWidget(
                            lineCount: editorController.lineCount,
                            scrollController: _lineNumberScrollController,
                            currentLine: editorController.cursorPosition >= 0
                                ? editorController
                                    .getLineNumber(editorController.cursorPosition)
                                : null,
                          );
                        },
                      ),

                      // Divider
                      Container(
                        width: 1,
                        color: Theme.of(context).dividerColor,
                      ),

                      // Text editor
                      Expanded(
                        child: _buildEditor(
                          context,
                          editorController,
                          editorState,
                        ),
                      ),
                    ],
                  ),
          ),

          // Status bar
          _buildStatusBar(context, editorController, editorState),
        ],
      ),
    );
  }

  Widget _buildEditor(
    BuildContext context,
    EditorController controller,
    EditorState state,
  ) {
    return TextField(
      controller: controller.textController,
      focusNode: controller.focusNode,
      scrollController: _editorScrollController,
      maxLines: null,
      expands: true,
      textAlignVertical: TextAlignVertical.top,
      style: AppTheme.editorTextStyle,
      decoration: const InputDecoration(
        border: InputBorder.none,
        contentPadding: EdgeInsets.all(8),
        hintText: 'Enter or paste text here...',
      ),
    );
  }

  Widget _buildStatusBar(
    BuildContext context,
    EditorController controller,
    EditorState state,
  ) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 1,
          ),
        ),
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final text = controller.text;
          final lines = controller.lineCount;
          final chars = text.length;
          final position = controller.cursorPosition;
          final lineCol = position >= 0
              ? 'Ln ${controller.getLineNumber(position)}'
              : '';

          return Row(
            children: [
              Text(
                '$lines lines, $chars chars',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Spacer(),
              Text(
                lineCol,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (state.fileType != FileType.text) ...[
                const SizedBox(width: 16),
                Text(
                  state.fileType.name.toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _showNewFileDialog(
    BuildContext context,
    EditorController controller,
    EditorNotifier notifier,
  ) {
    if (!controller.hasUnsavedChanges) {
      notifier.newFile();
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unsaved Changes'),
        content: const Text(
          'You have unsaved changes. Do you want to save before creating a new file?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              notifier.newFile();
            },
            child: const Text('Discard'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await notifier.saveFile();
              notifier.newFile();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
