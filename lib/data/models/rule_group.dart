class RuleGroup {
  final int? id;
  final String name;
  final String? description;
  final int sortOrder;
  final bool isExpanded;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RuleGroup({
    this.id,
    required this.name,
    this.description,
    this.sortOrder = 0,
    this.isExpanded = true,
    required this.createdAt,
    required this.updatedAt,
  });

  RuleGroup copyWith({
    int? id,
    String? name,
    String? description,
    int? sortOrder,
    bool? isExpanded,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RuleGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
      isExpanded: isExpanded ?? this.isExpanded,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'sortOrder': sortOrder,
      'isExpanded': isExpanded,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory RuleGroup.fromJson(Map<String, dynamic> json) {
    return RuleGroup(
      id: json['id'] as int?,
      name: json['name'] as String,
      description: json['description'] as String?,
      sortOrder: json['sortOrder'] as int? ?? 0,
      isExpanded: json['isExpanded'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RuleGroup &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.sortOrder == sortOrder;
  }

  @override
  int get hashCode => Object.hash(id, name, description, sortOrder);
}
