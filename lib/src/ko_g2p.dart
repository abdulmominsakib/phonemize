import 'g2p.dart';

class KoreanG2P implements G2PProcessor {
  static const Map<String, String> _consonants = {
    'g': 'k', 'kk': 'k͈', 'k': 'kʰ',
    'n': 'n',
    'd': 't', 'tt': 't͈', 't': 'tʰ',
    'r': 'ɾ', 'l': 'l',
    'm': 'm',
    'b': 'p', 'pp': 'p͈', 'p': 'pʰ',
    's': 's', 'ss': 's͈',
    'j': 'tɕ', 'jj': 'tɕ͈', 'ch': 'tɕʰ',
    'h': 'h',
    'ng': 'ŋ',
    '': 'ʔ',
  };

  static const Map<String, String> _vowels = {
    'a': 'a', 'ae': 'ɛ', 'ya': 'ja', 'yae': 'jɛ',
    'eo': 'ʌ', 'e': 'e', 'yeo': 'jʌ', 'ye': 'je',
    'o': 'o', 'wa': 'wa', 'wae': 'wɛ', 'oe': 'we',
    'u': 'u', 'wo': 'wʌ', 'we': 'we', 'wi': 'wi',
    'eu': 'ɯ', 'ui': 'ɰi',
    'i': 'i',
  };

  static const Map<String, String> _finals = {
    'g': 'k̚', 'k': 'k̚', 'kk': 'k̚',
    'n': 'n',
    'd': 't̚', 's': 't̚', 'ss': 't̚', 't': 't̚', 'j': 't̚', 'ch': 't̚',
    'l': 'l',
    'm': 'm',
    'b': 'p̚', 'p': 'p̚',
    'ng': 'ŋ',
  };

  // Hangul Jamo Maps for transliteration
  static const List<String> _initials = [
    'g', 'kk', 'n', 'd', 'tt', 'r', 'm', 'b', 'pp', 's', 'ss', '', 'j', 'jj', 'ch', 'k', 't', 'p', 'h'
  ];
  static const List<String> _medials = [
    'a', 'ae', 'ya', 'yae', 'eo', 'e', 'yeo', 'ye', 'o', 'wa', 'wae', 'oe', 'yo', 'u', 'wo', 'we', 'wi', 'yu', 'eu', 'ui', 'i'
  ];
  static const List<String> _finalJamos = [
    '', 'g', 'kk', 'gs', 'n', 'nj', 'nh', 'd', 'l', 'lg', 'lm', 'lb', 'ls', 'lt', 'lp', 'lh', 'm', 'b', 'bs', 's', 'ss', 'ng', 'j', 'ch', 'k', 't', 'p', 'h'
  ];

  @override
  String get id => "ko-g2p";

  @override
  String get name => "Korean G2P Processor";

  @override
  List<String> get supportedLanguages => ["ko"];

  @override
  void addPronunciation(String word, String pronunciation) {}

  @override
  String? predict(String word, {String? language, String? pos}) {
    // 1. Transliterate Hangul to Romaja if needed
    final romaja = _transliterateHangul(word);
    
    // 2. Better syllable segmentation for romaja
    final lower = romaja.toLowerCase();
    List<_KoreanSyllable> decomposed = [];
    
    final syllableMatches = RegExp(r'([A-Z]?[a-z]+)').allMatches(romaja).map((m) => m.group(0)!).toList();
    
    if (syllableMatches.length <= 1 && romaja.length > 4) {
       decomposed = _segmentRomaja(lower);
    } else {
       decomposed = syllableMatches.map(_decomposeRomaja).toList();
    }

    if (decomposed.isEmpty) return word;

    // Liaison
    for (int i = 0; i < decomposed.length - 1; i++) {
      if (decomposed[i].finalPart.isNotEmpty && decomposed[i + 1].initial.isEmpty) {
        decomposed[i + 1].initial = decomposed[i].finalPart;
        decomposed[i].finalPart = '';
      }
    }

    String result = "";
    for (int i = 0; i < decomposed.length; i++) {
      final syl = decomposed[i];
      String initialIpa = _consonants[syl.initial] ?? syl.initial;
      final medialIpa = _vowels[syl.medial] ?? syl.medial;
      final finalIpa = _finals[syl.finalPart] ?? '';

      // Intervocalic voicing
      if (i > 0 && ['k', 't', 'p', 'tɕ'].contains(initialIpa)) {
        final prev = decomposed[i - 1];
        if (_vowels.containsKey(prev.medial) || ['n', 'm', 'ŋ', 'l'].contains(_finals[prev.finalPart])) {
          final voiced = {'k': 'ɡ', 't': 'd', 'p': 'b', 'tɕ': 'dʑ'};
          initialIpa = voiced[initialIpa] ?? initialIpa;
        }
      }
      result += initialIpa + medialIpa + finalIpa;
    }

    return result.replaceAll('ʔ', ''); // Remove silent initial marker for output
  }

  String _transliterateHangul(String text) {
    String result = "";
    for (var i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);
      if (code >= 0xAC00 && code <= 0xD7AF) {
        final offset = code - 0xAC00;
        final initialIdx = offset ~/ (21 * 28);
        final medialIdx = (offset ~/ 28) % 21;
        final finalIdx = offset % 28;
        
        // Capitalize each syllable to help segmenter
        String syl = _initials[initialIdx] + _medials[medialIdx] + _finalJamos[finalIdx];
        if (syl.isNotEmpty) {
          result += syl[0].toUpperCase() + syl.substring(1);
        }
      } else {
        result += text[i];
      }
    }
    return result;
  }

  List<_KoreanSyllable> _segmentRomaja(String text) {
    List<_KoreanSyllable> syllables = [];
    String remaining = text;
    
    while (remaining.isNotEmpty) {
      final syl = _decomposeRomaja(remaining);
      if (syl.medial.isEmpty) break;
      
      syllables.add(syl);
      
      int consumed = syl.initial.length + syl.medial.length + syl.finalPart.length;
      if (consumed == 0) break;
      remaining = remaining.substring(consumed);
    }
    return syllables;
  }

  _KoreanSyllable _decomposeRomaja(String syllable) {
    final lower = syllable.toLowerCase();
    String initial = '';
    String medial = '';
    String finalPart = '';

    final vowelKeys = _vowels.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    for (final v in vowelKeys) {
      final index = lower.indexOf(v);
      if (index != -1) {
        medial = v;
        initial = lower.substring(0, index);
        finalPart = lower.substring(index + v.length);
        
        for (final v2 in vowelKeys) {
           if (finalPart.contains(v2)) {
              finalPart = finalPart.substring(0, finalPart.indexOf(v2));
              break;
           }
        }
        break;
      }
    }

    return _KoreanSyllable(initial: initial, medial: medial, finalPart: finalPart);
  }
}

class _KoreanSyllable {
  String initial;
  String medial;
  String finalPart;
  _KoreanSyllable({required this.initial, required this.medial, required this.finalPart});
}
