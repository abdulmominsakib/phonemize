class POSResult {
  final String word;
  final String pos;
  final double confidence;

  POSResult({required this.word, required this.pos, required this.confidence});
}

class SimplePOSTagger {
  static const List<String> _verbEndings = ["ed", "ing", "es", "s", "en", "er", "ize", "ise", "fy", "ate"];
  static const List<String> _nounEndings = ["tion", "sion", "ness", "ment", "ity", "ty", "er", "or", "ist", "ian", "ism", "age", "ure", "ence", "ance"];
  static const List<String> _adjectiveEndings = ["able", "ible", "al", "ial", "ed", "en", "er", "est", "ful", "ic", "ish", "ive", "less", "ly", "ous", "y"];
  static const List<String> _determiners = ["the", "a", "an", "this", "that", "these", "those", "my", "your", "his", "her", "its", "our", "their"];
  static const List<String> _auxVerbs = ["am", "is", "are", "was", "were", "be", "being", "been", "have", "has", "had", "having", "do", "does", "did", "doing", "will", "would", "shall", "should", "can", "could", "may", "might", "must"];
  static const List<String> _prepositions = ["in", "on", "at", "by", "for", "with", "from", "to", "of", "about", "under", "over", "through", "between", "among"];
  static const List<String> _commonNouns = ['way', 'book', 'books', 'paper', 'time', 'people', 'world', 'life', 'hand', 'part', 'child', 'eye', 'woman', 'place', 'work', 'week', 'case', 'point', 'company', 'number', 'group', 'problem', 'fact'];
  static const List<String> _imperativeIndicators = ['please', "don't", 'do', "doesn't", 'never'];
  static const List<String> _modalVerbs = ['can', 'will', 'would', 'should', 'could', 'may', 'might', 'must'];
  static const List<String> _subjectPronouns = ['i', 'you', 'he', 'she', 'it', 'we', 'they'];

  bool _isLikelyNoun(String word) {
    final lowerWord = word.toLowerCase();
    for (final ending in _nounEndings) {
      if (lowerWord.endsWith(ending)) return true;
    }
    return _commonNouns.contains(lowerWord);
  }

  POSResult tagWord(String word, {List<String>? context}) {
    final lowerWord = word.toLowerCase();

    if (_determiners.contains(lowerWord)) {
      return POSResult(word: word, pos: "DT", confidence: 0.9);
    }

    if (context != null && context.isNotEmpty) {
      final prevWord = context[0].toLowerCase();
      final nextWord = context.length >= 2 ? context[1].toLowerCase() : null;

      if (_determiners.contains(prevWord)) {
        return POSResult(word: word, pos: "!V", confidence: 0.95);
      }
      if (_imperativeIndicators.contains(prevWord)) {
        return POSResult(word: word, pos: "V", confidence: 0.9);
      }
      if (_modalVerbs.contains(prevWord)) {
        return POSResult(word: word, pos: "V", confidence: 0.9);
      }
      if (_subjectPronouns.contains(prevWord)) {
        return POSResult(word: word, pos: "V", confidence: 0.85);
      }
      if (_auxVerbs.contains(prevWord)) {
        return POSResult(word: word, pos: "V", confidence: 0.8);
      }
      if (nextWord != null && _determiners.contains(nextWord)) {
        return POSResult(word: word, pos: "V", confidence: 0.8);
      }
      if (nextWord != null && _isLikelyNoun(nextWord)) {
        return POSResult(word: word, pos: "V", confidence: 0.75);
      }
      if (nextWord == "to") {
        return POSResult(word: word, pos: "V", confidence: 0.7);
      }
      if (_prepositions.contains(prevWord)) {
        return POSResult(word: word, pos: "!V", confidence: 0.7);
      }
    }

    for (final ending in _verbEndings) {
      if (lowerWord.endsWith(ending)) {
        if (ending == "ed") return POSResult(word: word, pos: "VBD", confidence: 0.6);
        if (ending == "ing") return POSResult(word: word, pos: "V", confidence: 0.6);
        if (ending == "s" && lowerWord.length > 2) return POSResult(word: word, pos: "V", confidence: 0.4);
        return POSResult(word: word, pos: "V", confidence: 0.5);
      }
    }

    for (final ending in _nounEndings) {
      if (lowerWord.endsWith(ending)) return POSResult(word: word, pos: "!V", confidence: 0.5);
    }

    for (final ending in _adjectiveEndings) {
      if (lowerWord.endsWith(ending)) {
        if (ending == "ly") return POSResult(word: word, pos: "ADJ", confidence: 0.6);
        return POSResult(word: word, pos: "!V", confidence: 0.5);
      }
    }

    return POSResult(word: word, pos: "!V", confidence: 0.3);
  }

  List<POSResult> tagWords(List<String> words) {
    final List<POSResult> results = [];
    for (int i = 0; i < words.length; i++) {
      final context = <String>[];
      if (i > 0) context.add(words[i - 1]);
      if (i < words.length - 1) context.add(words[i + 1]);
      results.add(tagWord(words[i], context: context));
    }
    return results;
  }
}

final simplePOSTagger = SimplePOSTagger();
