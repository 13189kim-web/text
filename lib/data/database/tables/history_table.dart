import 'package:drift/drift.dart';

class ReplacementHistories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get originalText => text()();
  TextColumn get resultText => text()();
  IntColumn get replacementCount => integer()();
  TextColumn get appliedRulesJson => text().nullable()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
