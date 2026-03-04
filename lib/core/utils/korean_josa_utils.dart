/// Korean Josa (particle) utilities for automatic correction
/// Handles 17 types of Korean particles based on whether the preceding
/// character has a final consonant (batchim) or not.

enum JosaType {
  iGa('이/가', '이', '가'),
  eulReul('을/를', '을', '를'),
  eunNeun('은/는', '은', '는'),
  gwaWa('과/와', '과', '와'),
  irangRang('이랑/랑', '이랑', '랑'),
  inaNa('이나/나', '이나', '나'),
  ideunDeun('이든/든', '이든', '든'),
  iradoRado('이라도/라도', '이라도', '라도'),
  iragoRago('이라고/라고', '이라고', '라고'),
  iraRa('이라/라 (지정)', '이라', '라'),
  iranRan('이란/란', '이란', '란'),
  aYa('아/야', '아', '야'),
  euroRo('으로/로', '으로', '로'),
  iyamalloYamallo('이야말로/야말로', '이야말로', '야말로'),
  ieyoYeyo('이에요/예요', '이에요', '예요'),
  iraRaQuote('이라/라 (인용)', '이라', '라'),
  iGaBogyeok('이/가 (보격)', '이', '가');

  final String displayName;
  final String withBatchim;
  final String withoutBatchim;

  const JosaType(this.displayName, this.withBatchim, this.withoutBatchim);
}

class JosaCorrection {
  final int startIndex;
  final int endIndex;
  final String original;
  final String corrected;
  final JosaType type;
  final String precedingChar;

  const JosaCorrection({
    required this.startIndex,
    required this.endIndex,
    required this.original,
    required this.corrected,
    required this.type,
    required this.precedingChar,
  });

  bool get needsCorrection => original != corrected;
}

class KoreanJosaUtils {
  KoreanJosaUtils._();

  /// Korean syllable Unicode range
  static const int _hangulStart = 0xAC00;
  static const int _hangulEnd = 0xD7A3;

  /// Jongseong (final consonant) count
  static const int _jongseongCount = 28;

  /// ㄹ (rieul) jongseong index
  static const int _rieulJongseong = 8;

  /// Check if a character has batchim (final consonant)
  static bool hasBatchim(String char) {
    if (char.isEmpty) return false;

    final code = char.codeUnitAt(char.length - 1);

    // Korean syllable
    if (code >= _hangulStart && code <= _hangulEnd) {
      final jongseong = (code - _hangulStart) % _jongseongCount;
      return jongseong != 0;
    }

    // Numbers: special handling
    // 0, 1, 3, 6, 7, 8 have batchim-like pronunciation
    if (char.contains(RegExp(r'[0-9]'))) {
      final lastDigit = char[char.length - 1];
      return ['0', '1', '3', '6', '7', '8'].contains(lastDigit);
    }

    // English letters: approximate based on pronunciation
    // B, C, D, G, K, M, N, P, T have batchim-like endings
    if (char.contains(RegExp(r'[A-Za-z]'))) {
      final lastChar = char[char.length - 1].toUpperCase();
      return ['B', 'C', 'D', 'G', 'K', 'L', 'M', 'N', 'P', 'T'].contains(lastChar);
    }

    return false;
  }

  /// Check if a character has ㄹ (rieul) batchim
  /// Used for 으로/로 distinction
  static bool hasRieulBatchim(String char) {
    if (char.isEmpty) return false;

    final code = char.codeUnitAt(char.length - 1);

    if (code >= _hangulStart && code <= _hangulEnd) {
      final jongseong = (code - _hangulStart) % _jongseongCount;
      return jongseong == _rieulJongseong;
    }

    // L in English approximates ㄹ
    if (char.contains(RegExp(r'[A-Za-z]'))) {
      return char[char.length - 1].toUpperCase() == 'L';
    }

    return false;
  }

  /// Get the correct josa based on the preceding character
  static String getCorrectJosa(String precedingChar, JosaType type) {
    // Special case for 으로/로 - ㄹ batchim uses 로
    if (type == JosaType.euroRo) {
      if (hasRieulBatchim(precedingChar)) {
        return type.withoutBatchim; // 로
      }
      return hasBatchim(precedingChar) ? type.withBatchim : type.withoutBatchim;
    }

    return hasBatchim(precedingChar) ? type.withBatchim : type.withoutBatchim;
  }

  /// Build regex pattern for a josa type
  static String _buildPattern(JosaType type) {
    final withB = RegExp.escape(type.withBatchim);
    final withoutB = RegExp.escape(type.withoutBatchim);

    // Match Korean syllable, number, or English letter followed by josa
    // Using word-like boundary for Korean
    return r'([가-힣A-Za-z0-9])(' + withB + '|' + withoutB + r')(?=[^가-힣A-Za-z0-9]|$)';
  }

  /// Find all incorrect josa usages of a specific type
  static List<JosaCorrection> findIncorrectJosa(String text, JosaType type) {
    final corrections = <JosaCorrection>[];
    final pattern = RegExp(_buildPattern(type));

    for (final match in pattern.allMatches(text)) {
      final precedingChar = match.group(1)!;
      final currentJosa = match.group(2)!;
      final correctJosa = getCorrectJosa(precedingChar, type);

      if (currentJosa != correctJosa) {
        corrections.add(JosaCorrection(
          startIndex: match.start + precedingChar.length,
          endIndex: match.end,
          original: currentJosa,
          corrected: correctJosa,
          type: type,
          precedingChar: precedingChar,
        ));
      }
    }

    return corrections;
  }

  /// Find all incorrect josa usages across all types
  static List<JosaCorrection> findAllIncorrectJosa(String text) {
    final corrections = <JosaCorrection>[];

    for (final type in JosaType.values) {
      corrections.addAll(findIncorrectJosa(text, type));
    }

    // Sort by position
    corrections.sort((a, b) => a.startIndex.compareTo(b.startIndex));

    return corrections;
  }

  /// Correct all josa of a specific type in text
  static String correctJosa(String text, JosaType type) {
    final pattern = RegExp(_buildPattern(type));

    return text.replaceAllMapped(pattern, (match) {
      final precedingChar = match.group(1)!;
      final correctJosa = getCorrectJosa(precedingChar, type);
      return precedingChar + correctJosa;
    });
  }

  /// Correct all josa types in text
  static String correctAllJosa(String text) {
    String result = text;
    for (final type in JosaType.values) {
      result = correctJosa(result, type);
    }
    return result;
  }

  /// Apply specific corrections to text
  static String applyCorrections(String text, List<JosaCorrection> corrections) {
    if (corrections.isEmpty) return text;

    // Sort corrections by position in reverse order to maintain indices
    final sortedCorrections = List<JosaCorrection>.from(corrections)
      ..sort((a, b) => b.startIndex.compareTo(a.startIndex));

    String result = text;
    for (final correction in sortedCorrections) {
      if (correction.needsCorrection) {
        result = result.substring(0, correction.startIndex) +
            correction.corrected +
            result.substring(correction.endIndex);
      }
    }

    return result;
  }
}
