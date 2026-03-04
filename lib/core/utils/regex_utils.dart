/// Regex utilities for find and replace operations

class RegexFlags {
  final bool caseInsensitive;
  final bool multiline;
  final bool dotAll;
  final bool unicode;

  const RegexFlags({
    this.caseInsensitive = false,
    this.multiline = true,
    this.dotAll = false,
    this.unicode = true,
  });

  RegexFlags copyWith({
    bool? caseInsensitive,
    bool? multiline,
    bool? dotAll,
    bool? unicode,
  }) {
    return RegexFlags(
      caseInsensitive: caseInsensitive ?? this.caseInsensitive,
      multiline: multiline ?? this.multiline,
      dotAll: dotAll ?? this.dotAll,
      unicode: unicode ?? this.unicode,
    );
  }

  String toFlagString() {
    final buffer = StringBuffer();
    if (caseInsensitive) buffer.write('i');
    if (multiline) buffer.write('m');
    if (dotAll) buffer.write('s');
    if (unicode) buffer.write('u');
    return buffer.toString();
  }

  static RegexFlags fromFlagString(String flags) {
    return RegexFlags(
      caseInsensitive: flags.contains('i'),
      multiline: flags.contains('m'),
      dotAll: flags.contains('s'),
      unicode: flags.contains('u'),
    );
  }
}

class RegexMatch {
  final int start;
  final int end;
  final String match;
  final List<String?> groups;

  const RegexMatch({
    required this.start,
    required this.end,
    required this.match,
    this.groups = const [],
  });

  int get length => end - start;
}

class RegexResult {
  final bool isValid;
  final String? errorMessage;
  final List<RegexMatch> matches;

  const RegexResult({
    required this.isValid,
    this.errorMessage,
    this.matches = const [],
  });

  factory RegexResult.success(List<RegexMatch> matches) {
    return RegexResult(isValid: true, matches: matches);
  }

  factory RegexResult.error(String message) {
    return RegexResult(isValid: false, errorMessage: message);
  }

  int get matchCount => matches.length;
}

class ReplaceResult {
  final String text;
  final int replacementCount;
  final List<ReplaceChange> changes;

  const ReplaceResult({
    required this.text,
    required this.replacementCount,
    this.changes = const [],
  });
}

class ReplaceChange {
  final int originalStart;
  final int originalEnd;
  final String originalText;
  final String replacementText;

  const ReplaceChange({
    required this.originalStart,
    required this.originalEnd,
    required this.originalText,
    required this.replacementText,
  });
}

class RegexUtils {
  RegexUtils._();

  /// Validate a regex pattern
  static RegexResult validatePattern(String pattern) {
    try {
      RegExp(pattern);
      return const RegexResult(isValid: true);
    } catch (e) {
      return RegexResult.error(e.toString());
    }
  }

  /// Create a RegExp from pattern and flags
  static RegExp? createRegex(String pattern, RegexFlags flags) {
    try {
      return RegExp(
        pattern,
        caseSensitive: !flags.caseInsensitive,
        multiLine: flags.multiline,
        dotAll: flags.dotAll,
        unicode: flags.unicode,
      );
    } catch (e) {
      return null;
    }
  }

  /// Find all matches of a pattern in text
  static RegexResult findMatches(
    String text,
    String pattern,
    RegexFlags flags,
  ) {
    final regex = createRegex(pattern, flags);
    if (regex == null) {
      return RegexResult.error('Invalid regex pattern');
    }

    try {
      final matches = regex.allMatches(text).map((m) {
        final groups = <String?>[];
        for (int i = 1; i <= m.groupCount; i++) {
          groups.add(m.group(i));
        }
        return RegexMatch(
          start: m.start,
          end: m.end,
          match: m.group(0) ?? '',
          groups: groups,
        );
      }).toList();

      return RegexResult.success(matches);
    } catch (e) {
      return RegexResult.error(e.toString());
    }
  }

  /// Replace all matches with replacement string
  static ReplaceResult replaceAll(
    String text,
    String pattern,
    String replacement,
    RegexFlags flags,
  ) {
    final regex = createRegex(pattern, flags);
    if (regex == null) {
      return ReplaceResult(text: text, replacementCount: 0);
    }

    final changes = <ReplaceChange>[];
    int count = 0;

    // First, collect all changes
    for (final match in regex.allMatches(text)) {
      final replacementText = _expandReplacement(replacement, match);
      changes.add(ReplaceChange(
        originalStart: match.start,
        originalEnd: match.end,
        originalText: match.group(0) ?? '',
        replacementText: replacementText,
      ));
      count++;
    }

    // Apply replacement
    final result = text.replaceAllMapped(regex, (match) {
      return _expandReplacement(replacement, match);
    });

    return ReplaceResult(
      text: result,
      replacementCount: count,
      changes: changes,
    );
  }

  /// Replace a single match at specified position
  static ReplaceResult replaceSingle(
    String text,
    RegexMatch match,
    String replacement,
    String pattern,
    RegexFlags flags,
  ) {
    final regex = createRegex(pattern, flags);
    if (regex == null) {
      return ReplaceResult(text: text, replacementCount: 0);
    }

    // Find the actual match to get groups
    final allMatches = regex.allMatches(text);
    Match? targetMatch;
    for (final m in allMatches) {
      if (m.start == match.start && m.end == match.end) {
        targetMatch = m;
        break;
      }
    }

    if (targetMatch == null) {
      return ReplaceResult(text: text, replacementCount: 0);
    }

    final replacementText = _expandReplacement(replacement, targetMatch);
    final newText = text.substring(0, match.start) +
        replacementText +
        text.substring(match.end);

    return ReplaceResult(
      text: newText,
      replacementCount: 1,
      changes: [
        ReplaceChange(
          originalStart: match.start,
          originalEnd: match.end,
          originalText: match.match,
          replacementText: replacementText,
        ),
      ],
    );
  }

  /// Expand replacement string with group references ($1, $2, etc.)
  static String _expandReplacement(String replacement, Match match) {
    String result = replacement;

    // Replace $0 or $& with full match
    result = result.replaceAll(r'$0', match.group(0) ?? '');
    result = result.replaceAll(r'$&', match.group(0) ?? '');

    // Replace $1, $2, etc. with captured groups
    for (int i = 1; i <= match.groupCount; i++) {
      result = result.replaceAll('\$$i', match.group(i) ?? '');
    }

    // Handle escaped dollar signs
    result = result.replaceAll(r'$$', r'$');

    return result;
  }

  /// Escape special regex characters in a string
  static String escapePattern(String text) {
    return text.replaceAllMapped(
      RegExp(r'[.*+?^${}()|\[\]\\]'),
      (match) => '\\${match.group(0)}',
    );
  }

  /// Get the line number for a position in text
  static int getLineNumber(String text, int position) {
    if (position < 0 || position > text.length) return 1;
    return '\n'.allMatches(text.substring(0, position)).length + 1;
  }

  /// Get line and column for a position
  static ({int line, int column}) getLineColumn(String text, int position) {
    if (position < 0 || position > text.length) {
      return (line: 1, column: 1);
    }

    final beforePos = text.substring(0, position);
    final lastNewline = beforePos.lastIndexOf('\n');
    final line = '\n'.allMatches(beforePos).length + 1;
    final column = position - lastNewline;

    return (line: line, column: column);
  }
}
