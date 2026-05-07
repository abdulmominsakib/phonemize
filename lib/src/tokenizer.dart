import 'consts.dart';
import 'expand.dart';
import 'g2p.dart';
import 'pos_tagger.dart';
import 'utils.dart';
import 'zh_g2p.dart';

class TokenizerOptions {
  final bool stripStress;
  final String format; // "ipa", "arpabet", "zhuyin"
  final String separator;
  final bool anyAscii;
  final String toneFormat; // "unicode", "arrow"
  final String? language;
  final G2PRegistry? registry;

  TokenizerOptions({
    this.stripStress = false,
    this.format = "ipa",
    this.separator = " ",
    this.anyAscii = false,
    this.toneFormat = "unicode",
    this.language,
    this.registry,
  });
}

class PhonemeToken {
  final String phoneme;
  final String word;
  final int position;

  PhonemeToken({required this.phoneme, required this.word, required this.position});
}

class Tokenizer {
  final TokenizerOptions options;
  final G2PRegistry registry;

  Tokenizer({TokenizerOptions? options})
      : options = options ?? TokenizerOptions(),
        registry = options?.registry ?? g2pRegistry;

  List<String> tokenize(String text, {String? pos}) {
    if (text.trim().isEmpty) return [];
    final tokens = _processTokens(text, pos: pos);
    return tokens.map((t) => t.phoneme).toList();
  }

  String tokenizeToString(String text, {String? pos}) {
    final phonemes = tokenize(text, pos: pos);
    List<String> result = [];
    for (var phoneme in phonemes) {
      if (punctuation.contains(phoneme)) {
        if (result.isNotEmpty) {
          result[result.length - 1] += phoneme;
        } else {
          result.add(phoneme);
        }
      } else {
        result.add(phoneme);
      }
    }
    return result.join(options.separator);
  }

  List<PhonemeToken> tokenizeToTokens(String text, {String? pos}) {
    return _processTokens(text, pos: pos);
  }

  List<PhonemeToken> _processTokens(String text, {String? pos}) {
    // 1. Preprocess
    final expanded = expandText(text);

    // 2. Tokenize
    final tokenRegex = RegExp(r"([\u4e00-\u9fff\u3400-\u4dbf\uf900-\ufaff]+|\w+['']?\w*|[^\w\s\u4e00-\u9fff\u3400-\u4dbf\uf900-\ufaff])");
    final matches = tokenRegex.allMatches(expanded);
    final tokens = matches.map((m) => m.group(0)!).where((t) => t.trim().isNotEmpty).toList();

    // 3. POS Tagging
    final cleanWords = tokens.where((t) => !punctuation.contains(t)).toList();
    final posTags = simplePOSTagger.tagWords(cleanWords);

    List<PhonemeToken> results = [];
    int cleanWordIndex = 0;

    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (punctuation.contains(token)) {
        results.add(PhonemeToken(phoneme: token, word: token, position: i));
        continue;
      }

      final detectedPos = pos ?? (posTags.length > cleanWordIndex ? posTags[cleanWordIndex].pos : null);
      cleanWordIndex++;

      final lang = detectLanguage(token) ?? options.language;
      String phoneme;

      if (options.format == "zhuyin" && lang == "zh") {
        final p = registry.findBestProcessor(token, language: lang);
        if (p is ChineseG2P) {
          phoneme = p.textToZhuyin(token);
        } else {
          phoneme = _predict(token, lang, detectedPos);
        }
      } else {
        phoneme = _predict(token, lang, detectedPos);
      }

      if (options.separator != " ") {
        phoneme = phoneme.replaceAll(" ", options.separator);
      }

      results.add(PhonemeToken(phoneme: phoneme, word: token, position: i));
    }

    return results;
  }

  String _predict(String token, String? language, String? pos) {
    final predicted = registry.predictPhonemes(token, language: language, pos: pos) ?? token;
    return _postProcess(predicted);
  }

  String _postProcess(String phonemes) {
    String result = phonemes;
    if (options.format == "arpabet") {
      result = ipaToArpabet(result);
      if (options.stripStress) {
        result = result.replaceAll(RegExp(r'[012]'), "");
      }
    } else if (options.format == "zhuyin") {
      // Handled per token
    } else {
      // IPA
      if (options.toneFormat == "arrow") {
        result = convertChineseTonesToArrows(result);
      }
      if (options.stripStress) {
        result = result.replaceAll(RegExp(r'[ˈˌ]'), "");
      }
    }
    return result;
  }
}
