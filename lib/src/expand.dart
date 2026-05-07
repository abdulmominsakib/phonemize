import 'package:number_to_words_english/number_to_words_english.dart';

const Map<int, String> _ones = {
  0: "zero", 1: "one", 2: "two", 3: "three", 4: "four",
  5: "five", 6: "six", 7: "seven", 8: "eight", 9: "nine",
};

const Map<String, String> _abbreviations = {
  "mr": "mister", "mrs": "missus", "ms": "miss", "dr": "doctor",
  "prof": "professor", "sr": "senior", "jr": "junior",
  "am": "a m", "pm": "p m", "etc": "etcetera", "vs": "versus",
  "inc": "incorporated", "corp": "corporation", "ltd": "limited",
  "co": "company", "st": "street", "ave": "avenue", "blvd": "boulevard",
  "rd": "road", "apt": "apartment", "dept": "department",
  "gov": "government", "org": "organization", "edu": "education",
  "com": "commercial", "net": "network", "info": "information",
};

String _numberToWords(int n) {
  return n.toWords();
}

String _ordinalToWords(int n) {
  final base = _numberToWords(n);
  if (n % 100 >= 11 && n % 100 <= 13) return "$base" "th";
  switch (n % 10) {
    case 1: return base.replaceFirst(RegExp(r'one$'), "first");
    case 2: return base.replaceFirst(RegExp(r'two$'), "second");
    case 3: return base.replaceFirst(RegExp(r'three$'), "third");
    case 5: return base.replaceFirst(RegExp(r'five$'), "fifth");
    case 8: return base.replaceFirst(RegExp(r'eight$'), "eighth");
    case 9: return base.replaceFirst(RegExp(r'nine$'), "ninth");
    default: return "$base" "th";
  }
}

String expandNumbers(String text) {
  // Currency
  text = text.replaceAllMapped(RegExp(r'\$(\d+(?:,\d{3})*(?:\.\d{2})?)'), (m) {
    final amount = m.group(1)!;
    final num = double.parse(amount.replaceAll(',', ''));
    final dollars = num.floor();
    final cents = ((num - dollars) * 100).round();

    String result = "";
    if (dollars > 0) {
      result += _numberToWords(dollars) + (dollars == 1 ? " dollar" : " dollars");
    }
    if (cents > 0) {
      if (dollars > 0) result += " and ";
      result += _numberToWords(cents) + (cents == 1 ? " cent" : " cents");
    }
    return result.isEmpty ? "zero dollars" : result;
  });

  // Years (1800-2099)
  text = text.replaceAllMapped(RegExp(r'\b(1[89]\d{2}|20\d{2})\b'), (m) {
    final year = int.parse(m.group(1)!);
    if (year >= 2000) {
      if (year == 2000) return "twenty hundred";
      if (year < 2010) return "twenty oh ${_ones[year % 10]}";
      return "twenty ${_numberToWords(year % 100)}";
    } else {
      final century = year ~/ 100;
      final remainder = year % 100;
      final centuryStr = _numberToWords(century);
      final remainderStr = remainder < 10 ? "oh ${_ones[remainder]}" : _numberToWords(remainder);
      return "$centuryStr $remainderStr";
    }
  });

  // Times
  text = text.replaceAllMapped(RegExp(r'\b(\d{1,2}):(\d{2})(?:\s*(am|pm))?\b', caseSensitive: false), (m) {
    final h = int.parse(m.group(1)!);
    final min = int.parse(m.group(2)!);
    final ampm = m.group(3);

    final hourNum = (h == 0) ? 12 : (h > 12 ? h - 12 : h);
    String result = _numberToWords(hourNum);

    if (min == 0) {
      result += " o'clock";
    } else if (min < 10) {
      result += " oh ${_numberToWords(min)}";
    } else {
      result += " ${_numberToWords(min)}";
    }

    if (ampm != null) {
      result += " ${ampm.toLowerCase().split('').join(' ')}";
    }
    return result;
  });

  // Ordinals
  text = text.replaceAllMapped(RegExp(r'\b(\d+)(?:st|nd|rd|th)\b', caseSensitive: false), (m) {
    return _ordinalToWords(int.parse(m.group(1)!));
  });

  // Phone numbers
  text = text.replaceAllMapped(RegExp(r'\b(?:\(\d{3}\)\s?|\d{3}-)\d{3}-\d{4}\b'), (m) {
    return m.group(0)!
        .replaceAll(RegExp(r'\D'), '')
        .split('')
        .map((d) => _ones[int.parse(d)])
        .join(' ');
  });

  // Decimals
  text = text.replaceAllMapped(RegExp(r'\b(\d+)\.(\d+)\b'), (m) {
    final whole = int.parse(m.group(1)!);
    final decimal = m.group(2)!;
    return "${_numberToWords(whole)} point ${decimal.split('').map((d) => _ones[int.parse(d)]).join(' ')}";
  });

  // Percentages
  text = text.replaceAllMapped(RegExp(r'\b(\d+(?:\.\d+)?)%'), (m) {
    final numStr = m.group(1)!;
    final n = double.parse(numStr);
    final wholePart = n.floor();
    String result = _numberToWords(wholePart);
    if (numStr.contains('.')) {
      final decimalPart = numStr.split('.')[1];
      result += " point ${decimalPart.split('').map((d) => _ones[int.parse(d)]).join(' ')}";
    }
    return "$result percent";
  });

  // Regular numbers
  text = text.replaceAllMapped(RegExp(r'\b\d+\b'), (m) {
    return _numberToWords(int.parse(m.group(0)!));
  });

  return text;
}

String expandAbbreviations(String text) {
  text = text.replaceAllMapped(RegExp(r'\b([a-z]+)\.', caseSensitive: false), (m) {
    final abbr = m.group(1)!.toLowerCase();
    return _abbreviations[abbr] ?? m.group(0)!;
  });

  final words = text.split(RegExp(r'\s+'));
  final expandedWords = words.map((word) {
    final clean = word.toLowerCase().replaceAll(RegExp(r'[^\w]'), '');
    if (_abbreviations.containsKey(clean)) {
      return word.replaceAll(RegExp(clean, caseSensitive: false), _abbreviations[clean]!);
    }
    return word;
  });

  return expandedWords.join(' ');
}

String expandText(String text) {
  text = expandAbbreviations(text);
  text = expandNumbers(text);
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}
