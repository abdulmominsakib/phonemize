/// Received Pronunciation (RP) post-processing for English G2P output.
String applyRPRules(String word, String ipa) {
  String out = ipa;

  // 1. NURSE split
  out = out.replaceAllMapped(RegExp(r'([ˈˌ][^ˈˌaeiouæɑɒəɛɪʌʊɔ]*)ɝ'), (m) => '${m.group(1)}ɜː');
  out = out.replaceAll('ɝ', 'ə');

  // 2. SQUARE/NEAR/CURE diphthongs
  out = out
      .replaceAll(RegExp(r'aɪɹ(?![aeiouæɑɒəɛɪʌʊɔ])'), "aɪə")
      .replaceAll(RegExp(r'aʊɹ(?![aeiouæɑɒəɛɪʌʊɔ])'), "aʊə")
      .replaceAll(RegExp(r'ɑɹ(?![aeiouæɑɒəɛɪʌʊɔ])'), "ɑː")
      .replaceAll(RegExp(r'ɔɹ(?![aeiouæɑɒəɛɪʌʊɔ])'), "ɔː")
      .replaceAll(RegExp(r'ɛɹ(?![aeiouæɑɒəɛɪʌʊɔ])'), "ɛə")
      .replaceAll(RegExp(r'ɪɹ(?![aeiouæɑɒəɛɪʌʊɔ])'), "ɪə")
      .replaceAll(RegExp(r'ʊɹ(?![aeiouæɑɒəɛɪʌʊɔ])'), "ʊə");

  // 3. Drop remaining rhoticity
  out = out.replaceAll(RegExp(r'ɹ(?![aeiouæɑɒəɛɪʌʊɔ])'), "");

  // 4. Tidy schwa artifacts
  out = out.replaceAll('əː', 'ɜː');

  // 5. French -age
  if (RegExp(r'[a-z]{2,}age$').hasMatch(word.toLowerCase())) {
    out = out.replaceAll(RegExp(r'[ɑɒæ](d?)ʒ$'), "ɑːʒ");
  }

  // 6. Yod retention
  if (RegExp(r'^su[a-z]', caseSensitive: false).hasMatch(word)) {
    out = out.replaceAllMapped(RegExp(r'^(ˈ?)su(?!ʃ)'), (m) => '${m.group(1)}sjuː');
  }

  return out;
}

String transformAmericanToRP(String word, String ipaUS) {
  // Lexical exceptions could be added here
  return applyRPRules(word.toLowerCase(), ipaUS);
}
