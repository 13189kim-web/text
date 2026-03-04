import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/korean_josa_utils.dart';
import '../../data/models/diff_result.dart';
import '../../data/models/replacement_history.dart';
import '../../data/repositories/history_repository.dart';
import '../editor/editor_provider.dart';

class JosaCorrectionState {
  final Set<JosaType> selectedTypes;
  final List<JosaCorrection> corrections;
  final String? previewText;
  final DiffResult? diffResult;
  final bool isScanning;
  final bool isApplying;
  final String? error;

  const JosaCorrectionState({
    this.selectedTypes = const {},
    this.corrections = const [],
    this.previewText,
    this.diffResult,
    this.isScanning = false,
    this.isApplying = false,
    this.error,
  });

  JosaCorrectionState copyWith({
    Set<JosaType>? selectedTypes,
    List<JosaCorrection>? corrections,
    String? previewText,
    DiffResult? diffResult,
    bool? isScanning,
    bool? isApplying,
    String? error,
  }) {
    return JosaCorrectionState(
      selectedTypes: selectedTypes ?? this.selectedTypes,
      corrections: corrections ?? this.corrections,
      previewText: previewText ?? this.previewText,
      diffResult: diffResult ?? this.diffResult,
      isScanning: isScanning ?? this.isScanning,
      isApplying: isApplying ?? this.isApplying,
      error: error,
    );
  }

  bool get hasPreview => previewText != null && diffResult != null;
  bool get hasCorrections => corrections.where((c) => c.needsCorrection).isNotEmpty;
  int get correctionCount => corrections.where((c) => c.needsCorrection).length;
}

class JosaCorrectionNotifier extends StateNotifier<JosaCorrectionState> {
  final Ref _ref;

  JosaCorrectionNotifier(this._ref)
      : super(JosaCorrectionState(
          selectedTypes: Set.from(JosaType.values),
        ));

  HistoryRepository get _historyRepo => _ref.read(historyRepositoryProvider);

  String get _text => _ref.read(editorControllerProvider).text;

  void toggleJosaType(JosaType type) {
    final types = Set<JosaType>.from(state.selectedTypes);
    if (types.contains(type)) {
      types.remove(type);
    } else {
      types.add(type);
    }
    state = state.copyWith(selectedTypes: types);
    // Clear preview when selection changes
    state = state.copyWith(
      corrections: [],
      previewText: null,
      diffResult: null,
    );
  }

  void selectAllTypes() {
    state = state.copyWith(selectedTypes: Set.from(JosaType.values));
  }

  void deselectAllTypes() {
    state = state.copyWith(selectedTypes: {});
  }

  Future<void> scan() async {
    if (state.selectedTypes.isEmpty || _text.isEmpty) {
      state = state.copyWith(
        error: state.selectedTypes.isEmpty
            ? 'No josa types selected'
            : 'No text to scan',
      );
      return;
    }

    state = state.copyWith(isScanning: true, error: null);

    try {
      final corrections = <JosaCorrection>[];

      for (final type in state.selectedTypes) {
        corrections.addAll(KoreanJosaUtils.findIncorrectJosa(_text, type));
      }

      // Sort by position
      corrections.sort((a, b) => a.startIndex.compareTo(b.startIndex));

      // Generate preview
      final previewText = KoreanJosaUtils.applyCorrections(_text, corrections);
      final diff = DiffResult.compute(_text, previewText);

      state = state.copyWith(
        corrections: corrections,
        previewText: previewText,
        diffResult: diff,
        isScanning: false,
      );
    } catch (e) {
      state = state.copyWith(
        isScanning: false,
        error: e.toString(),
      );
    }
  }

  Future<void> applyCorrections() async {
    if (!state.hasCorrections) return;

    state = state.copyWith(isApplying: true, error: null);

    try {
      final controller = _ref.read(editorControllerProvider);
      final originalText = _text;

      // Apply changes
      controller.textController.text = state.previewText!;

      // Save to history
      final appliedTypes =
          state.selectedTypes.map((t) => t.displayName).toList();
      await _historyRepo.createHistory(ReplacementHistory(
        originalText: originalText,
        resultText: state.previewText!,
        replacementCount: state.correctionCount,
        appliedRulesJson: jsonEncode({'josaTypes': appliedTypes}),
        description: 'Josa correction: ${state.correctionCount} fixes',
        createdAt: DateTime.now(),
      ));

      state = state.copyWith(
        isApplying: false,
        corrections: [],
        previewText: null,
        diffResult: null,
      );
    } catch (e) {
      state = state.copyWith(
        isApplying: false,
        error: e.toString(),
      );
    }
  }

  void clearPreview() {
    state = state.copyWith(
      corrections: [],
      previewText: null,
      diffResult: null,
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final josaCorrectionProvider =
    StateNotifierProvider<JosaCorrectionNotifier, JosaCorrectionState>((ref) {
  return JosaCorrectionNotifier(ref);
});
