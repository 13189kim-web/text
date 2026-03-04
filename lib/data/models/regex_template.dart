class RegexTemplate {
  final int? id;
  final String name;
  final String pattern;
  final String replacement;
  final String? description;
  final String category;
  final bool isBuiltIn;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RegexTemplate({
    this.id,
    required this.name,
    required this.pattern,
    required this.replacement,
    this.description,
    this.category = 'general',
    this.isBuiltIn = false,
    required this.createdAt,
    required this.updatedAt,
  });

  RegexTemplate copyWith({
    int? id,
    String? name,
    String? pattern,
    String? replacement,
    String? description,
    String? category,
    bool? isBuiltIn,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RegexTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      pattern: pattern ?? this.pattern,
      replacement: replacement ?? this.replacement,
      description: description ?? this.description,
      category: category ?? this.category,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'pattern': pattern,
      'replacement': replacement,
      'description': description,
      'category': category,
      'isBuiltIn': isBuiltIn,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory RegexTemplate.fromJson(Map<String, dynamic> json) {
    return RegexTemplate(
      id: json['id'] as int?,
      name: json['name'] as String,
      pattern: json['pattern'] as String,
      replacement: json['replacement'] as String,
      description: json['description'] as String?,
      category: json['category'] as String? ?? 'general',
      isBuiltIn: json['isBuiltIn'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegexTemplate &&
        other.id == id &&
        other.name == name &&
        other.pattern == pattern;
  }

  @override
  int get hashCode => Object.hash(id, name, pattern);
}
