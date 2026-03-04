import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/templates_table.dart';

part 'templates_dao.g.dart';

@DriftAccessor(tables: [RegexTemplates])
class TemplatesDao extends DatabaseAccessor<AppDatabase>
    with _$TemplatesDaoMixin {
  TemplatesDao(super.db);

  Future<List<RegexTemplate>> getAllTemplates() {
    return (select(regexTemplates)
          ..orderBy([
            (t) => OrderingTerm.asc(t.category),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }

  Stream<List<RegexTemplate>> watchAllTemplates() {
    return (select(regexTemplates)
          ..orderBy([
            (t) => OrderingTerm.asc(t.category),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .watch();
  }

  Future<List<RegexTemplate>> getTemplatesByCategory(String category) {
    return (select(regexTemplates)
          ..where((t) => t.category.equals(category))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  Stream<List<RegexTemplate>> watchTemplatesByCategory(String category) {
    return (select(regexTemplates)
          ..where((t) => t.category.equals(category))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<List<RegexTemplate>> getBuiltInTemplates() {
    return (select(regexTemplates)
          ..where((t) => t.isBuiltIn.equals(true))
          ..orderBy([
            (t) => OrderingTerm.asc(t.category),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }

  Future<List<RegexTemplate>> getUserTemplates() {
    return (select(regexTemplates)
          ..where((t) => t.isBuiltIn.equals(false))
          ..orderBy([
            (t) => OrderingTerm.asc(t.category),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }

  Stream<List<RegexTemplate>> watchUserTemplates() {
    return (select(regexTemplates)
          ..where((t) => t.isBuiltIn.equals(false))
          ..orderBy([
            (t) => OrderingTerm.asc(t.category),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .watch();
  }

  Future<RegexTemplate?> getTemplateById(int id) {
    return (select(regexTemplates)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertTemplate(RegexTemplatesCompanion template) {
    return into(regexTemplates).insert(template);
  }

  Future<bool> updateTemplate(RegexTemplate template) {
    return update(regexTemplates).replace(template);
  }

  Future<int> deleteTemplate(int id) {
    return (delete(regexTemplates)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteUserTemplates() {
    return (delete(regexTemplates)..where((t) => t.isBuiltIn.equals(false)))
        .go();
  }

  Future<List<String>> getAllCategories() async {
    final templates = await getAllTemplates();
    return templates.map((t) => t.category).toSet().toList()..sort();
  }

  Future<List<RegexTemplate>> searchTemplates(String query) {
    final lowerQuery = query.toLowerCase();
    return (select(regexTemplates)
          ..where((t) =>
              t.name.lower().contains(lowerQuery) |
              t.pattern.contains(query) |
              t.description.lower().contains(lowerQuery))
          ..orderBy([
            (t) => OrderingTerm.asc(t.category),
            (t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }
}
