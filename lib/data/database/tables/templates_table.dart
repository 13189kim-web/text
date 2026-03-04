import 'package:drift/drift.dart';

class RegexTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get pattern => text()();
  TextColumn get replacement => text()();
  TextColumn get description => text().nullable()();
  TextColumn get category => text().withDefault(const Constant('general'))();
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}
