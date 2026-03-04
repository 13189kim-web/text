import 'package:flutter/material.dart';

class UndoAction {
  final String previousText;
  final int previousCursorPosition;
  final String newText;
  final int newCursorPosition;
  final DateTime timestamp;

  const UndoAction({
    required this.previousText,
    required this.previousCursorPosition,
    required this.newText,
    required this.newCursorPosition,
    required this.timestamp,
  });
}

class EditorController extends ChangeNotifier {
  final TextEditingController textController;
  final FocusNode focusNode;

  final List<UndoAction> _undoStack = [];
  final List<UndoAction> _redoStack = [];
  static const int _maxUndoStackSize = 100;

  String _lastSavedText = '';
  bool _isUndoRedoAction = false;

  EditorController()
      : textController = TextEditingController(),
        focusNode = FocusNode() {
    textController.addListener(_onTextChanged);
  }

  String get text => textController.text;
  set text(String value) {
    _isUndoRedoAction = true;
    textController.text = value;
    _isUndoRedoAction = false;
  }

  int get cursorPosition => textController.selection.baseOffset;
  TextSelection get selection => textController.selection;

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;
  bool get hasUnsavedChanges => text != _lastSavedText;

  int get lineCount => '\n'.allMatches(text).length + 1;

  void _onTextChanged() {
    if (_isUndoRedoAction) return;

    // Add to undo stack
    if (_undoStack.isEmpty || _undoStack.last.newText != text) {
      final previousText =
          _undoStack.isEmpty ? '' : _undoStack.last.newText;
      final previousCursor =
          _undoStack.isEmpty ? 0 : _undoStack.last.newCursorPosition;

      _undoStack.add(UndoAction(
        previousText: previousText,
        previousCursorPosition: previousCursor,
        newText: text,
        newCursorPosition: cursorPosition,
        timestamp: DateTime.now(),
      ));

      // Limit stack size
      if (_undoStack.length > _maxUndoStackSize) {
        _undoStack.removeAt(0);
      }

      // Clear redo stack on new edit
      _redoStack.clear();
    }

    notifyListeners();
  }

  void undo() {
    if (!canUndo) return;

    final action = _undoStack.removeLast();
    _redoStack.add(action);

    _isUndoRedoAction = true;
    textController.text = action.previousText;
    textController.selection = TextSelection.collapsed(
      offset: action.previousCursorPosition.clamp(0, action.previousText.length),
    );
    _isUndoRedoAction = false;

    notifyListeners();
  }

  void redo() {
    if (!canRedo) return;

    final action = _redoStack.removeLast();
    _undoStack.add(action);

    _isUndoRedoAction = true;
    textController.text = action.newText;
    textController.selection = TextSelection.collapsed(
      offset: action.newCursorPosition.clamp(0, action.newText.length),
    );
    _isUndoRedoAction = false;

    notifyListeners();
  }

  void markAsSaved() {
    _lastSavedText = text;
    notifyListeners();
  }

  void clear() {
    _undoStack.clear();
    _redoStack.clear();
    _lastSavedText = '';
    textController.clear();
    notifyListeners();
  }

  void setText(String newText, {bool clearHistory = false}) {
    if (clearHistory) {
      _undoStack.clear();
      _redoStack.clear();
    }

    _isUndoRedoAction = true;
    textController.text = newText;
    textController.selection = const TextSelection.collapsed(offset: 0);
    _isUndoRedoAction = false;

    if (clearHistory) {
      _lastSavedText = newText;
    }

    notifyListeners();
  }

  void insertText(String insertedText) {
    final selection = textController.selection;
    final currentText = text;

    final newText = currentText.substring(0, selection.start) +
        insertedText +
        currentText.substring(selection.end);

    textController.text = newText;
    textController.selection = TextSelection.collapsed(
      offset: selection.start + insertedText.length,
    );
  }

  void replaceSelection(String replacement) {
    final selection = textController.selection;
    if (!selection.isValid) return;

    insertText(replacement);
  }

  void selectAll() {
    textController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: text.length,
    );
  }

  int getLineNumber(int position) {
    if (position < 0 || position > text.length) return 1;
    return '\n'.allMatches(text.substring(0, position)).length + 1;
  }

  ({int start, int end}) getLineRange(int lineNumber) {
    final lines = text.split('\n');
    if (lineNumber < 1 || lineNumber > lines.length) {
      return (start: 0, end: 0);
    }

    int start = 0;
    for (int i = 0; i < lineNumber - 1; i++) {
      start += lines[i].length + 1;
    }

    final end = start + lines[lineNumber - 1].length;
    return (start: start, end: end);
  }

  void goToLine(int lineNumber) {
    final range = getLineRange(lineNumber);
    textController.selection = TextSelection.collapsed(offset: range.start);
    focusNode.requestFocus();
  }

  @override
  void dispose() {
    textController.removeListener(_onTextChanged);
    textController.dispose();
    focusNode.dispose();
    super.dispose();
  }
}
