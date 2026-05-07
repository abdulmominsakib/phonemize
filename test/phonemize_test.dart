import 'package:test/test.dart';
import 'package:phonemize/phonemize.dart';

void main() {
  group('Phonemizer', () {
    setUp(() {
      initDefaultProcessors();
    });

    test('English G2P', () {
      expect(phonemize("hello"), contains('hə'));
      expect(phonemize("world"), contains('w'));
    });

    test('Chinese G2P', () {
      // "你好" (nǐ hǎo) -> n i˧˩˧ x ɑʊ˧˩˧
      final result = phonemize("你好");
      expect(result, contains('ni˧˩˧'));
      expect(result, contains('xɑʊ˧˩˧'));
    });

    test('Japanese G2P', () {
      // "こんにちは" (konnichiwa)
      final result = phonemize("konnichiwa", language: "ja");
      expect(result, equals('konnitɕiwa'));
    });

    test('Korean G2P', () {
      // "Annyeong" (안녕)
      final result = phonemize("Annyeong", language: "ko");
      expect(result, equals('annjʌŋ'));
    });

    test('Multilingual support', () {
      final result = phonemize("hello 你好");
      expect(result, contains('ni˧˩˧'));
      expect(result, contains('hə'));
    });
    
    test('Text expansion', () {
      final result = phonemize("123");
      expect(result, contains('wʌn')); // one hundred...
    });
  });
}
