import 'package:flutter_test/flutter_test.dart';
import 'package:regexpen/core/utils/korean_josa_utils.dart';

void main() {
  group('KoreanJosaUtils', () {
    group('hasBatchim', () {
      test('returns true for Korean syllables with batchim', () {
        expect(KoreanJosaUtils.hasBatchim('삭'), isTrue);
        expect(KoreanJosaUtils.hasBatchim('김'), isTrue);
        expect(KoreanJosaUtils.hasBatchim('밥'), isTrue);
        expect(KoreanJosaUtils.hasBatchim('책'), isTrue);
        expect(KoreanJosaUtils.hasBatchim('물'), isTrue);
      });

      test('returns false for Korean syllables without batchim', () {
        expect(KoreanJosaUtils.hasBatchim('사'), isFalse);
        expect(KoreanJosaUtils.hasBatchim('나'), isFalse);
        expect(KoreanJosaUtils.hasBatchim('가'), isFalse);
        expect(KoreanJosaUtils.hasBatchim('모'), isFalse);
        expect(KoreanJosaUtils.hasBatchim('소'), isFalse);
      });

      test('handles numbers correctly', () {
        // Numbers with batchim-like pronunciation
        expect(KoreanJosaUtils.hasBatchim('0'), isTrue); // 영
        expect(KoreanJosaUtils.hasBatchim('1'), isTrue); // 일
        expect(KoreanJosaUtils.hasBatchim('3'), isTrue); // 삼
        expect(KoreanJosaUtils.hasBatchim('6'), isTrue); // 육
        expect(KoreanJosaUtils.hasBatchim('7'), isTrue); // 칠
        expect(KoreanJosaUtils.hasBatchim('8'), isTrue); // 팔

        // Numbers without batchim-like pronunciation
        expect(KoreanJosaUtils.hasBatchim('2'), isFalse); // 이
        expect(KoreanJosaUtils.hasBatchim('4'), isFalse); // 사
        expect(KoreanJosaUtils.hasBatchim('5'), isFalse); // 오
        expect(KoreanJosaUtils.hasBatchim('9'), isFalse); // 구
      });

      test('returns false for empty string', () {
        expect(KoreanJosaUtils.hasBatchim(''), isFalse);
      });
    });

    group('hasRieulBatchim', () {
      test('returns true for syllables with ㄹ batchim', () {
        expect(KoreanJosaUtils.hasRieulBatchim('물'), isTrue);
        expect(KoreanJosaUtils.hasRieulBatchim('길'), isTrue);
        expect(KoreanJosaUtils.hasRieulBatchim('말'), isTrue);
        expect(KoreanJosaUtils.hasRieulBatchim('발'), isTrue);
      });

      test('returns false for syllables without ㄹ batchim', () {
        expect(KoreanJosaUtils.hasRieulBatchim('삭'), isFalse);
        expect(KoreanJosaUtils.hasRieulBatchim('김'), isFalse);
        expect(KoreanJosaUtils.hasRieulBatchim('밥'), isFalse);
        expect(KoreanJosaUtils.hasRieulBatchim('사'), isFalse);
      });
    });

    group('getCorrectJosa', () {
      test('returns correct josa for 이/가', () {
        expect(
          KoreanJosaUtils.getCorrectJosa('김', JosaType.iGa),
          equals('이'),
        );
        expect(
          KoreanJosaUtils.getCorrectJosa('나', JosaType.iGa),
          equals('가'),
        );
      });

      test('returns correct josa for 을/를', () {
        expect(
          KoreanJosaUtils.getCorrectJosa('책', JosaType.eulReul),
          equals('을'),
        );
        expect(
          KoreanJosaUtils.getCorrectJosa('사과', JosaType.eulReul),
          equals('를'),
        );
      });

      test('returns correct josa for 은/는', () {
        expect(
          KoreanJosaUtils.getCorrectJosa('책', JosaType.eunNeun),
          equals('은'),
        );
        expect(
          KoreanJosaUtils.getCorrectJosa('나', JosaType.eunNeun),
          equals('는'),
        );
      });

      test('returns correct josa for 으로/로 with ㄹ batchim', () {
        expect(
          KoreanJosaUtils.getCorrectJosa('서울', JosaType.euroRo),
          equals('로'), // ㄹ batchim uses 로
        );
        expect(
          KoreanJosaUtils.getCorrectJosa('밥', JosaType.euroRo),
          equals('으로'), // Other batchim uses 으로
        );
        expect(
          KoreanJosaUtils.getCorrectJosa('차', JosaType.euroRo),
          equals('로'), // No batchim uses 로
        );
      });

      test('returns correct josa for 과/와', () {
        expect(
          KoreanJosaUtils.getCorrectJosa('책', JosaType.gwaWa),
          equals('과'),
        );
        expect(
          KoreanJosaUtils.getCorrectJosa('사과', JosaType.gwaWa),
          equals('와'),
        );
      });

      test('returns correct josa for 아/야', () {
        expect(
          KoreanJosaUtils.getCorrectJosa('철수', JosaType.aYa),
          equals('야'),
        );
        expect(
          KoreanJosaUtils.getCorrectJosa('영민', JosaType.aYa),
          equals('아'),
        );
      });
    });

    group('findIncorrectJosa', () {
      test('finds incorrect 이/가 usage', () {
        final corrections = KoreanJosaUtils.findIncorrectJosa(
          '나가 간다',
          JosaType.iGa,
        );
        expect(corrections.length, equals(1));
        expect(corrections.first.original, equals('가'));
        expect(corrections.first.corrected, equals('가'));
      });

      test('finds incorrect 을/를 usage', () {
        final corrections = KoreanJosaUtils.findIncorrectJosa(
          '사과을 먹었다',
          JosaType.eulReul,
        );
        expect(corrections.length, equals(1));
        expect(corrections.first.original, equals('을'));
        expect(corrections.first.corrected, equals('를'));
      });

      test('returns empty list when all correct', () {
        final corrections = KoreanJosaUtils.findIncorrectJosa(
          '나는 사과를 먹었다',
          JosaType.eulReul,
        );
        expect(corrections.where((c) => c.needsCorrection), isEmpty);
      });
    });

    group('correctJosa', () {
      test('corrects 이/가', () {
        expect(
          KoreanJosaUtils.correctJosa('철수가 간다', JosaType.iGa),
          equals('철수가 간다'),
        );
        expect(
          KoreanJosaUtils.correctJosa('영민가 간다', JosaType.iGa),
          equals('영민이 간다'),
        );
      });

      test('corrects 을/를', () {
        expect(
          KoreanJosaUtils.correctJosa('사과을 먹었다', JosaType.eulReul),
          equals('사과를 먹었다'),
        );
        expect(
          KoreanJosaUtils.correctJosa('밥를 먹었다', JosaType.eulReul),
          equals('밥을 먹었다'),
        );
      });

      test('corrects 은/는', () {
        expect(
          KoreanJosaUtils.correctJosa('나은 간다', JosaType.eunNeun),
          equals('나는 간다'),
        );
        expect(
          KoreanJosaUtils.correctJosa('책는 좋다', JosaType.eunNeun),
          equals('책은 좋다'),
        );
      });

      test('corrects 으로/로', () {
        expect(
          KoreanJosaUtils.correctJosa('서울으로 간다', JosaType.euroRo),
          equals('서울로 간다'),
        );
        expect(
          KoreanJosaUtils.correctJosa('차로 간다', JosaType.euroRo),
          equals('차로 간다'),
        );
        expect(
          KoreanJosaUtils.correctJosa('밥로 만들었다', JosaType.euroRo),
          equals('밥으로 만들었다'),
        );
      });
    });

    group('correctAllJosa', () {
      test('corrects all josa types in text', () {
        final text = '나은 사과을 먹고, 철수가 밥를 먹었다';
        final corrected = KoreanJosaUtils.correctAllJosa(text);
        expect(corrected, equals('나는 사과를 먹고, 철수가 밥을 먹었다'));
      });

      test('handles text without josa', () {
        const text = '안녕하세요';
        expect(KoreanJosaUtils.correctAllJosa(text), equals(text));
      });

      test('handles empty text', () {
        expect(KoreanJosaUtils.correctAllJosa(''), equals(''));
      });
    });
  });
}
