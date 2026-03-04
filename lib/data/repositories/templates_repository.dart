import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../models/regex_template.dart' as model;
import 'rules_repository.dart';

final templatesRepositoryProvider = Provider<TemplatesRepository>((ref) {
  return TemplatesRepository(ref.watch(databaseProvider));
});

class TemplatesRepository {
  final AppDatabase _db;

  TemplatesRepository(this._db);

  Stream<List<model.RegexTemplate>> watchAllTemplates() {
    return _db.templatesDao.watchAllTemplates().map(
          (templates) => templates.map(_templateToModel).toList(),
        );
  }

  Future<List<model.RegexTemplate>> getAllTemplates() async {
    final templates = await _db.templatesDao.getAllTemplates();
    return templates.map(_templateToModel).toList();
  }

  Future<List<model.RegexTemplate>> getTemplatesByCategory(String category) async {
    final templates = await _db.templatesDao.getTemplatesByCategory(category);
    return templates.map(_templateToModel).toList();
  }

  Stream<List<model.RegexTemplate>> watchTemplatesByCategory(String category) {
    return _db.templatesDao.watchTemplatesByCategory(category).map(
          (templates) => templates.map(_templateToModel).toList(),
        );
  }

  Future<List<model.RegexTemplate>> getBuiltInTemplates() async {
    final templates = await _db.templatesDao.getBuiltInTemplates();
    return templates.map(_templateToModel).toList();
  }

  Stream<List<model.RegexTemplate>> watchUserTemplates() {
    return _db.templatesDao.watchUserTemplates().map(
          (templates) => templates.map(_templateToModel).toList(),
        );
  }

  Future<List<model.RegexTemplate>> getUserTemplates() async {
    final templates = await _db.templatesDao.getUserTemplates();
    return templates.map(_templateToModel).toList();
  }

  Future<model.RegexTemplate?> getTemplateById(int id) async {
    final template = await _db.templatesDao.getTemplateById(id);
    return template != null ? _templateToModel(template) : null;
  }

  Future<int> createTemplate(model.RegexTemplate template) {
    return _db.templatesDao.insertTemplate(RegexTemplatesCompanion.insert(
      name: template.name,
      pattern: template.pattern,
      replacement: template.replacement,
      description: Value(template.description),
      category: Value(template.category),
      isBuiltIn: Value(template.isBuiltIn),
      createdAt: template.createdAt,
      updatedAt: template.updatedAt,
    ));
  }

  Future<void> updateTemplate(model.RegexTemplate template) async {
    if (template.id == null) return;
    await _db.templatesDao.updateTemplate(RegexTemplate(
      id: template.id!,
      name: template.name,
      pattern: template.pattern,
      replacement: template.replacement,
      description: template.description,
      category: template.category,
      isBuiltIn: template.isBuiltIn,
      createdAt: template.createdAt,
      updatedAt: DateTime.now(),
    ));
  }

  Future<void> deleteTemplate(int id) {
    return _db.templatesDao.deleteTemplate(id);
  }

  Future<void> deleteUserTemplates() {
    return _db.templatesDao.deleteUserTemplates();
  }

  Future<List<String>> getAllCategories() {
    return _db.templatesDao.getAllCategories();
  }

  Future<List<model.RegexTemplate>> searchTemplates(String query) async {
    final templates = await _db.templatesDao.searchTemplates(query);
    return templates.map(_templateToModel).toList();
  }

  model.RegexTemplate _templateToModel(RegexTemplate template) {
    return model.RegexTemplate(
      id: template.id,
      name: template.name,
      pattern: template.pattern,
      replacement: template.replacement,
      description: template.description,
      category: template.category,
      isBuiltIn: template.isBuiltIn,
      createdAt: template.createdAt,
      updatedAt: template.updatedAt,
    );
  }
}
