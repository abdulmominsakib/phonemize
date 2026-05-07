import 'package:phonemize/phonemize.dart';

void main() {
  print('--- Basic Usage ---');
  // Simple phonemization (IPA)
  print('English: ${phonemize("Hello world!")}');
  
  print('\n--- English Dialects ---');
  // English dialects
  print('British (RP): ${phonemize("doctor", language: "en-GB")}');
  print('American (GA): ${phonemize("doctor", language: "en-US")}');

  print('\n--- Multilingual Support ---');
  // The library automatically detects Chinese, Japanese (Kana), and Korean (Hangul)
  // but for romaja/pinyin, you should specify the language.
  print('Chinese (IPA): ${phonemize("你好", language: "zh")}');
  print('Japanese (IPA): ${phonemize("konnichiwa", language: "ja")}');
  print('Korean (IPA): ${phonemize("Annyeong", language: "ko")}');
  
  // Script-based auto-detection
  print('Auto-detect Chinese: ${phonemize("你好世界")}');
  print('Auto-detect Japanese: ${phonemize("こんにちは")}');
  print('Auto-detect Korean: ${phonemize("안녕하세요")}');

  print('\n--- Using Phonemizer Class Directly ---');
  // You can create a Phonemizer instance with custom options
  final arpaPhonemizer = Phonemizer(
    options: TokenizerOptions(format: "arpabet", stripStress: true)
  );
  print('ARPABET: ${arpaPhonemizer.phonemize("Hello world")}');

  print('\n--- Detailed Tokenization ---');
  // Get detailed information about each token
  final tokens = arpaPhonemizer.tokenizeToTokens("Hello world!");
  for (var token in tokens) {
    print('Word: "${token.word}", Phoneme: "${token.phoneme}", Pos: ${token.position}');
  }

  print('\n--- Custom Pronunciations ---');
  // Add a custom pronunciation to the global registry
  g2pRegistry.getProcessor("en-g2p")?.addPronunciation("antigravity", "æn.ti.ˈɡræ.və.ti");
  print('Custom: ${phonemize("antigravity AI")}');

  print('\n--- Text Expansion ---');
  // Numbers, currency, and abbreviations are expanded automatically
  print('Expansion: ${phonemize("I have \$15 in 2024")}');
  print('Abbreviation: ${phonemize("Dr. Smith lives on Main St.")}');
}
