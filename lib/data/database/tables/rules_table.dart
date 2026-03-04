import 'package:drift/drift.dart';
import 'rule_groups_table.dart';

class Rules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get pattern => text()();
  TextColumn get replacement => text()();
  TextColumn get flags => text().withDefault(const Constant('gm'))();
  IntColumn get groupId => integer().nullable().references(RuleGroups, #id)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}
