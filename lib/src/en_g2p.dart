import 'package:characters/characters.dart';
import 'g2p.dart';
import 'en_gb.dart';
import 'en_dict.dart';
import 'en_homographs.dart';

enum EnglishDialect { enUS, enGB }

class EnglishG2P implements G2PProcessor {
  final bool disableDict;
  final EnglishDialect dialect;
  final Map<String, String> _customDict = {};

  EnglishG2P({this.disableDict = false, this.dialect = EnglishDialect.enUS});

  @override
  String get id => "en-g2p";

  @override
  String get name => "English G2P Processor";

  @override
  List<String> get supportedLanguages => ["en", "en-US", "en-GB"];

  @override
  void addPronunciation(String word, String pronunciation) {
    _customDict[word.toLowerCase()] = pronunciation;
  }

  @override
  String? predict(String word, {String? language, String? pos}) {
    final tag = language?.toLowerCase();
    if (tag != null) {
      final primary = tag.contains("-") ? tag.split("-")[0] : tag;
      if (primary != "en") return null;
    }

    final lowerWord = word.toLowerCase();
    if (_customDict.containsKey(lowerWord)) return _customDict[lowerWord];

    // Dialect routing logic (mimicking JS)
    final regionMatch = RegExp(r'^en(?:-[a-z]{4})?-([a-z]{2}|\d{3})(?:$|-)').firstMatch(tag ?? '');
    final region = regionMatch?.group(1);
    
    EnglishDialect currentDialect = 
      region == "gb" ? EnglishDialect.enGB :
      region == "us" ? EnglishDialect.enUS :
      dialect;

    String base = _predictInternal(lowerWord, pos: pos);

    if (currentDialect == EnglishDialect.enGB) {
      return transformAmericanToRP(word, base);
    }

    return base;
  }

  String _predictInternal(String word, {String? pos}) {
    final lowerWord = word.toLowerCase();

    // 1. Hyphenated compounds
    if (lowerWord.contains('-')) {
      final parts = lowerWord.split('-');
      if (parts.length == 2) {
        final part1 = _predictInternal(parts[0], pos: pos);
        final part2 = _predictInternal(parts[1], pos: pos);
        // Remove stress from first part, add to second part for compound stress pattern
        final cleanPart1 = part1.replaceAll('ˈ', '');
        final cleanPart2 = part2.replaceAll('ˈ', '');
        return '$cleanPart1ˈ$cleanPart2';
      }
    }

    // 2. Direct lookups
    if (!disableDict) {
      final known = _wellKnown(lowerWord, pos: pos, skipMorphology: true);
      if (known != null) return known;
    }

    // 3. Morphological analysis (for unknown words)
    final morph = _tryMorphologicalAnalysis(lowerWord);
    if (morph != null) return morph;

    // 4. Decomposition
    final decomposition = _tryDecomposition(lowerWord);
    if (decomposition != null && decomposition.length > 1) {
      final pronunciations = decomposition.map((part) => _wellKnown(part)?.replaceAll('ˈ', ''));
      if (pronunciations.every((p) => p != null)) {
        return 'ˈ${pronunciations.join('ˈ')}';
      }
    }

    // 5. Acronyms
    if (RegExp(r'^([A-Z]\.?){2,8}$').hasMatch(word)) {
      final containsPeriods = word.contains('.');
      final letters = word.replaceAll('.', '').split('');
      final letterProns = letters.map((l) => _wellKnown(l.toLowerCase()));
      if (letterProns.every((p) => p != null)) {
        if (containsPeriods) {
          return letterProns.map((p) => p!.replaceAll('ˈ', '')).join('');
        } else {
          return letterProns.map((p) => 'ˈ${p!.replaceAll('ˈ', '')}').join('');
        }
      }
    }

    // 6. Syllabification and Rule-based G2P
    final syllables = _syllabify(lowerWord);
    final stressedIndex = _assignStress(syllables, lowerWord);

    final syllableIPA = <String>[];
    for (int i = 0; i < syllables.length; i++) {
      syllableIPA.add(_syllableToIPA(
        syllables[i],
        i,
        i == stressedIndex,
        i == syllables.length - 1,
      ));
    }

    if (syllableIPA.isNotEmpty) {
      String result = syllableIPA.join('');
      if (syllables.length > 1 && stressedIndex >= 0) {
        int charIndex = 0;
        for (int i = 0; i < stressedIndex; i++) {
          charIndex += syllableIPA[i].length;
        }
        result = '${result.substring(0, charIndex)}ˈ${result.substring(charIndex)}';
      }
      return result;
    }

    return lowerWord;
  }

  String? _wellKnown(String word, {String? pos, bool skipMorphology = false}) {
    if (pos != null && enHomographs.containsKey(word)) {
      final entries = enHomographs[word] as List;
      for (final entry in entries) {
        if (entry['pos'] == pos) return entry['pronunciation'];
        if (entry['pos'].toString().startsWith("!") && entry['pos'].toString().substring(1) != pos) {
          return entry['pronunciation'];
        }
      }
    }
    if (_customDict.containsKey(word)) return _customDict[word];
    if (enDict.containsKey(word)) return enDict[word];

    if (skipMorphology) return null;
    return _tryMorphologicalAnalysis(word);
  }

  String? _tryMorphologicalAnalysis(String word) {
    // Plurals -s, -es
    if (word.endsWith('s') && !word.endsWith('ss') && word.length > 2) {
      final singular = word.substring(0, word.length - 1);
      final base = _wellKnown(singular, skipMorphology: true);
      if (base != null) {
        final last = base.characters.last;
        if (['s', 'z', 'ʃ', 'ʒ', 'tʃ', 'dʒ'].contains(last)) return '$baseɪz';
        if (['p', 't', 'k', 'f', 'θ'].contains(last)) return '${base}s';
        return '${base}z';
      }
    }

    // Possessives 's
    if (word.endsWith("'s") && word.length > 3) {
      final stem = word.substring(0, word.length - 2);
      final base = _wellKnown(stem, skipMorphology: true);
      if (base != null) {
        final last = base.characters.last;
        if (['s', 'z', 'ʃ', 'ʒ', 'tʃ', 'dʒ'].contains(last)) return '$baseɪz';
        if (['p', 't', 'k', 'f', 'θ'].contains(last)) return '${base}s';
        return '${base}z';
      }
    }

    // -ed
    if (word.endsWith('ed') && word.length > 3) {
      final stem = word.substring(0, word.length - 2);
      final base = _wellKnown(stem, skipMorphology: true);
      if (base != null) {
        final last = base.characters.last;
        if (['t', 'd'].contains(last)) return '$baseɪd';
        if (['p', 'k', 's', 'ʃ', 'tʃ', 'f', 'θ'].contains(last)) return '${base}t';
        return '${base}d';
      }
    }

    // -ing
    if (word.endsWith('ing') && word.length > 4) {
      final stem = word.substring(0, word.length - 3);
      final base = _wellKnown(stem, skipMorphology: true);
      if (base != null) return '$baseɪŋ';
      
      // running -> run
      final shortStem = word.substring(0, word.length - 4);
      if (word.length > 4 && word[word.length - 4] == shortStem[shortStem.length - 1]) {
        final baseShort = _wellKnown(shortStem, skipMorphology: true);
        if (baseShort != null) return '$baseShortɪŋ';
      }
    }

    // -ally / -ly
    if (word.endsWith('ally') && word.length > 4) {
      final stem = word.substring(0, word.length - 2);
      final base = _wellKnown(stem, skipMorphology: true) ?? _predictInternal(stem);
      return '${base.replaceAll(RegExp(r'ə$'), '')}əli';
    }
    if (word.endsWith('ly') && word.length > 2) {
      final stem = word.substring(0, word.length - 2);
      final base = _wellKnown(stem, skipMorphology: true) ?? _predictInternal(stem);
      return '${base}li';
    }

    // -able
    if (word.endsWith('able') && word.length > 5) {
      String stem = word.substring(0, word.length - 4);
      String base = _wellKnown(stem, skipMorphology: true) ?? _predictInternal(stem);
      if (enDict.containsKey(stem)) return '${base.replaceAll(RegExp(r'ə$'), '')}əbəl';
      
      stem = word.substring(0, word.length - 3);
      base = _wellKnown(stem, skipMorphology: true) ?? _predictInternal(stem);
      return '$baseəbəl';
    }

    // -logy
    if (word.endsWith('logy') && word.length > 4) {
      final stem = word.substring(0, word.length - 4);
      final base = _wellKnown(stem, skipMorphology: true) ?? _predictInternal(stem);
      return '${base.replaceAll(RegExp(r'ə$'), '')}lədʒi';
    }

    return null;
  }

  List<String>? _tryDecomposition(String word) {
    if (word.length < 8) return null;
    final dp = List<List<String>?>.filled(word.length + 1, null);
    dp[0] = [];
    for (int i = 1; i <= word.length; i++) {
      for (int j = 0; j < i; j++) {
        final chunk = word.substring(j, i);
        if (dp[j] != null && enDict.containsKey(chunk)) {
          final next = [...dp[j]!, chunk];
          if (dp[i] == null || next.length < dp[i]!.length) {
            dp[i] = next;
          }
        }
      }
    }
    return dp[word.length];
  }

  List<String> _syllabify(String word) {
    if (word.length <= 3) return [word];
    final chars = word.split('');
    final syllables = <String>[];
    String current = '';
    int i = 0;
    while (i < chars.length) {
      final start = i;
      String nucleus = '';
      while (i < chars.length && _vowels.contains(chars[i])) {
        nucleus += chars[i];
        i++;
      }
      String consonants = '';
      while (i < chars.length && _consonants.contains(chars[i])) {
        consonants += chars[i];
        i++;
      }

      if (i == start) {
        if (chars[i] == "'") { i++; continue; }
        if (syllables.isNotEmpty && current.isEmpty) {
          syllables[syllables.length - 1] += chars[i];
        } else {
          current += chars[i];
        }
        i++;
        continue;
      }

      if (nucleus.isNotEmpty) {
        if (consonants.isEmpty) {
          current += nucleus;
          syllables.add(current);
          current = '';
        } else if (consonants.length == 1) {
          current += nucleus;
          syllables.add(current);
          current = consonants;
        } else {
          int split = 0;
          while (split < consonants.length) {
            if (_validOnsets.contains(consonants.substring(split))) break;
            split++;
          }
          syllables.add(current + nucleus + consonants.substring(0, split));
          current = consonants.substring(split);
        }
      } else {
        current += consonants;
      }
    }
    if (current.isNotEmpty) syllables.add(current);

    // Merge silent 'e'
    if (syllables.length > 1 && syllables.last == 'e') {
      final last = syllables.removeLast();
      syllables[syllables.length - 1] += last;
    }
    // Merge consonant-only syllables
    for (int j = syllables.length - 1; j > 0; j--) {
      if (syllables[j].split('').every((c) => _consonants.contains(c))) {
        syllables[j - 1] += syllables.removeAt(j);
      }
    }
    return syllables.where((s) => s.isNotEmpty).toList();
  }

  int _assignStress(List<String> syllables, String word) {
    if (syllables.length <= 1) return 0;
    
    for (final rule in _suffixRules) {
      if (rule.attractsStress && RegExp(rule.pattern).hasMatch(word)) {
        return (syllables.length - 2).clamp(0, syllables.length - 1);
      }
    }
    
    if (RegExp(r'(tion|sion|cial|tial)$').hasMatch(word)) return (syllables.length - 2).clamp(0, syllables.length - 1);
    if ((word.endsWith('ance') || word.endsWith('ence')) && syllables.length >= 3) return 1;
    if (word.endsWith('ic') && syllables.length > 1) return (syllables.length - 2).clamp(0, syllables.length - 1);

    const weakPrefixes = ['un', 're', 'pre', 'dis', 'mis', 'over', 'under', 'out'];
    for (final p in weakPrefixes) {
      if (word.startsWith(p) && syllables.length > 2) return 1;
    }

    if (syllables.length == 2) {
      if (['be', 'de', 're', 'un', 'in', 'ex', 'pre'].any((p) => word.startsWith(p))) return 1;
      return 0;
    }

    if (syllables.length >= 3) {
      if (_isLikelyCompound(word, syllables)) return 0;
      return _isSyllableHeavy(syllables[syllables.length - 2]) ? syllables.length - 2 : (syllables.length - 3).clamp(0, syllables.length - 1);
    }
    return 0;
  }

  bool _isSyllableHeavy(String s) {
    const digraphs = ['aa', 'ai', 'au', 'aw', 'ay', 'ea', 'ee', 'ei', 'eu', 'ey', 'ie', 'oa', 'oo', 'ou', 'ow', 'oy', 'ue', 'ui'];
    if (digraphs.any((d) => s.contains(d))) return true;
    bool vowel = false;
    int c = 0;
    for (final char in s.split('')) {
      if (_vowels.contains(char)) { vowel = true; c = 0; }
      else if (vowel && _consonants.contains(char)) {
        c++;
      }
    }
    return c >= 1;
  }

  bool _isLikelyCompound(String word, List<String> syllables) {
    if (syllables.length < 2) return false;
    return [
      RegExp(r'\w{4,}wide$'), RegExp(r'\w{3,}land$'), RegExp(r'\w{3,}work$'),
      RegExp(r'\w{3,}time$'), RegExp(r'\w{3,}way$'), RegExp(r'\w{3,}ward$'),
      RegExp(r'hundred'), RegExp(r'\w{3,}side$'), RegExp(r'\w{3,}where$')
    ].any((r) => r.hasMatch(word));
  }

  String _syllableToIPA(String syllable, int index, bool isStressed, bool isLast) {
    for (final rule in _suffixRules) {
      if (RegExp(rule.pattern).hasMatch(syllable)) return rule.ipa;
    }

    String remaining = syllable.replaceAllMapped(RegExp(r'([b-df-hj-np-tv-z])\1'), (m) => m.group(1)!);
    final silentE = isLast && syllable.length > 1 && syllable.endsWith('e') && 
                    !syllable.endsWith('ee') && !syllable.endsWith('le') && !syllable.endsWith('he') && 
                    !syllable.endsWith('tte') && !syllable.endsWith('ght') && !syllable.endsWith('se') &&
                    _consonants.contains(syllable[syllable.length - 2]);
    if (silentE) remaining = remaining.substring(0, remaining.length - 1);

    final phonemes = <String>[];
    while (remaining.isNotEmpty) {
      bool matched = false;
      for (final rule in _phonemeRules) {
        final match = RegExp(rule.pattern).firstMatch(remaining);
        if (match != null && match.start == 0) {
          phonemes.add(rule.ipa);
          remaining = remaining.substring(match.group(0)!.length);
          matched = true;
          break;
        }
      }
      if (!matched) remaining = remaining.substring(1);
    }

    // Vowel Reduction
    if (!isStressed && index > 0 && !isLast) {
      const reductions = {'æ': 'ə', 'ɛ': 'ə', 'ɑ': 'ə', 'ʌ': 'ə'};
      for (int i = 0; i < phonemes.length; i++) {
        if (reductions.containsKey(phonemes[i])) phonemes[i] = reductions[phonemes[i]]!;
      }
    }
    if (!isStressed && isLast && index > 0) {
      const reductions = {'æ': 'ə', 'ɛ': 'ɪ', 'ɑ': 'ə', 'ʌ': 'ə'};
      for (int i = 0; i < phonemes.length; i++) {
        if (reductions.containsKey(phonemes[i])) phonemes[i] = reductions[phonemes[i]]!;
      }
    }

    // Magic E
    if (silentE && isStressed && phonemes.isNotEmpty) {
      const magic = {'æ': 'eɪ', 'ɛ': 'i', 'ɪ': 'aɪ', 'ɑ': 'oʊ', 'ʌ': 'ju'};
      for (int i = phonemes.length - 1; i >= 0; i--) {
        if (magic.containsKey(phonemes[i])) {
          phonemes[i] = magic[phonemes[i]]!;
          break;
        }
      }
    }

    return phonemes.join('');
  }

  static final _vowels = {'a', 'e', 'i', 'o', 'u', 'y'};
  static final _consonants = {'b', 'c', 'd', 'f', 'g', 'h', 'j', 'k', 'l', 'm', 'n', 'p', 'q', 'r', 's', 't', 'v', 'w', 'x', 'y', 'z'};
  static final _validOnsets = {'b', 'bl', 'br', 'c', 'ch', 'cl', 'cr', 'd', 'dr', 'dw', 'f', 'fl', 'fr', 'g', 'gl', 'gr', 'gu', 'h', 'j', 'k', 'kl', 'kn', 'kr', 'l', 'm', 'n', 'p', 'ph', 'pl', 'pr', 'ps', 'qu', 'r', 'rh', 's', 'sc', 'sch', 'scr', 'sh', 'sk', 'sl', 'sm', 'sn', 'sp', 'sph', 'spl', 'spr', 'st', 'str', 'sv', 'sw', 't', 'th', 'thr', 'tr', 'ts', 'tw', 'v', 'w', 'wh', 'wr', 'x', 'y', 'z'};

  static const _suffixRules = [
    (pattern: r'^tion$', ipa: 'ʃən', attractsStress: false),
    (pattern: r'^sion$', ipa: 'ʒən', attractsStress: false),
    (pattern: r'^cial$', ipa: 'ʃəl', attractsStress: false),
    (pattern: r'^tial$', ipa: 'ʃəl', attractsStress: false),
    (pattern: r'^ture$', ipa: 'tʃɚ', attractsStress: false),
    (pattern: r'^sure$', ipa: 'ʒɚ', attractsStress: false),
    (pattern: r'^geous$', ipa: 'dʒəs', attractsStress: false),
    (pattern: r'^cious$', ipa: 'ʃəs', attractsStress: false),
    (pattern: r'^tious$', ipa: 'ʃəs', attractsStress: false),
    (pattern: r'^eous$', ipa: 'iəs', attractsStress: false),
    (pattern: r'^ous$', ipa: 'əs', attractsStress: false),
    (pattern: r'^ious$', ipa: 'iəs', attractsStress: false),
    (pattern: r'^uous$', ipa: 'juəs', attractsStress: false),
    (pattern: r'^able$', ipa: 'əbəl', attractsStress: false),
    (pattern: r'^ible$', ipa: 'əbəl', attractsStress: false),
    (pattern: r'^ance$', ipa: 'əns', attractsStress: false),
    (pattern: r'^ence$', ipa: 'əns', attractsStress: false),
    (pattern: r'^ness$', ipa: 'nəs', attractsStress: false),
    (pattern: r'^ment$', ipa: 'mənt', attractsStress: false),
    (pattern: r'^less$', ipa: 'ləs', attractsStress: false),
    (pattern: r'^ful$', ipa: 'fəl', attractsStress: false),
    (pattern: r'^ly$', ipa: 'li', attractsStress: false),
    (pattern: r'^er$', ipa: 'ɚ', attractsStress: false),
    (pattern: r'^ers$', ipa: 'ɚz', attractsStress: false),
    (pattern: r'^est$', ipa: 'əst', attractsStress: false),
    (pattern: r'^ing$', ipa: 'ɪŋ', attractsStress: false),
    (pattern: r'^ed$', ipa: 'd', attractsStress: false),
    (pattern: r'^es$', ipa: 'z', attractsStress: false),
    (pattern: r'^s$', ipa: 'z', attractsStress: false),
    (pattern: r'^age$', ipa: 'ɪdʒ', attractsStress: false),
    (pattern: r'^ive$', ipa: 'ɪv', attractsStress: false),
    (pattern: r'^ism$', ipa: 'ɪzəm', attractsStress: false),
    (pattern: r'^ist$', ipa: 'ɪst', attractsStress: false),
    (pattern: r'^ity$', ipa: 'əti', attractsStress: false),
    (pattern: r'^al$', ipa: 'əl', attractsStress: false),
    (pattern: r'^ic$', ipa: 'ɪk', attractsStress: true),
    (pattern: r'^ics$', ipa: 'ɪks', attractsStress: true),
    (pattern: r'^lity$', ipa: 'ləti', attractsStress: false),
    (pattern: r'^ty$', ipa: 'ti', attractsStress: false),
    (pattern: r'^ary$', ipa: 'ɛri', attractsStress: false),
    (pattern: r'^ory$', ipa: 'ɔri', attractsStress: false),
    (pattern: r'^ery$', ipa: 'ɛri', attractsStress: false),
    (pattern: r'^ry$', ipa: 'ri', attractsStress: false),
    (pattern: r'^y$', ipa: 'i', attractsStress: false),
    (pattern: r'^le$', ipa: 'əl', attractsStress: false),
  ];

  static const _phonemeRules = [
    (pattern: r'^pn', ipa: 'n'), (pattern: r'^ps', ipa: 's'), (pattern: r'^pt', ipa: 't'),
    (pattern: r'^kn', ipa: 'n'), (pattern: r'^gn', ipa: 'n'), (pattern: r'^wr', ipa: 'ɹ'),
    (pattern: r'^mb$', ipa: 'm'), (pattern: r'^ght', ipa: 't'), (pattern: r'^gh$', ipa: ''),
    (pattern: r'^gh', ipa: 'ɡ'), (pattern: r'^lm', ipa: 'm'), (pattern: r'^tsch', ipa: 'tʃ'),
    (pattern: r'^sch', ipa: 'sk'), (pattern: r'^she', ipa: 'ʃi'), (pattern: r'^he', ipa: 'hi'),
    (pattern: r'^ch', ipa: 'tʃ'), (pattern: r'^ck', ipa: 'k'), (pattern: r'^ggi', ipa: 'ɡi'),
    (pattern: r'^gge', ipa: 'ɡe'), (pattern: r'^ggy', ipa: 'ɡi'), (pattern: r'^gg', ipa: 'ɡ'),
    (pattern: r'^dg', ipa: 'dʒ'), (pattern: r'^ph', ipa: 'f'), (pattern: r'^sh', ipa: 'ʃ'),
    (pattern: r'^thr', ipa: 'θɹ'), (pattern: r'^the', ipa: 'ðə'), (pattern: r'^th(?=[aeiou])', ipa: 'ð'),
    (pattern: r'^th', ipa: 'θ'), (pattern: r'^tch', ipa: 'tʃ'), (pattern: r'^wh', ipa: 'w'),
    (pattern: r'^qu', ipa: 'kw'), (pattern: r'^ng', ipa: 'ŋ'), (pattern: r'^oo', ipa: 'uː'),
    (pattern: r'^ou', ipa: 'aʊ'), (pattern: r'^ow(?=[snmk])', ipa: 'aʊ'), (pattern: r'^ow', ipa: 'oʊ'),
    (pattern: r'^oy', ipa: 'ɔɪ'), (pattern: r'^oi', ipa: 'ɔɪ'), (pattern: r'^au', ipa: 'ɔ'),
    (pattern: r'^aw', ipa: 'ɔ'), (pattern: r'^ay', ipa: 'eɪ'), (pattern: r'^ai', ipa: 'eɪ'),
    (pattern: r'^ea', ipa: 'i'), (pattern: r'^ee', ipa: 'i'), (pattern: r'^ie', ipa: 'i'),
    (pattern: r'^ei', ipa: 'eɪ'), (pattern: r'^ey', ipa: 'eɪ'), (pattern: r'^ight', ipa: 'aɪt'),
    (pattern: r'^oa', ipa: 'oʊ'), (pattern: r'^ross', ipa: 'ɹoʊs'), (pattern: r'^oss', ipa: 'ɔs'),
    (pattern: r'^eu', ipa: 'ju'), (pattern: r'^ew', ipa: 'u'), (pattern: r'^ue', ipa: 'u'),
    (pattern: r'^ui', ipa: 'u'), (pattern: r'^arr', ipa: 'æɹ'), (pattern: r'^ar', ipa: 'ɑɹ'),
    (pattern: r'^er', ipa: 'ɚ'), (pattern: r'^ir', ipa: 'ɝ'), (pattern: r'^or', ipa: 'ɔɹ'),
    (pattern: r'^ur', ipa: 'ɝ'), (pattern: r'^ear', ipa: 'ɪɹ'), (pattern: r'^eer', ipa: 'ɪɹ'),
    (pattern: r'^ier', ipa: 'ɪɹ'), (pattern: r'^our', ipa: 'aʊɹ'), (pattern: r'^air', ipa: 'ɛɹ'),
    (pattern: r'^are', ipa: 'ɛɹ'), (pattern: r'^c(?=[eiy])', ipa: 's'), (pattern: r'^g(?=[eiy])', ipa: 'dʒ'),
    (pattern: r'^s(?=[eiy])', ipa: 's'), (pattern: r'^spr', ipa: 'spɹ'), (pattern: r'^str', ipa: 'stɹ'),
    (pattern: r'^scr', ipa: 'skɹ'), (pattern: r'^spl', ipa: 'spl'), (pattern: r'^squ', ipa: 'skw'),
    (pattern: r'^shr', ipa: 'ʃɹ'), (pattern: r'^bl', ipa: 'bl'), (pattern: r'^br', ipa: 'bɹ'),
    (pattern: r'^cl', ipa: 'kl'), (pattern: r'^cr', ipa: 'kɹ'), (pattern: r'^dr', ipa: 'dɹ'),
    (pattern: r'^fl', ipa: 'fl'), (pattern: r'^fr', ipa: 'fɹ'), (pattern: r'^gl', ipa: 'ɡl'),
    (pattern: r'^gr', ipa: 'ɡɹ'), (pattern: r'^pl', ipa: 'pl'), (pattern: r'^pr', ipa: 'pɹ'),
    (pattern: r'^sl', ipa: 'sl'), (pattern: r'^sm', ipa: 'sm'), (pattern: r'^sn', ipa: 'sn'),
    (pattern: r'^sp', ipa: 'sp'), (pattern: r'^st', ipa: 'st'), (pattern: r'^sw', ipa: 'sw'),
    (pattern: r'^two', ipa: 'tu'), (pattern: r'^tr', ipa: 'tɹ'), (pattern: r'^tw', ipa: 'tw'),
    (pattern: r'^b', ipa: 'b'), (pattern: r'^c', ipa: 'k'), (pattern: r'^d', ipa: 'd'),
    (pattern: r'^f', ipa: 'f'), (pattern: r'^g', ipa: 'ɡ'), (pattern: r'^h', ipa: 'h'),
    (pattern: r'^j', ipa: 'dʒ'), (pattern: r'^k', ipa: 'k'), (pattern: r'^l', ipa: 'l'),
    (pattern: r'^m', ipa: 'm'), (pattern: r'^n', ipa: 'n'), (pattern: r'^p', ipa: 'p'),
    (pattern: r'^r', ipa: 'ɹ'), (pattern: r'^s', ipa: 's'), (pattern: r'^t', ipa: 't'),
    (pattern: r'^v', ipa: 'v'), (pattern: r'^w', ipa: 'w'), (pattern: r'^x', ipa: 'ks'),
    (pattern: r'^y(?=[aeiou])', ipa: 'j'), (pattern: r'^y', ipa: 'aɪ'), (pattern: r'^z', ipa: 'z'),
    (pattern: r'^a', ipa: 'æ'), (pattern: r'^e', ipa: 'ɛ'), (pattern: r'^i', ipa: 'ɪ'),
    (pattern: r'^o', ipa: 'ɑ'), (pattern: r'^u', ipa: 'ʌ'),
  ];
}
