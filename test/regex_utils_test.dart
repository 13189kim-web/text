import 'package:flutter_test/flutter_test.dart';
import 'package:regexpen/core/utils/regex_utils.dart';

void main() {
  group('RegexUtils', () {
    group('validatePattern', () {
      test('returns valid for correct patterns', () {
        expect(RegexUtils.validatePattern(r'\d+').isValid, isTrue);
        expect(RegexUtils.validatePattern(r'[a-z]+').isValid, isTrue);
        expect(RegexUtils.validatePattern(r'hello').isValid, isTrue);
        expect(RegexUtils.validatePattern(r'\s{2,}').isValid, isTrue);
      });

      test('returns invalid for incorrect patterns', () {
        expect(RegexUtils.validatePattern(r'[').isValid, isFalse);
        expect(RegexUtils.validatePattern(r'(').isValid, isFalse);
        expect(RegexUtils.validatePattern(r'*').isValid, isFalse);
      });
    });

    group('findMatches', () {
      test('finds all matches', () {
        const text = 'hello world hello';
        const flags = RegexFlags();
        final result = RegexUtils.findMatches(text, r'hello', flags);

        expect(result.isValid, isTrue);
        expect(result.matchCount, equals(2));
        expect(result.matches[0].start, equals(0));
        expect(result.matches[0].end, equals(5));
        expect(result.matches[1].start, equals(12));
        expect(result.matches[1].end, equals(17));
      });

      test('respects case insensitive flag', () {
        const text = 'Hello HELLO hello';
        var result = RegexUtils.findMatches(
          text,
          'hello',
          const RegexFlags(caseInsensitive: false),
        );
        expect(result.matchCount, equals(1));

        result = RegexUtils.findMatches(
          text,
          'hello',
          const RegexFlags(caseInsensitive: true),
        );
        expect(result.matchCount, equals(3));
      });

      test('captures groups', () {
        const text = '2024-01-15';
        const flags = RegexFlags();
        final result = RegexUtils.findMatches(
          text,
          r'(\d{4})-(\d{2})-(\d{2})',
          flags,
        );

        expect(result.isValid, isTrue);
        expect(result.matchCount, equals(1));
        expect(result.matches[0].groups, equals(['2024', '01', '15']));
      });

      test('returns empty for no matches', () {
        const text = 'hello world';
        const flags = RegexFlags();
        final result = RegexUtils.findMatches(text, r'\d+', flags);

        expect(result.isValid, isTrue);
        expect(result.matchCount, equals(0));
      });
    });

    group('replaceAll', () {
      test('replaces all occurrences', () {
        const text = 'hello  world   test';
        const flags = RegexFlags();
        final result = RegexUtils.replaceAll(text, r'\s+', ' ', flags);

        expect(result.text, equals('hello world test'));
        expect(result.replacementCount, equals(2));
      });

      test('handles group references', () {
        const text = '2024-01-15';
        const flags = RegexFlags();
        final result = RegexUtils.replaceAll(
          text,
          r'(\d{4})-(\d{2})-(\d{2})',
          r'$3/$2/$1',
          flags,
        );

        expect(result.text, equals('15/01/2024'));
      });

      test('returns unchanged text for no matches', () {
        const text = 'hello world';
        const flags = RegexFlags();
        final result = RegexUtils.replaceAll(text, r'\d+', 'X', flags);

        expect(result.text, equals(text));
        expect(result.replacementCount, equals(0));
      });
    });

    group('replaceSingle', () {
      test('replaces single match', () {
        const text = 'hello world hello';
        const flags = RegexFlags();

        final matches = RegexUtils.findMatches(text, r'hello', flags);
        final result = RegexUtils.replaceSingle(
          text,
          matches.matches[0],
          'hi',
          r'hello',
          flags,
        );

        expect(result.text, equals('hi world hello'));
        expect(result.replacementCount, equals(1));
      });
    });

    group('escapePattern', () {
      test('escapes special characters', () {
        expect(
          RegexUtils.escapePattern(r'hello.*world'),
          equals(r'hello\.\*world'),
        );
        expect(
          RegexUtils.escapePattern(r'[test]'),
          equals(r'\[test\]'),
        );
        expect(
          RegexUtils.escapePattern(r'a+b?c'),
          equals(r'a\+b\?c'),
        );
      });
    });

    group('getLineNumber', () {
      test('returns correct line number', () {
        const text = 'line1\nline2\nline3';
        expect(RegexUtils.getLineNumber(text, 0), equals(1));
        expect(RegexUtils.getLineNumber(text, 5), equals(1));
        expect(RegexUtils.getLineNumber(text, 6), equals(2));
        expect(RegexUtils.getLineNumber(text, 12), equals(3));
      });
    });

    group('getLineColumn', () {
      test('returns correct line and column', () {
        const text = 'hello\nworld\ntest';

        var result = RegexUtils.getLineColumn(text, 0);
        expect(result.line, equals(1));
        expect(result.column, equals(1));

        result = RegexUtils.getLineColumn(text, 6);
        expect(result.line, equals(2));
        expect(result.column, equals(1));

        result = RegexUtils.getLineColumn(text, 8);
        expect(result.line, equals(2));
        expect(result.column, equals(3));
      });
    });
  });

  group('RegexFlags', () {
    test('toFlagString returns correct string', () {
      expect(const RegexFlags().toFlagString(), equals('mu'));
      expect(
        const RegexFlags(caseInsensitive: true).toFlagString(),
        equals('imu'),
      );
      expect(
        const RegexFlags(dotAll: true).toFlagString(),
        equals('msu'),
      );
      expect(
        const RegexFlags(
          caseInsensitive: true,
          multiline: true,
          dotAll: true,
        ).toFlagString(),
        equals('imsu'),
      );
    });

    test('fromFlagString parses correctly', () {
      final flags = RegexFlags.fromFlagString('ims');
      expect(flags.caseInsensitive, isTrue);
      expect(flags.multiline, isTrue);
      expect(flags.dotAll, isTrue);
    });

    test('copyWith creates correct copy', () {
      const flags = RegexFlags();
      final modified = flags.copyWith(caseInsensitive: true);

      expect(flags.caseInsensitive, isFalse);
      expect(modified.caseInsensitive, isTrue);
      expect(modified.multiline, equals(flags.multiline));
    });
  });
}
