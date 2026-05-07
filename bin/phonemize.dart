import 'package:phonemize/phonemize.dart';

void main(List<String> arguments) {
  if (arguments.isEmpty) {
    print('Usage: phonemize <text> [--lang <lang>]');
    return;
  }

  String text = arguments[0];
  String lang = "en-US";
  String? pos;

  for (int i = 0; i < arguments.length; i++) {
    if (arguments[i] == '--lang' && i + 1 < arguments.length) {
      lang = arguments[i + 1];
    }
    if (arguments[i] == '--pos' && i + 1 < arguments.length) {
      pos = arguments[i + 1];
    }
  }

  print(phonemize(text, language: lang, pos: pos));
}
