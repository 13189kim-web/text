import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/regex_utils.dart';
import '../../data/models/diff_result.dart';
import '../../data/models/replacement_history.dart';
import '../../data/models/replacement_rule.dart';
import '../../data/repositories/history_repository.dart';
import '../../data/repositories/rules_repository.dart';
import '../editor/editor_provider.dart';

class BatchReplaceState {
  final List<ReplacementRule> rules;
  final List<ReplacementRule> selectedRules;
  final String? previewText;
  final DiffResult? diffResult;
  final bool isLoading;
  final bool isApplying;
  final String? error;
  final int totalReplacements;

  const BatchReplaceState({
    this.rules = const [],
    this.selectedRules = const [],
    this.previewText,
    this.diffResult,
    this.isLoading = false,
    this.isApplying = false,
    this.error,
    this.totalReplacements = 0,
  });

  BatchReplaceState copyWith({
    List<ReplacementRule>? rules,
    List<ReplacementRule>? selectedRules,
    String? previewText,
    DiffResult? diffResult,
    bool? isLoading,
    bool? isApplying,
    String? error,
    int? totalReplacements,
  }) {
    return BatchReplaceState(
      rules: rules ?? this.rules,
      selectedRules: selectedRules ?? this.selectedRules,
      previewText: previewText ?? this.previewText,
      diffResult: diffResult ?? this.diffResult,
      isLoading: isLoading ?? this.isLoading,
      isApplying: isApplying ?? this.isApplying,
      error: error,
      totalReplacements: totalReplacements ?? this.totalReplacements,
    );
  }

  bool get hasPreview => previewText != null && diffResult != null;
  bool get hasChanges => diffResult?.hasChanges ?? false;
}

class BatchReplaceNotifier extends StateNotifier<BatchReplaceState> {
  final Ref _ref;

  BatchReplaceNotifier(this._ref) : super(const BatchReplaceState()) {
    _loadRules();
  }

  RulesRepository get _rulesRepo => _ref.read(rulesRepositoryProvider);
  HistoryRepository get _historyRepo => _ref.read(historyRepositoryProvider);

  String get _text => _ref.read(editorControllerProvider).text;

  Future<void> _loadRules() async {
    state = state.copyWith(isLoading: true);
    try {
      final rules = await _rulesRepo.getAllRules();
      final enabledRules = rules.where((r) => r.isEnabled).toList();
      state = state.copyWith(
        rules: rules,
        selectedRules: enabledRules,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void toggleRuleSelection(ReplacementRule rule) {
    final selected = List<ReplacementRule>.from(state.selectedRules);
    if (selected.contains(rule)) {
      selected.remove(rule);
    } else {
      selected.add(rule);
    }
    state = state.copyWith(selectedRules: selected);
    // Clear preview when selection changes
    state = state.copyWith(previewText: null, diffResult: null);
  }

  void selectAllRules() {
    state = state.copyWith(selectedRules: List.from(state.rules));
  }

  void deselectAllRules() {
    state = state.copyWith(selectedRules: []);
  }

  Future<void> createRule(ReplacementRule rule) async {
    try {
      await _rulesRepo.createRule(rule);
      await _loadRules();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateRule(ReplacementRule rule) async {
    try {
      await _rulesRepo.updateRule(rule);
      await _loadRules();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteRule(int id) async {
    try {
      await _rulesRepo.deleteRule(id);
      await _loadRules();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> reorderRules(List<int> ruleIds) async {
    try {
      await _rulesRepo.updateRuleOrder(ruleIds);
      await _loadRules();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> generatePreview() async {
    if (state.selectedRules.isEmpty || _text.isEmpty) {
      state = state.copyWith(
        previewText: null,
        diffResult: null,
        error: state.selectedRules.isEmpty
            ? 'No rules selected'
            : 'No text to process',
      );
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      String result = _text;
      int totalCount = 0;

      for (final rule in state.selectedRules) {
        final replaceResult = RegexUtils.replaceAll(
          result,
          rule.pattern,
          rule.replacement,
          rule.regexFlags,
        );
        result = replaceResult.text;
        totalCount += replaceResult.replacementCount;
      }

      final diff = DiffResult.compute(_text, result);

      state = state.copyWith(
        previewText: result,
        diffResult: diff,
        totalReplacements: totalCount,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> applyChanges() async {
    if (!state.hasChanges) return;

    state = state.copyWith(isApplying: true, error: null);

    try {
      final controller = _ref.read(editorControllerProvider);
      final originalText = _text;

      // Apply changes
      controller.textController.text = state.previewText!;

      // Save to history
      await _historyRepo.createHistory(ReplacementHistory(
        originalText: originalText,
        resultText: state.previewText!,
        replacementCount: state.totalReplacements,
        appliedRulesJson: jsonEncode(
          state.selectedRules.map((r) => r.toJson()).toList(),
        ),
        description: 'Batch replacement: ${state.selectedRules.length} rules',
        createdAt: DateTime.now(),
      ));

      state = state.copyWith(
        isApplying: false,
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
    state = state.copyWith(previewText: null, diffResult: null);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void refresh() {
    _loadRules();
  }
}

final batchReplaceProvider =
    StateNotifierProvider<BatchReplaceNotifier, BatchReplaceState>((ref) {
  return BatchReplaceNotifier(ref);
});
