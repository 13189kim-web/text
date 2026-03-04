import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/history_table.dart';

part 'history_dao.g.dart';

@DriftAccessor(tables: [ReplacementHistories])
class HistoryDao extends DatabaseAccessor<AppDatabase> with _$HistoryDaoMixin {
  HistoryDao(super.db);

  Future<List<ReplacementHistory>> getAllHistories() {
    return (select(replacementHistories)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Stream<List<ReplacementHistory>> watchAllHistories() {
    return (select(replacementHistories)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<List<ReplacementHistory>> getRecentHistories({int limit = 50}) {
    return (select(replacementHistories)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Stream<List<ReplacementHistory>> watchRecentHistories({int limit = 50}) {
    return (select(replacementHistories)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  Future<ReplacementHistory?> getHistoryById(int id) {
    return (select(replacementHistories)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertHistory(ReplacementHistoriesCompanion history) {
    return into(replacementHistories).insert(history);
  }

  Future<int> deleteHistory(int id) {
    return (delete(replacementHistories)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteAllHistories() {
    return delete(replacementHistories).go();
  }

  Future<int> deleteOldHistories({int keepCount = 100}) async {
    final histories = await getAllHistories();
    if (histories.length <= keepCount) return 0;

    final toDelete = histories.skip(keepCount).map((h) => h.id).toList();
    return (delete(replacementHistories)
          ..where((t) => t.id.isIn(toDelete)))
        .go();
  }

  Future<List<ReplacementHistory>> searchHistories(String query) {
    return (select(replacementHistories)
          ..where((t) =>
              t.originalText.contains(query) |
              t.resultText.contains(query) |
              t.description.contains(query))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }
}
