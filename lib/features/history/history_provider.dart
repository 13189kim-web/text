import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/replacement_history.dart';
import '../../data/repositories/history_repository.dart';
import '../editor/editor_provider.dart';

class HistoryState {
  final List<ReplacementHistory> histories;
  final bool isLoading;
  final String? error;

  const HistoryState({
    this.histories = const [],
    this.isLoading = false,
    this.error,
  });

  HistoryState copyWith({
    List<ReplacementHistory>? histories,
    bool? isLoading,
    String? error,
  }) {
    return HistoryState(
      histories: histories ?? this.histories,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class HistoryNotifier extends StateNotifier<HistoryState> {
  final Ref _ref;

  HistoryNotifier(this._ref) : super(const HistoryState()) {
    _loadHistories();
  }

  HistoryRepository get _historyRepo => _ref.read(historyRepositoryProvider);

  Future<void> _loadHistories() async {
    state = state.copyWith(isLoading: true);
    try {
      final histories = await _historyRepo.getRecentHistories(limit: 100);
      state = state.copyWith(histories: histories, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteHistory(int id) async {
    try {
      await _historyRepo.deleteHistory(id);
      await _loadHistories();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteAllHistories() async {
    try {
      await _historyRepo.deleteAllHistories();
      await _loadHistories();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> restoreHistory(ReplacementHistory history) async {
    final controller = _ref.read(editorControllerProvider);
    controller.setText(history.originalText, clearHistory: false);
  }

  void refresh() {
    _loadHistories();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final historyProvider =
    StateNotifierProvider<HistoryNotifier, HistoryState>((ref) {
  return HistoryNotifier(ref);
});
