import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../models/replacement_rule.dart' as model;
import '../models/rule_group.dart' as model;

final rulesRepositoryProvider = Provider<RulesRepository>((ref) {
  return RulesRepository(ref.watch(databaseProvider));
});

final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

class RulesRepository {
  final AppDatabase _db;

  RulesRepository(this._db);

  // Rule operations
  Stream<List<model.ReplacementRule>> watchAllRules() {
    return _db.rulesDao.watchAllRules().map(
          (rules) => rules.map(_ruleToModel).toList(),
        );
  }

  Future<List<model.ReplacementRule>> getAllRules() async {
    final rules = await _db.rulesDao.getAllRules();
    return rules.map(_ruleToModel).toList();
  }

  Stream<List<model.ReplacementRule>> watchEnabledRules() {
    return _db.rulesDao.watchEnabledRules().map(
          (rules) => rules.map(_ruleToModel).toList(),
        );
  }

  Future<List<model.ReplacementRule>> getEnabledRules() async {
    final rules = await _db.rulesDao.getEnabledRules();
    return rules.map(_ruleToModel).toList();
  }

  Future<model.ReplacementRule?> getRuleById(int id) async {
    final rule = await _db.rulesDao.getRuleById(id);
    return rule != null ? _ruleToModel(rule) : null;
  }

  Future<int> createRule(model.ReplacementRule rule) {
    return _db.rulesDao.insertRule(RulesCompanion.insert(
      name: rule.name,
      pattern: rule.pattern,
      replacement: rule.replacement,
      flags: Value(rule.flags),
      groupId: Value(rule.groupId),
      sortOrder: Value(rule.sortOrder),
      isEnabled: Value(rule.isEnabled),
      createdAt: rule.createdAt,
      updatedAt: rule.updatedAt,
    ));
  }

  Future<void> updateRule(model.ReplacementRule rule) async {
    if (rule.id == null) return;
    await _db.rulesDao.updateRule(Rule(
      id: rule.id!,
      name: rule.name,
      pattern: rule.pattern,
      replacement: rule.replacement,
      flags: rule.flags,
      groupId: rule.groupId,
      sortOrder: rule.sortOrder,
      isEnabled: rule.isEnabled,
      createdAt: rule.createdAt,
      updatedAt: DateTime.now(),
    ));
  }

  Future<void> deleteRule(int id) {
    return _db.rulesDao.deleteRule(id);
  }

  Future<void> updateRuleOrder(List<int> ruleIds) {
    return _db.rulesDao.updateRuleOrder(ruleIds);
  }

  Future<void> toggleRuleEnabled(int id, bool enabled) {
    return _db.rulesDao.toggleRuleEnabled(id, enabled);
  }

  // Group operations
  Stream<List<model.RuleGroup>> watchAllGroups() {
    return _db.rulesDao.watchAllGroups().map(
          (groups) => groups.map(_groupToModel).toList(),
        );
  }

  Future<List<model.RuleGroup>> getAllGroups() async {
    final groups = await _db.rulesDao.getAllGroups();
    return groups.map(_groupToModel).toList();
  }

  Future<model.RuleGroup?> getGroupById(int id) async {
    final group = await _db.rulesDao.getGroupById(id);
    return group != null ? _groupToModel(group) : null;
  }

  Future<int> createGroup(model.RuleGroup group) {
    return _db.rulesDao.insertGroup(RuleGroupsCompanion.insert(
      name: group.name,
      description: Value(group.description),
      sortOrder: Value(group.sortOrder),
      isExpanded: Value(group.isExpanded),
      createdAt: group.createdAt,
      updatedAt: group.updatedAt,
    ));
  }

  Future<void> updateGroup(model.RuleGroup group) async {
    if (group.id == null) return;
    await _db.rulesDao.updateGroup(RuleGroup(
      id: group.id!,
      name: group.name,
      description: group.description,
      sortOrder: group.sortOrder,
      isExpanded: group.isExpanded,
      createdAt: group.createdAt,
      updatedAt: DateTime.now(),
    ));
  }

  Future<void> deleteGroup(int id) {
    return _db.rulesDao.deleteGroup(id);
  }

  Future<void> updateGroupOrder(List<int> groupIds) {
    return _db.rulesDao.updateGroupOrder(groupIds);
  }

  Future<void> toggleGroupExpanded(int id, bool expanded) {
    return _db.rulesDao.toggleGroupExpanded(id, expanded);
  }

  // Helpers
  model.ReplacementRule _ruleToModel(Rule rule) {
    return model.ReplacementRule(
      id: rule.id,
      name: rule.name,
      pattern: rule.pattern,
      replacement: rule.replacement,
      flags: rule.flags,
      groupId: rule.groupId,
      sortOrder: rule.sortOrder,
      isEnabled: rule.isEnabled,
      createdAt: rule.createdAt,
      updatedAt: rule.updatedAt,
    );
  }

  model.RuleGroup _groupToModel(RuleGroup group) {
    return model.RuleGroup(
      id: group.id,
      name: group.name,
      description: group.description,
      sortOrder: group.sortOrder,
      isExpanded: group.isExpanded,
      createdAt: group.createdAt,
      updatedAt: group.updatedAt,
    );
  }
}
