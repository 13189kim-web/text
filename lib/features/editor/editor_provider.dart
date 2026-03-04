import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/file_utils.dart';
import '../../core/utils/regex_utils.dart';
import 'controllers/editor_controller.dart';

final editorControllerProvider = ChangeNotifierProvider<EditorController>((ref) {
  return EditorController();
});

class EditorState {
  final String? filePath;
  final String? fileName;
  final FileType fileType;
  final bool isLoading;
  final String? error;
  final List<RegexMatch> highlightedMatches;
  final int? currentMatchIndex;

  const EditorState({
    this.filePath,
    this.fileName,
    this.fileType = FileType.text,
    this.isLoading = false,
    this.error,
    this.highlightedMatches = const [],
    this.currentMatchIndex,
  });

  EditorState copyWith({
    String? filePath,
    String? fileName,
    FileType? fileType,
    bool? isLoading,
    String? error,
    List<RegexMatch>? highlightedMatches,
    int? currentMatchIndex,
  }) {
    return EditorState(
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      highlightedMatches: highlightedMatches ?? this.highlightedMatches,
      currentMatchIndex: currentMatchIndex ?? this.currentMatchIndex,
    );
  }

  EditorState clearFile() {
    return const EditorState();
  }
}

class EditorNotifier extends StateNotifier<EditorState> {
  final EditorController _controller;

  EditorNotifier(this._controller) : super(const EditorState());

  EditorController get controller => _controller;

  Future<void> openFile() async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await FileUtils.pickFile();

    if (result.success && result.content != null) {
      _controller.setText(result.content!, clearHistory: true);
      state = state.copyWith(
        filePath: result.filePath,
        fileName: result.fileName,
        fileType: result.fileType,
        isLoading: false,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        error: result.errorMessage,
      );
    }
  }

  Future<void> saveFile() async {
    if (_controller.text.isEmpty) return;

    state = state.copyWith(isLoading: true, error: null);

    FileResult result;
    if (state.fileType == FileType.docx && state.filePath != null) {
      result = await FileUtils.saveDocx(
        state.filePath!,
        _controller.text,
        state.filePath,
      );
    } else {
      result = await FileUtils.saveFile(_controller.text, state.filePath);
    }

    if (result.success) {
      _controller.markAsSaved();
      state = state.copyWith(
        filePath: result.filePath,
        fileName: result.fileName,
        isLoading: false,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        error: result.errorMessage,
      );
    }
  }

  Future<void> saveFileAs() async {
    if (_controller.text.isEmpty) return;

    state = state.copyWith(isLoading: true, error: null);

    final result = await FileUtils.saveFileAs(_controller.text);

    if (result.success) {
      _controller.markAsSaved();
      state = state.copyWith(
        filePath: result.filePath,
        fileName: result.fileName,
        fileType: FileType.text,
        isLoading: false,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        error: result.errorMessage,
      );
    }
  }

  Future<void> shareText() async {
    if (_controller.text.isEmpty) return;
    await FileUtils.shareText(_controller.text, fileName: state.fileName);
  }

  void newFile() {
    _controller.clear();
    state = state.clearFile();
  }

  void setHighlightedMatches(List<RegexMatch> matches) {
    state = state.copyWith(highlightedMatches: matches, currentMatchIndex: null);
  }

  void setCurrentMatchIndex(int? index) {
    state = state.copyWith(currentMatchIndex: index);
  }

  void clearHighlights() {
    state = state.copyWith(highlightedMatches: [], currentMatchIndex: null);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final editorStateProvider =
    StateNotifierProvider<EditorNotifier, EditorState>((ref) {
  final controller = ref.watch(editorControllerProvider);
  return EditorNotifier(controller);
});
