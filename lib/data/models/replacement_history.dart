class ReplacementHistory {
  final int? id;
  final String originalText;
  final String resultText;
  final int replacementCount;
  final String? appliedRulesJson;
  final String? description;
  final DateTime createdAt;

  const ReplacementHistory({
    this.id,
    required this.originalText,
    required this.resultText,
    required this.replacementCount,
    this.appliedRulesJson,
    this.description,
    required this.createdAt,
  });

  ReplacementHistory copyWith({
    int? id,
    String? originalText,
    String? resultText,
    int? replacementCount,
    String? appliedRulesJson,
    String? description,
    DateTime? createdAt,
  }) {
    return ReplacementHistory(
      id: id ?? this.id,
      originalText: originalText ?? this.originalText,
      resultText: resultText ?? this.resultText,
      replacementCount: replacementCount ?? this.replacementCount,
      appliedRulesJson: appliedRulesJson ?? this.appliedRulesJson,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get preview {
    final maxLength = 100;
    if (originalText.length <= maxLength) return originalText;
    return '${originalText.substring(0, maxLength)}...';
  }

  int get textLengthDifference => resultText.length - originalText.length;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originalText': originalText,
      'resultText': resultText,
      'replacementCount': replacementCount,
      'appliedRulesJson': appliedRulesJson,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReplacementHistory.fromJson(Map<String, dynamic> json) {
    return ReplacementHistory(
      id: json['id'] as int?,
      originalText: json['originalText'] as String,
      resultText: json['resultText'] as String,
      replacementCount: json['replacementCount'] as int,
      appliedRulesJson: json['appliedRulesJson'] as String?,
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReplacementHistory && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
