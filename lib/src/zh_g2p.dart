import 'package:pinyin/pinyin.dart';
import 'g2p.dart';
import 'utils.dart';

class ChineseG2P implements G2PProcessor {
  static const Map<String, String> _pinyinToIpa = {
    // Initials
    'b': 'p', 'p': 'pʰ', 'd': 't', 't': 'tʰ', 'g': 'k', 'k': 'kʰ',
    'j': 'tɕ', 'q': 'tɕʰ', 'zh': 'ʈʂ', 'ch': 'ʈʂʰ', 'z': 'ts', 'c': 'tsʰ',
    'f': 'f', 'x': 'ɕ', 'sh': 'ʂ', 'r': 'ʐ', 's': 's', 'h': 'x',
    'm': 'm', 'n': 'n', 'l': 'l', 'w': 'w', 'y': 'j',
    // Finals
    'a': 'a', 'o': 'o', 'e': 'ə', 'i': 'i', 'u': 'u', 'ü': 'y', 'v': 'y',
    'ai': 'aɪ', 'ei': 'eɪ', 'ao': 'ɑʊ', 'ou': 'oʊ',
    'an': 'an', 'en': 'ən', 'ang': 'ɑŋ', 'eng': 'əŋ', 'ong': 'ʊŋ', 'er': 'ɚ',
    'ia': 'ia', 'ie': 'iɛ', 'iao': 'iɑʊ', 'iu': 'ioʊ', 'iou': 'ioʊ', 'ian': 'iɛn', 'in': 'in', 'iang': 'iɑŋ', 'ing': 'iŋ', 'iong': 'iʊŋ',
    'ua': 'ua', 'uo': 'uɔ', 'uai': 'uaɪ', 'ui': 'ueɪ', 'uei': 'ueɪ', 'uan': 'uan', 'un': 'uən', 'uen': 'uən', 'uang': 'uɑŋ', 'ueng': 'uəŋ',
    'üe': 'yɛ', 've': 'yɛ', 'üan': 'yɛn', 'van': 'yɛn', 'ün': 'yn', 'vn': 'yn',
    // Special
    'zhi': 'ʈʂɨ', 'chi': 'ʈʂʰɨ', 'shi': 'ʂɨ', 'ri': 'ʐɨ', 'zi': 'tsɨ', 'ci': 'tsʰɨ', 'si': 'sɨ',
  };

  static const Map<int, String> _toneMarks = {
    1: '˥˥', 2: '˧˥', 3: '˧˩˧', 4: '˥˩', 5: '˧', 0: '',
  };

  @override
  String get id => "zh-g2p";

  @override
  String get name => "Chinese G2P Processor";

  @override
  List<String> get supportedLanguages => ["zh"];

  @override
  void addPronunciation(String word, String pronunciation) {}

  @override
  String? predict(String word, {String? language, String? pos}) {
    return textToIPA(word);
  }

  String textToIPA(String text) {
    if (text.trim().isEmpty) return '';
    final results = _textToPinyinResults(text);
    return results.map((r) => r.ipa).join(' ');
  }

  String textToZhuyin(String text) {
    if (text.trim().isEmpty) return '';
    final results = _textToPinyinResults(text);
    return results.map((r) => _isChinese(r.word) ? pinyinToZhuyin(r.pinyin) : r.word).join(' ');
  }

  List<({String pinyin, int tone, String ipa, String word})> _textToPinyinResults(String text) {
    final List<({String pinyin, int tone, String ipa, String word})> results = [];
    
    // Using pinyin package
    final pinyinStr = PinyinHelper.getPinyin(text, format: PinyinFormat.WITH_TONE_NUMBER);
    final pinyinList = pinyinStr.split(' ');

    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      if (_isChinese(char)) {
        final p = pinyinList.length > i ? pinyinList[i] : char;
        final parsed = _parsePinyinWithTone(p);
        final ipa = _pinyinToIPA(parsed.syllable, parsed.tone);
        results.add((pinyin: p, tone: parsed.tone, ipa: ipa, word: char));
      } else {
        results.add((pinyin: char, tone: 0, ipa: char, word: char));
      }
    }
    return results;
  }

  String _pinyinToIPA(String pinyin, int tone) {
    if (_pinyinToIpa.containsKey(pinyin)) {
      return _pinyinToIpa[pinyin]! + (_toneMarks[tone] ?? '');
    }

    final decomposed = _decomposePinyin(pinyin);
    final initialIpa = _pinyinToIpa[decomposed.initial] ?? '';
    final finalIpa = _pinyinToIpa[decomposed.finalPart] ?? decomposed.finalPart;
    
    return initialIpa + finalIpa + (_toneMarks[tone] ?? '');
  }

  ({String initial, String finalPart}) _decomposePinyin(String pinyin) {
    for (final initial in ['zh', 'ch', 'sh']) {
      if (pinyin.startsWith(initial)) return (initial: initial, finalPart: pinyin.substring(2));
    }
    const initials = ['b', 'p', 'm', 'f', 'd', 't', 'n', 'l', 'g', 'k', 'h', 'j', 'q', 'x', 'r', 'z', 'c', 's', 'y', 'w'];
    for (final initial in initials) {
      if (pinyin.startsWith(initial)) return (initial: initial, finalPart: pinyin.substring(1));
    }
    return (initial: '', finalPart: pinyin);
  }

  ({String syllable, int tone}) _parsePinyinWithTone(String p) {
    final match = RegExp(r'^(.+?)([1-5]?)$').firstMatch(p);
    if (match != null) {
      final syllable = match.group(1)!;
      final toneStr = match.group(2);
      final tone = toneStr != null ? int.parse(toneStr) : 5;
      return (syllable: syllable, tone: tone);
    }
    return (syllable: p, tone: 5);
  }

  bool _isChinese(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 0x4e00 && code <= 0x9fff) || (code >= 0x3400 && code <= 0x4dbf);
  }
}
