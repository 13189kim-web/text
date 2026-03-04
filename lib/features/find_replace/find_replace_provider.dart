import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/regex_utils.dart';
import '../editor/editor_provider.dart';

class FindReplaceState {
  final String findPattern;
  final String replaceText;
  final RegexFlags flags;
  final List<RegexMatch> matches;
  final int currentMatchIndex;
  final bool isValidPattern;
  final String? patternError;
  final bool isReplacing;

  const FindReplaceState({
    this.findPattern = '',
    this.replaceText = '',
    this.flags = const RegexFlags(),
    this.matches = const [],
    this.currentMatchIndex = -1,
    this.isValidPattern = true,
    this.patternError,
    this.isReplacing = false,
  });

  FindReplaceState copyWith({
    String? findPattern,
    String? replaceText,
    RegexFlags? flags,
    List<RegexMatch>? matches,
    int? currentMatchIndex,
    bool? isValidPattern,
    String? patternError,
    bool? isReplacing,
  }) {
    return FindReplaceState(
      findPattern: findPattern ?? this.findPattern,
      replaceText: replaceText ?? this.replaceText,
      flags: flags ?? this.flags,
      matches: matches ?? this.matches,
      currentMatchIndex: currentMatchIndex ?? this.currentMatchIndex,
      isValidPattern: isValidPattern ?? this.isValidPattern,
      patternError: patternError,
      isReplacing: isReplacing ?? this.isReplacing,
    );
  }

  int get matchCount => matches.length;
  bool get hasMatches => matches.isNotEmpty;
  bool get canReplace => hasMatches && isValidPattern;

  RegexMatch? get currentMatch {
    if (currentMatchIndex < 0 || currentMatchIndex >= matches.length) {
      return null;
    }
    return matches[currentMatchIndex];
  }
}

class FindReplaceNotifier extends StateNotifier<FindReplaceState> {
  final Ref _ref;

  FindReplaceNotifier(this._ref) : super(const FindReplaceState());

  String get _text => _ref.read(editorControllerProvider).text;

  void setFindPattern(String pattern) {
    state = state.copyWith(findPattern: pattern);
    _search();
  }

  void setReplaceText(String text) {
    state = state.copyWith(replaceText: text);
  }

  void toggleCaseInsensitive() {
    state = state.copyWith(
      flags: state.flags.copyWith(caseInsensitive: !state.flags.caseInsensitive),
    );
    _search();
  }

  void toggleMultiline() {
    state = state.copyWith(
      flags: state.flags.copyWith(multiline: !state.flags.multiline),
    );
    _search();
  }

  void toggleDotAll() {
    state = state.copyWith(
      flags: state.flags.copyWith(dotAll: !state.flags.dotAll),
    );
    _search();
  }

  void _search() {
    if (state.findPattern.isEmpty) {
      state = state.copyWith(
        matches: [],
        currentMatchIndex: -1,
        isValidPattern: true,
        patternError: null,
      );
      _updateEditorHighlights();
      return;
    }

    final result = RegexUtils.findMatches(_text, state.findPattern, state.flags);

    if (result.isValid) {
      state = state.copyWith(
        matches: result.matches,
        currentMatchIndex: result.matches.isNotEmpty ? 0 : -1,
        isValidPattern: true,
        patternError: null,
      );
    } else {
      state = state.copyWith(
        matches: [],
        currentMatchIndex: -1,
        isValidPattern: false,
        patternError: result.errorMessage,
      );
    }

    _updateEditorHighlights();
  }

  void _updateEditorHighlights() {
    final editorNotifier = _ref.read(editorStateProvider.notifier);
    editorNotifier.setHighlightedMatches(state.matches);
    editorNotifier.setCurrentMatchIndex(
      state.currentMatchIndex >= 0 ? state.currentMatchIndex : null,
    );
  }

  void nextMatch() {
    if (!state.hasMatches) return;

    int newIndex = state.currentMatchIndex + 1;
    if (newIndex >= state.matches.length) {
      newIndex = 0;
    }

    state = state.copyWith(currentMatchIndex: newIndex);
    _scrollToCurrentMatch();
    _updateEditorHighlights();
  }

  void previousMatch() {
    if (!state.hasMatches) return;

    int newIndex = state.currentMatchIndex - 1;
    if (newIndex < 0) {
      newIndex = state.matches.length - 1;
    }

    state = state.copyWith(currentMatchIndex: newIndex);
    _scrollToCurrentMatch();
    _updateEditorHighlights();
  }

  void _scrollToCurrentMatch() {
    final match = state.currentMatch;
    if (match == null) return;

    final controller = _ref.read(editorControllerProvider);
    controller.textController.selection = TextSelection(
      baseOffset: match.start,
      extentOffset: match.end,
    );
    controller.focusNode.requestFocus();
  }

  void replaceCurrent() {
    if (!state.canReplace || state.currentMatch == null) return;

    state = state.copyWith(isReplacing: true);

    final controller = _ref.read(editorControllerProvider);
    final result = RegexUtils.replaceSingle(
      _text,
      state.currentMatch!,
      state.replaceText,
      state.findPattern,
      state.flags,
    );

    controller.textController.text = result.text;

    // Re-search after replacement
    _search();

    state = state.copyWith(isReplacing: false);
  }

  void replaceAll() {
    if (!state.canReplace) return;

    state = state.copyWith(isReplacing: true);

    final controller = _ref.read(editorControllerProvider);
    final result = RegexUtils.replaceAll(
      _text,
      state.findPattern,
      state.replaceText,
      state.flags,
    );

    controller.textController.text = result.text;

    // Re-search after replacement
    _search();

    state = state.copyWith(isReplacing: false);
  }

  void clear() {
    state = const FindReplaceState();
    _ref.read(editorStateProvider.notifier).clearHighlights();
  }

  void refresh() {
    _search();
  }
}

final findReplaceProvider =
    StateNotifierProvider<FindReplaceNotifier, FindReplaceState>((ref) {
  return FindReplaceNotifier(ref);
});
