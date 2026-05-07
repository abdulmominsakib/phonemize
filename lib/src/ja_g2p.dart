import 'g2p.dart';

class JapaneseG2P implements G2PProcessor {
  static const Map<String, String> _syllableMap = {
    'a': 'a', 'i': 'i', 'u': 'ɯ', 'e': 'e', 'o': 'o',
    'ka': 'ka', 'ki': 'ki', 'ku': 'kɯ', 'ke': 'ke', 'ko': 'ko',
    'ga': 'ɡa', 'gi': 'ɡi', 'gu': 'ɡɯ', 'ge': 'ɡe', 'go': 'ɡo',
    'sa': 'sa', 'shi': 'ʃi', 'su': 'sɯ', 'se': 'se', 'so': 'so',
    'za': 'za', 'ji': 'dʑi', 'zu': 'zɯ', 'ze': 'ze', 'zo': 'zo',
    'ta': 'ta', 'chi': 'tɕi', 'tsu': 'tsɯ', 'te': 'te', 'to': 'to',
    'da': 'da', 'de': 'de', 'do': 'do', 'na': 'na', 'ni': 'ni',
    'nu': 'nɯ', 'ne': 'nɛ', 'no': 'no', 'ha': 'ha', 'hi': 'çi',
    'fu': 'ɸɯ', 'he': 'hɛ', 'ho': 'ho', 'ba': 'ba', 'bi': 'bi',
    'bu': 'bɯ', 'be': 'be', 'bo': 'bo', 'pa': 'pa', 'pi': 'pi',
    'pu': 'pɯ', 'pe': 'pe', 'po': 'po', 'ma': 'ma', 'mi': 'mi',
    'mu': 'mɯ', 'me': 'mɛ', 'mo': 'mo', 'ya': 'ja', 'yu': 'jɯ',
    'yo': 'jo', 'ra': 'ɾa', 'ri': 'ɾi', 'ru': 'ɾɯ', 'wa': 'wa',
    'wo': 'o', 'n': 'n', 'kya': 'kja', 'kyu': 'kjɯ', 'kyo': 'kjo',
    'gya': 'ɡja', 'gyu': 'ɡjɯ', 'gyo': 'ɡjo', 'sha': 'ʃa', 'shu': 'ʃɯ',
    'sho': 'ʃo', 'ja': 'dʑa', 'ju': 'dʑɯ', 'jo': 'dʑo', 'cha': 'tɕa',
    'chu': 'tɕɯ', 'cho': 'tɕo', 'nya': 'ɲa', 'nyu': 'ɲɯ', 'nyo': 'ɲo',
    'hya': 'ça', 'hyu': 'çɯ', 'hyo': 'ço', 'ryu': 'ɾjɯ'
  };

  static const Map<String, String> _kanaMap = {
    'あ': 'a', 'い': 'i', 'う': 'u', 'え': 'e', 'お': 'o',
    'か': 'ka', 'き': 'ki', 'く': 'ku', 'け': 'ke', 'こ': 'ko',
    'さ': 'sa', 'し': 'shi', 'す': 'su', 'せ': 'se', 'そ': 'so',
    'た': 'ta', 'ち': 'chi', 'つ': 'tsu', 'て': 'te', 'と': 'to',
    'な': 'na', 'に': 'ni', 'ぬ': 'nu', 'ね': 'ne', 'の': 'no',
    'は': 'ha', 'ひ': 'hi', 'ふ': 'fu', 'へ': 'he', 'ほ': 'ho',
    'ま': 'ma', 'み': 'ni', 'む': 'mu', 'め': 'me', 'も': 'mo',
    'や': 'ya', 'ゆ': 'yu', 'よ': 'yo',
    'ら': 'ra', 'り': 'ri', 'る': 'ru', 'れ': 're', 'ろ': 'ro',
    'わ': 'wa', 'を': 'wo', 'ん': 'n',
    'が': 'ga', 'ぎ': 'gi', 'ぐ': 'gu', 'げ': 'ge', 'ご': 'go',
    'ざ': 'za', 'じ': 'ji', 'ず': 'zu', 'ぜ': 'ze', 'ぞ': 'zo',
    'だ': 'da', 'ぢ': 'ji', 'づ': 'zu', 'で': 'de', 'ど': 'do',
    'ば': 'ba', 'び': 'bi', 'ぶ': 'bu', 'べ': 'be', 'ぼ': 'bo',
    'ぱ': 'pa', 'ぴ': 'pi', 'ぷ': 'pu', 'ぺ': 'pe', 'ぽ': 'po',
    'きゃ': 'kya', 'きゅ': 'kyu', 'きょ': 'kyo',
    'しゃ': 'sha', 'しゅ': 'shu', 'しょ': 'sho',
    'ちゃ': 'cha', 'ちゅ': 'chu', 'ちょ': 'cho',
    'にゃ': 'nya', 'にゅ': 'nyu', 'にょ': 'nyo',
    'ひゃ': 'hya', 'ひゅ': 'hyu', 'ひょ': 'hyo',
    'みゃ': 'mya', 'みゅ': 'myu', 'みょ': 'myo',
    'りゃ': 'rya', 'りゅ': 'ryu', 'りょ': 'ryo',
    'ぎゃ': 'gya', 'ぎゅ': 'gyu', 'ぎょ': 'gyo',
    'じゃ': 'ja', 'じゅ': 'ju', 'じょ': 'jo',
    'びゃ': 'bya', 'びゅ': 'byu', 'びょ': 'byo',
    'ぴゃ': 'pya', 'ぴゅ': 'pyu', 'ぴょ': 'pyo',
    'っ': 'っ', 'ー': 'ー',
  };

  static const Map<String, String> _longVowelRules = {
    'aa': 'aː', 'ii': 'iː', 'uu': 'uː', 'ee': 'eː', 'oo': 'oː',
  };

  @override
  String get id => "ja-g2p";

  @override
  String get name => "Japanese G2P Processor";

  @override
  List<String> get supportedLanguages => ["ja"];

  @override
  void addPronunciation(String word, String pronunciation) {}

  @override
  String? predict(String word, {String? language, String? pos}) {
    String text = _convertToRomaja(word).toLowerCase();

    // Particle Rules
    if (text == 'ha') {
      text = 'wa';
    } else if (text == 'he') {
      text = 'e';
    } else if (text == 'wo') {
      text = 'o';
    } else if (text == 'konnichiha') {
      text = 'konnichiwa';
    } else if (text == 'konbanha') {
      text = 'konbanwa';
    }

    // Sokuon
    text = text.replaceAllMapped(RegExp(r'([bcdfghjklmpqrstvwxyz])\1'), (m) => 'っ${m.group(1)}');

    // Moraic nasal
    text = text.replaceAllMapped(RegExp(r'n(?=[bcdfghjklmpqrstvwxyz])'), (m) => 'ん');

    // Long vowels
    _longVowelRules.forEach((key, value) {
      text = text.replaceAll(key, value);
    });

    String result = "";
    int i = 0;
    while (i < text.length) {
      bool matched = false;
      for (int j = 3; j > 0; j--) {
        if (i + j <= text.length) {
          final sub = text.substring(i, i + j);
          if (_syllableMap.containsKey(sub)) {
            result += _syllableMap[sub]!;
            i += j;
            matched = true;
            break;
          }
        }
      }
      if (!matched) {
        if (text[i] == 'っ') {
          // Keep as placeholder or handle gemination
        } else if (text[i] == 'ん') {
          result += 'n';
        } else {
          result += text[i];
        }
        i++;
      }
    }

    return result.replaceAll('っ', '');
  }

  String _convertToRomaja(String text) {
    String result = "";
    int i = 0;
    while (i < text.length) {
      bool matched = false;
      for (int j = 2; j > 0; j--) {
        if (i + j <= text.length) {
          final sub = text.substring(i, i + j);
          if (_kanaMap.containsKey(sub)) {
            result += _kanaMap[sub]!;
            i += j;
            matched = true;
            break;
          }
        }
      }
      if (!matched) {
        result += text[i];
        i++;
      }
    }
    return result;
  }
}
