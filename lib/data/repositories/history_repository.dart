import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../models/replacement_history.dart' as model;
import 'rules_repository.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository(ref.watch(databaseProvider));
});

class HistoryRepository {
  final AppDatabase _db;

  HistoryRepository(this._db);

  Stream<List<model.ReplacementHistory>> watchAllHistories() {
    return _db.historyDao.watchAllHistories().map(
          (histories) => histories.map(_historyToModel).toList(),
        );
  }

  Future<List<model.ReplacementHistory>> getAllHistories() async {
    final histories = await _db.historyDao.getAllHistories();
    return histories.map(_historyToModel).toList();
  }

  Stream<List<model.ReplacementHistory>> watchRecentHistories({int limit = 50}) {
    return _db.historyDao.watchRecentHistories(limit: limit).map(
          (histories) => histories.map(_historyToModel).toList(),
        );
  }

  Future<List<model.ReplacementHistory>> getRecentHistories({int limit = 50}) async {
    final histories = await _db.historyDao.getRecentHistories(limit: limit);
    return histories.map(_historyToModel).toList();
  }

  Future<model.ReplacementHistory?> getHistoryById(int id) async {
    final history = await _db.historyDao.getHistoryById(id);
    return history != null ? _historyToModel(history) : null;
  }

  Future<int> createHistory(model.ReplacementHistory history) {
    return _db.historyDao.insertHistory(ReplacementHistoriesCompanion.insert(
      originalText: history.originalText,
      resultText: history.resultText,
      replacementCount: history.replacementCount,
      appliedRulesJson: Value(history.appliedRulesJson),
      description: Value(history.description),
      createdAt: history.createdAt,
    ));
  }

  Future<void> deleteHistory(int id) {
    return _db.historyDao.deleteHistory(id);
  }

  Future<void> deleteAllHistories() {
    return _db.historyDao.deleteAllHistories();
  }

  Future<void> cleanupOldHistories({int keepCount = 100}) {
    return _db.historyDao.deleteOldHistories(keepCount: keepCount);
  }

  Future<List<model.ReplacementHistory>> searchHistories(String query) async {
    final histories = await _db.historyDao.searchHistories(query);
    return histories.map(_historyToModel).toList();
  }

  model.ReplacementHistory _historyToModel(ReplacementHistory history) {
    return model.ReplacementHistory(
      id: history.id,
      originalText: history.originalText,
      resultText: history.resultText,
      replacementCount: history.replacementCount,
      appliedRulesJson: history.appliedRulesJson,
      description: history.description,
      createdAt: history.createdAt,
    );
  }
}
