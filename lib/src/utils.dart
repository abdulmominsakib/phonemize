import 'consts.dart';

/// Convert IPA phonetic notation to ARPABET format
String ipaToArpabet(String ipa) {
  if (ipa.trim().isEmpty) return "";

  final List<String> result = [];
  int i = 0;

  while (i < ipa.length) {
    final char = ipa[i];

    if (char == "ː") {
      i++;
      continue;
    }

    if (ipaToStressMap.containsKey(char)) {
      final stress = ipaToStressMap[char]!;
      i++;
      final next = _getNextPhoneme(ipa, i);
      if (next != null) {
        result.add(next.arpabet + stress);
        i += next.length;
      }
      continue;
    }

    if (i + 1 < ipa.length) {
      final twoChar = ipa.substring(i, i + 2);
      if (ipaToArpabetMap.containsKey(twoChar)) {
        result.add(ipaToArpabetMap[twoChar]!);
        i += 2;
        continue;
      }
    }

    if (ipaToArpabetMap.containsKey(char)) {
      result.add(ipaToArpabetMap[char]!);
      i++;
      continue;
    }

    if (char == ' ') {
      if (result.isNotEmpty && result.last != ' ') {
        result.add(' ');
      }
    } else if (char.trim().isNotEmpty) {
      result.add('undefined');
    }
    i++;
  }

  return result.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Convert ARPABET phonetic notation to IPA format
String arpabetToIpa(String arpabet) {
  if (arpabet.trim().isEmpty) return "";

  final phonemes = arpabet.split(RegExp(r'\s+')).where((p) => p.trim().isNotEmpty);
  final List<String> result = [];
  bool primaryStressFound = false;
  bool secondaryStressFound = false;

  for (final phoneme in phonemes) {
    final stressMatch = RegExp(r'([012])$').firstMatch(phoneme);
    final stress = stressMatch?.group(1) ?? "";
    final basePhoneme = phoneme.replaceAll(RegExp(r'[012]$'), "");

    final ipaPhoneme = arpabetToIpaMap[basePhoneme];
    if (ipaPhoneme != null) {
      result.add(ipaPhoneme);
      if (stress == "1") {
        primaryStressFound = true;
      } else if (stress == "2") {
        secondaryStressFound = true;
      }
    } else {
      result.add(phoneme);
    }
  }

  String finalResult = result.join("");
  if (primaryStressFound) {
    finalResult = "ˈ$finalResult";
  } else if (secondaryStressFound) {
    finalResult = "ˌ$finalResult";
  }

  return finalResult;
}

({String arpabet, int length})? _getNextPhoneme(String ipa, int startIndex) {
  if (startIndex + 1 < ipa.length) {
    final twoChar = ipa.substring(startIndex, startIndex + 2);
    if (ipaToArpabetMap.containsKey(twoChar)) {
      return (arpabet: ipaToArpabetMap[twoChar]!, length: 2);
    }
  }

  if (startIndex < ipa.length) {
    final oneChar = ipa[startIndex];
    if (ipaToArpabetMap.containsKey(oneChar)) {
      return (arpabet: ipaToArpabetMap[oneChar]!, length: 1);
    }
  }

  return null;
}

/// Convert Chinese IPA tone marks to arrow format
String convertChineseTonesToArrows(String ipa) {
  if (ipa.isEmpty) return ipa;
  
  String result = ipa;
  final toneKeys = chineseToneToArrow.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  
  for (final tonePattern in toneKeys) {
    final arrowSymbol = chineseToneToArrow[tonePattern]!;
    result = result.replaceAll(tonePattern, arrowSymbol);
  }
  
  return result;
}

/// Convert Chinese IPA arrow format back to Unicode tone marks
String convertChineseTonesToUnicode(String ipa) {
  if (ipa.isEmpty) return ipa;
  
  String result = ipa;
  final arrowToUnicode = <String, String>{};
  for (final entry in chineseToneToArrow.entries) {
    arrowToUnicode[entry.value] = entry.key;
  }
  
  final arrowKeys = arrowToUnicode.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  
  for (final arrowSymbol in arrowKeys) {
    final unicodePattern = arrowToUnicode[arrowSymbol]!;
    result = result.replaceAll(arrowSymbol, unicodePattern);
  }
  
  return result;
}

/// Convert pinyin syllable to Zhuyin
String pinyinToZhuyin(String pinyin) {
  if (pinyin.trim().isEmpty) return pinyin;

  final toneMatch = RegExp(r'([1-5])$').firstMatch(pinyin);
  final toneNumber = toneMatch?.group(1) ?? '';
  final syllableWithoutTone = pinyin.replaceAll(RegExp(r'[1-5]$'), '');

  if (pinyinFinalsToZhuyin.containsKey(syllableWithoutTone)) {
    return pinyinFinalsToZhuyin[syllableWithoutTone]! + toneNumber;
  }

  final decomposed = _decomposePinyinSyllable(syllableWithoutTone);
  String zhuyin = '';

  if (decomposed.initial.isNotEmpty && pinyinInitialsToZhuyin.containsKey(decomposed.initial)) {
    zhuyin += pinyinInitialsToZhuyin[decomposed.initial]!;
  }

  if (decomposed.finalPart.isNotEmpty && pinyinFinalsToZhuyin.containsKey(decomposed.finalPart)) {
    zhuyin += pinyinFinalsToZhuyin[decomposed.finalPart]!;
  } else if (decomposed.finalPart.isNotEmpty) {
    zhuyin = syllableWithoutTone;
  } else if (decomposed.finalPart.isEmpty && decomposed.initial.isNotEmpty) {
    zhuyin = syllableWithoutTone;
  }

  return zhuyin + (toneNumber.isEmpty ? '5' : toneNumber);
}

({String initial, String finalPart}) _decomposePinyinSyllable(String syllable) {
  if (syllable.trim().isEmpty) return (initial: '', finalPart: '');

  if (syllable.startsWith('zh')) return (initial: 'zh', finalPart: syllable.substring(2));
  if (syllable.startsWith('ch')) return (initial: 'ch', finalPart: syllable.substring(2));
  if (syllable.startsWith('sh')) return (initial: 'sh', finalPart: syllable.substring(2));

  const possibleInitials = ['b', 'p', 'm', 'f', 'd', 't', 'n', 'l', 'g', 'k', 'h', 'j', 'q', 'x', 'r', 'z', 'c', 's', 'y', 'w'];
  for (final initial in possibleInitials) {
    if (syllable.startsWith(initial)) {
      return (initial: initial, finalPart: syllable.substring(initial.length));
    }
  }

  return (initial: '', finalPart: syllable);
}
