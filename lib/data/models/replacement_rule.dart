import '../../core/utils/regex_utils.dart';

class ReplacementRule {
  final int? id;
  final String name;
  final String pattern;
  final String replacement;
  final String flags;
  final int? groupId;
  final int sortOrder;
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ReplacementRule({
    this.id,
    required this.name,
    required this.pattern,
    required this.replacement,
    this.flags = 'gm',
    this.groupId,
    this.sortOrder = 0,
    this.isEnabled = true,
    required this.createdAt,
    required this.updatedAt,
  });

  ReplacementRule copyWith({
    int? id,
    String? name,
    String? pattern,
    String? replacement,
    String? flags,
    int? groupId,
    int? sortOrder,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReplacementRule(
      id: id ?? this.id,
      name: name ?? this.name,
      pattern: pattern ?? this.pattern,
      replacement: replacement ?? this.replacement,
      flags: flags ?? this.flags,
      groupId: groupId ?? this.groupId,
      sortOrder: sortOrder ?? this.sortOrder,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  RegexFlags get regexFlags => RegexFlags.fromFlagString(flags);

  bool get isValidPattern {
    final result = RegexUtils.validatePattern(pattern);
    return result.isValid;
  }

  String? get patternError {
    final result = RegexUtils.validatePattern(pattern);
    return result.errorMessage;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'pattern': pattern,
      'replacement': replacement,
      'flags': flags,
      'groupId': groupId,
      'sortOrder': sortOrder,
      'isEnabled': isEnabled,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ReplacementRule.fromJson(Map<String, dynamic> json) {
    return ReplacementRule(
      id: json['id'] as int?,
      name: json['name'] as String,
      pattern: json['pattern'] as String,
      replacement: json['replacement'] as String,
      flags: json['flags'] as String? ?? 'gm',
      groupId: json['groupId'] as int?,
      sortOrder: json['sortOrder'] as int? ?? 0,
      isEnabled: json['isEnabled'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReplacementRule &&
        other.id == id &&
        other.name == name &&
        other.pattern == pattern &&
        other.replacement == replacement &&
        other.flags == flags &&
        other.groupId == groupId &&
        other.sortOrder == sortOrder &&
        other.isEnabled == isEnabled;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      name,
      pattern,
      replacement,
      flags,
      groupId,
      sortOrder,
      isEnabled,
    );
  }
}
