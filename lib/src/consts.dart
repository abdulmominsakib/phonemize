/// Phonemization constants and mappings
const String punctuation = r'!"#$%&' r"'" r'()*+,-./:;<=>?@[\]^_`{|}~';

/// Core ARPABET to IPA mapping
const Map<String, String> arpabetToIpaMap = {
  // Vowels - monophthongs
  'AA': 'ɑ', // father
  'AE': 'æ', // cat
  'AH': 'ʌ', // cut
  'AO': 'ɔ', // thought
  'AX': 'ə', // about (schwa)
  'AXR': 'ɚ', // letter (r-colored schwa)
  'EH': 'ɛ', // bed
  'ER': 'ɝ', // bird (r-colored)
  'IH': 'ɪ', // bit
  'IY': 'i', // beat
  'UH': 'ʊ', // book
  'UW': 'u', // boot

  // Vowels - diphthongs
  'AW': 'aʊ', // cow
  'AY': 'aɪ', // bite
  'EY': 'eɪ', // bait
  'OW': 'oʊ', // boat
  'OY': 'ɔɪ', // boy

  // Consonants - stops
  'B': 'b', // bee
  'D': 'd', // dee
  'G': 'ɡ', // green
  'K': 'k', // key
  'P': 'p', // pee
  'T': 't', // tea

  // Consonants - fricatives
  'DH': 'ð', // thee
  'F': 'f', // fee
  'HH': 'h', // he
  'S': 's', // see
  'SH': 'ʃ', // she
  'TH': 'θ', // three
  'V': 'v', // vee
  'Z': 'z', // zee
  'ZH': 'ʒ', // seizure

  // Consonants - affricates
  'CH': 'tʃ', // cheese
  'JH': 'dʒ', // jeez

  // Consonants - nasals
  'M': 'm', // me
  'N': 'n', // knee
  'NG': 'ŋ', // ping

  // Consonants - liquids
  'EL': 'ɫ', // dark l
  'L': 'l', // lee
  'R': 'ɹ', // red

  // Consonants - glides
  'W': 'w', // we
  'Y': 'j', // yes

  // Chinese-specific mappings
  'TS': 'ts',
  'UO': 'uo',
  'YE': 'je',
  'UAH': 'ua',
  'YEN': 'jɛn',
  'YAW': 'jaʊ',
  'YOW': 'joʊ',
  'WAY': 'waɪ',
  'UAHN': 'uɑn',
  'UE': 'yɛ',
  'UY': 'ui',
  'UA': 'ua',
  'EN': 'ən',
  'IN': 'in',
  'UN': 'un',

  // Additional language-specific sounds
  'OE': 'ø',
  'AR': 'ɑr',
  'HL': 'ħl',
  'AB': 'ɑb',
  'SAW': 'ɔ',
  'KH': 'kʰ',
  'PH': 'pʰ',
  'NY': 'ɲ',
};

/// Stress level mappings
const Map<String, String> ipaStressMap = {
  '0': '', // No stress
  '1': 'ˈ', // Primary stress
  '2': 'ˌ', // Secondary stress
};

/// Chinese tone mapping from Unicode tone marks to arrow symbols
const Map<String, String> chineseToneToArrow = {
  '˥˥': '→',
  '˥': '→',
  '˧˥': '↗',
  '˧˩˧': '↓↗',
  '˧˩': '↓',
  '˥˩': '↘',
  '˧': '→',
  '˩': '↓',
  '˩˥': '↗',
  '˥˧': '↘',
  '˧˧': '→',
};

/// Reverse mappings
final Map<String, String> ipaToArpabetMap = {
  for (final entry in arpabetToIpaMap.entries) entry.value: entry.key,
  'ɜ': 'ER',
  'ɒ': 'AA',
};

final Map<String, String> ipaToStressMap = {
  for (final entry in ipaStressMap.entries) entry.value: entry.key,
};

/// Pinyin initials to Zhuyin
const Map<String, String> pinyinInitialsToZhuyin = {
  'b': 'ㄅ',
  'p': 'ㄆ',
  'm': 'ㄇ',
  'f': 'ㄈ',
  'd': 'ㄉ',
  't': 'ㄊ',
  'n': 'ㄋ',
  'l': 'ㄌ',
  'g': 'ㄍ',
  'k': 'ㄎ',
  'h': 'ㄏ',
  'j': 'ㄐ',
  'q': 'ㄑ',
  'x': 'ㄒ',
  'zh': 'ㄓ',
  'ch': 'ㄔ',
  'sh': 'ㄕ',
  'r': 'ㄖ',
  'z': 'ㄗ',
  'c': 'ㄘ',
  's': 'ㄙ',
  'y': 'ㄧ',
  'w': 'ㄨ',
};

/// Pinyin finals to Zhuyin
const Map<String, String> pinyinFinalsToZhuyin = {
  'a': 'ㄚ',
  'o': 'ㄛ',
  'e': 'ㄜ',
  'i': 'ㄧ',
  'u': 'ㄨ',
  'ü': 'ㄩ',
  'v': 'ㄩ',
  'ai': 'ㄞ',
  'ei': 'ㄟ',
  'ao': 'ㄠ',
  'ou': 'ㄡ',
  'an': 'ㄢ',
  'en': 'ㄣ',
  'ang': 'ㄤ',
  'eng': 'ㄥ',
  'ong': 'ㄨㄥ',
  'er': 'ㄦ',
  'ia': 'ㄧㄚ',
  'ie': 'ㄧㄝ',
  'iao': 'ㄧㄠ',
  'iu': 'ㄧㄡ',
  'iou': 'ㄧㄡ',
  'ian': 'ㄧㄢ',
  'in': 'ㄧㄣ',
  'iang': 'ㄧㄤ',
  'ing': 'ㄧㄥ',
  'iong': 'ㄧㄨㄥ',
  'ua': 'ㄨㄚ',
  'uo': 'ㄨㄛ',
  'uai': 'ㄨㄞ',
  'ui': 'ㄨㄟ',
  'uei': 'ㄨㄟ',
  'uan': 'ㄨㄢ',
  'un': 'ㄨㄣ',
  'uen': 'ㄨㄣ',
  'uang': 'ㄨㄤ',
  'ueng': 'ㄨㄥ',
  'üe': 'ㄩㄝ',
  've': 'ㄩㄝ',
  'üan': 'ㄩㄢ',
  'van': 'ㄩㄢ',
  'ün': 'ㄩㄣ',
  'vn': 'ㄩㄣ',
  'zhi': 'ㄓ',
  'chi': 'ㄔ',
  'shi': 'ㄕ',
  'ri': 'ㄖ',
  'zi': 'ㄗ',
  'ci': 'ㄘ',
  'si': 'ㄙ',
  'yin': 'ㄧㄣ',
  'yang': 'ㄧㄤ',
  'yao': 'ㄧㄠ',
  'ye': 'ㄧㄝ',
  'yi': 'ㄧ',
  'yo': 'ㄧㄛ',
  'you': 'ㄧㄡ',
  'yu': 'ㄩ',
  'yue': 'ㄩㄝ',
  'yun': 'ㄩㄣ',
  'yuan': 'ㄩㄢ',
  'wa': 'ㄨㄚ',
  'wai': 'ㄨㄞ',
  'wan': 'ㄨㄢ',
  'wang': 'ㄨㄤ',
  'wei': 'ㄨㄟ',
  'wen': 'ㄨㄣ',
  'weng': 'ㄨㄥ',
  'wo': 'ㄨㄛ',
  'wu': 'ㄨ',
};
