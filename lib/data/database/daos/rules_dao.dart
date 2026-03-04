import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/rules_table.dart';
import '../tables/rule_groups_table.dart';

part 'rules_dao.g.dart';

@DriftAccessor(tables: [Rules, RuleGroups])
class RulesDao extends DatabaseAccessor<AppDatabase> with _$RulesDaoMixin {
  RulesDao(super.db);

  // Rule operations
  Future<List<Rule>> getAllRules() => select(rules).get();

  Stream<List<Rule>> watchAllRules() {
    return (select(rules)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Future<List<Rule>> getRulesByGroup(int groupId) {
    return (select(rules)
          ..where((t) => t.groupId.equals(groupId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Stream<List<Rule>> watchRulesByGroup(int groupId) {
    return (select(rules)
          ..where((t) => t.groupId.equals(groupId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Future<List<Rule>> getEnabledRules() {
    return (select(rules)
          ..where((t) => t.isEnabled.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Stream<List<Rule>> watchEnabledRules() {
    return (select(rules)
          ..where((t) => t.isEnabled.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Future<Rule?> getRuleById(int id) {
    return (select(rules)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertRule(RulesCompanion rule) => into(rules).insert(rule);

  Future<bool> updateRule(Rule rule) => update(rules).replace(rule);

  Future<int> deleteRule(int id) {
    return (delete(rules)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateRuleOrder(List<int> ruleIds) async {
    await transaction(() async {
      for (int i = 0; i < ruleIds.length; i++) {
        await (update(rules)..where((t) => t.id.equals(ruleIds[i])))
            .write(RulesCompanion(sortOrder: Value(i)));
      }
    });
  }

  Future<void> toggleRuleEnabled(int id, bool enabled) {
    return (update(rules)..where((t) => t.id.equals(id)))
        .write(RulesCompanion(isEnabled: Value(enabled)));
  }

  // Rule group operations
  Future<List<RuleGroup>> getAllGroups() {
    return (select(ruleGroups)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Stream<List<RuleGroup>> watchAllGroups() {
    return (select(ruleGroups)..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Future<RuleGroup?> getGroupById(int id) {
    return (select(ruleGroups)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertGroup(RuleGroupsCompanion group) {
    return into(ruleGroups).insert(group);
  }

  Future<bool> updateGroup(RuleGroup group) {
    return update(ruleGroups).replace(group);
  }

  Future<int> deleteGroup(int id) async {
    // First, remove group reference from rules
    await (update(rules)..where((t) => t.groupId.equals(id)))
        .write(const RulesCompanion(groupId: Value(null)));
    // Then delete the group
    return (delete(ruleGroups)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateGroupOrder(List<int> groupIds) async {
    await transaction(() async {
      for (int i = 0; i < groupIds.length; i++) {
        await (update(ruleGroups)..where((t) => t.id.equals(groupIds[i])))
            .write(RuleGroupsCompanion(sortOrder: Value(i)));
      }
    });
  }

  Future<void> toggleGroupExpanded(int id, bool expanded) {
    return (update(ruleGroups)..where((t) => t.id.equals(id)))
        .write(RuleGroupsCompanion(isExpanded: Value(expanded)));
  }

  // Combined queries
  Future<Map<RuleGroup?, List<Rule>>> getRulesGrouped() async {
    final allRules = await getAllRules();
    final allGroups = await getAllGroups();

    final result = <RuleGroup?, List<Rule>>{};

    // Rules without group
    final ungroupedRules =
        allRules.where((r) => r.groupId == null).toList();
    if (ungroupedRules.isNotEmpty) {
      result[null] = ungroupedRules;
    }

    // Rules with groups
    for (final group in allGroups) {
      final groupRules =
          allRules.where((r) => r.groupId == group.id).toList();
      result[group] = groupRules;
    }

    return result;
  }
}
