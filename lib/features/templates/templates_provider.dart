import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/regex_template.dart';
import '../../data/models/replacement_rule.dart';
import '../../data/repositories/rules_repository.dart';
import '../../data/repositories/templates_repository.dart';

class TemplatesState {
  final List<RegexTemplate> templates;
  final List<String> categories;
  final String? selectedCategory;
  final String searchQuery;
  final bool isLoading;
  final String? error;

  const TemplatesState({
    this.templates = const [],
    this.categories = const [],
    this.selectedCategory,
    this.searchQuery = '',
    this.isLoading = false,
    this.error,
  });

  TemplatesState copyWith({
    List<RegexTemplate>? templates,
    List<String>? categories,
    String? selectedCategory,
    String? searchQuery,
    bool? isLoading,
    String? error,
  }) {
    return TemplatesState(
      templates: templates ?? this.templates,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  List<RegexTemplate> get filteredTemplates {
    var result = templates;

    if (selectedCategory != null) {
      result = result.where((t) => t.category == selectedCategory).toList();
    }

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result.where((t) {
        return t.name.toLowerCase().contains(query) ||
            t.pattern.toLowerCase().contains(query) ||
            (t.description?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return result;
  }
}

class TemplatesNotifier extends StateNotifier<TemplatesState> {
  final Ref _ref;

  TemplatesNotifier(this._ref) : super(const TemplatesState()) {
    _loadTemplates();
  }

  TemplatesRepository get _templatesRepo =>
      _ref.read(templatesRepositoryProvider);
  RulesRepository get _rulesRepo => _ref.read(rulesRepositoryProvider);

  Future<void> _loadTemplates() async {
    state = state.copyWith(isLoading: true);
    try {
      final templates = await _templatesRepo.getAllTemplates();
      final categories = await _templatesRepo.getAllCategories();
      state = state.copyWith(
        templates: templates,
        categories: categories,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setCategory(String? category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> createTemplate(RegexTemplate template) async {
    try {
      await _templatesRepo.createTemplate(template);
      await _loadTemplates();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateTemplate(RegexTemplate template) async {
    try {
      await _templatesRepo.updateTemplate(template);
      await _loadTemplates();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteTemplate(int id) async {
    try {
      await _templatesRepo.deleteTemplate(id);
      await _loadTemplates();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> addTemplateToRules(RegexTemplate template) async {
    try {
      final now = DateTime.now();
      final rule = ReplacementRule(
        name: template.name,
        pattern: template.pattern,
        replacement: template.replacement,
        flags: 'gm',
        sortOrder: 0,
        isEnabled: true,
        createdAt: now,
        updatedAt: now,
      );
      await _rulesRepo.createRule(rule);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void refresh() {
    _loadTemplates();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final templatesProvider =
    StateNotifierProvider<TemplatesNotifier, TemplatesState>((ref) {
  return TemplatesNotifier(ref);
});
