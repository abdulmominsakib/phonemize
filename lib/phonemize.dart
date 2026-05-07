library phonemize;

import 'src/g2p.dart';
import 'src/en_g2p.dart';
import 'src/ja_g2p.dart';
import 'src/ko_g2p.dart';
import 'src/zh_g2p.dart';
import 'src/tokenizer.dart';

export 'src/g2p.dart';
export 'src/tokenizer.dart';
export 'src/utils.dart';
export 'src/consts.dart';

/// Initialize the global G2P registry with default processors
void initDefaultProcessors() {
  g2pRegistry.register(EnglishG2P());
  g2pRegistry.register(JapaneseG2P());
  g2pRegistry.register(KoreanG2P());
  g2pRegistry.register(ChineseG2P());
}

/// A convenience class that wraps the Tokenizer for easy use
class Phonemizer {
  final Tokenizer _tokenizer;

  Phonemizer({TokenizerOptions? options}) : _tokenizer = Tokenizer(options: options);

  /// Convert text to phonemes string
  String phonemize(String text) {
    return _tokenizer.tokenizeToString(text);
  }

  /// Convert text to a list of phonemes
  List<String> tokenize(String text) {
    return _tokenizer.tokenize(text);
  }

  /// Convert text to a list of detailed phoneme tokens
  List<PhonemeToken> tokenizeToTokens(String text) {
    return _tokenizer.tokenizeToTokens(text);
  }
}

/// Global phonemize function for quick use
String phonemize(String text, {
  bool stripStress = false,
  String format = "ipa",
  String separator = " ",
  String? language,
  String? pos,
}) {
  if (g2pRegistry.getAllProcessors().isEmpty) {
    initDefaultProcessors();
  }
  final options = TokenizerOptions(
    stripStress: stripStress,
    format: format,
    separator: separator,
    language: language,
  );
  return Tokenizer(options: options).tokenizeToString(text, pos: pos);
}
