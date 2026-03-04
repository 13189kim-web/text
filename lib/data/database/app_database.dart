import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/rules_table.dart';
import 'tables/rule_groups_table.dart';
import 'tables/history_table.dart';
import 'tables/templates_table.dart';
import 'daos/rules_dao.dart';
import 'daos/history_dao.dart';
import 'daos/templates_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Rules, RuleGroups, ReplacementHistories, RegexTemplates],
  daos: [RulesDao, HistoryDao, TemplatesDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        // Insert default templates
        await _insertDefaultTemplates();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle future migrations here
      },
    );
  }

  Future<void> _insertDefaultTemplates() async {
    final now = DateTime.now();
    final defaultTemplates = [
      RegexTemplatesCompanion.insert(
        name: 'Duplicate Spaces',
        pattern: r'\s{2,}',
        replacement: ' ',
        description: const Value('Replace multiple spaces with single space'),
        category: const Value('whitespace'),
        isBuiltIn: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
      RegexTemplatesCompanion.insert(
        name: 'Trailing Spaces',
        pattern: r'[ \t]+$',
        replacement: '',
        description: const Value('Remove trailing spaces from lines'),
        category: const Value('whitespace'),
        isBuiltIn: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
      RegexTemplatesCompanion.insert(
        name: 'Leading Spaces',
        pattern: r'^[ \t]+',
        replacement: '',
        description: const Value('Remove leading spaces from lines'),
        category: const Value('whitespace'),
        isBuiltIn: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
      RegexTemplatesCompanion.insert(
        name: 'Empty Lines',
        pattern: r'\n{3,}',
        replacement: '\n\n',
        description: const Value('Replace multiple empty lines with single empty line'),
        category: const Value('whitespace'),
        isBuiltIn: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
      RegexTemplatesCompanion.insert(
        name: 'Chinese Characters',
        pattern: r'[\u4e00-\u9fff]+',
        replacement: '',
        description: const Value('Detect untranslated Chinese characters'),
        category: const Value('detection'),
        isBuiltIn: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
      RegexTemplatesCompanion.insert(
        name: 'Full Width Numbers',
        pattern: r'[０-９]',
        replacement: '',
        description: const Value('Detect full-width numbers'),
        category: const Value('detection'),
        isBuiltIn: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
      RegexTemplatesCompanion.insert(
        name: 'Full Width Punctuation',
        pattern: r'[，。！？；：""''【】（）]',
        replacement: '',
        description: const Value('Detect full-width punctuation marks'),
        category: const Value('detection'),
        isBuiltIn: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
      RegexTemplatesCompanion.insert(
        name: 'Email Address',
        pattern: r'[\w.+-]+@[\w-]+\.[\w.-]+',
        replacement: '',
        description: const Value('Match email addresses'),
        category: const Value('patterns'),
        isBuiltIn: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
      RegexTemplatesCompanion.insert(
        name: 'URL',
        pattern: r'https?://[\w\-._~:/?#\[\]@!$&()*+,;=%]+',
        replacement: '',
        description: const Value('Match URLs'),
        category: const Value('patterns'),
        isBuiltIn: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
      RegexTemplatesCompanion.insert(
        name: 'Korean Phone Number',
        pattern: r'0\d{1,2}[- ]?\d{3,4}[- ]?\d{4}',
        replacement: '',
        description: const Value('Match Korean phone numbers'),
        category: const Value('patterns'),
        isBuiltIn: const Value(true),
        createdAt: now,
        updatedAt: now,
      ),
    ];

    for (final template in defaultTemplates) {
      await into(regexTemplates).insert(template);
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'regexpen.db'));
    return NativeDatabase.createInBackground(file);
  });
}
