import 'dart:core';

/// Abstract G2P (Grapheme-to-Phoneme) Processor Interface
abstract class G2PProcessor {
  /// Unique identifier for this G2P processor
  String get id;

  /// Human-readable name for this G2P processor
  String get name;

  /// Languages this processor can handle.
  List<String> get supportedLanguages;

  /// Predict phonemes for a given word
  String? predict(String word, {String? language, String? pos});

  /// Add a custom pronunciation for a word
  void addPronunciation(String word, String pronunciation);
}

/// G2P Registry for managing processors
class G2PRegistry {
  final Map<String, G2PProcessor> _processors = {};
  final List<G2PProcessor> _order = [];

  void register(G2PProcessor processor) {
    if (_processors.containsKey(processor.id)) {
      final existing = _processors[processor.id]!;
      final idx = _order.indexOf(existing);
      if (idx != -1) {
        _order[idx] = processor;
      } else {
        _order.add(processor);
      }
    } else {
      _order.add(processor);
    }
    _processors[processor.id] = processor;
  }

  bool unregister(String id) {
    final proc = _processors[id];
    if (proc == null) return false;
    _processors.remove(id);
    _order.removeWhere((p) => p.id == id);
    return true;
  }

  G2PProcessor? getProcessor(String id) => _processors[id];

  List<G2PProcessor> getProcessorsForLanguage(String language) {
    final requestNorm = normalizeTag(language);
    final List<G2PProcessor> exact = [];
    final List<({G2PProcessor proc, int matchLen, int order})> parentEntries = [];

    for (int i = 0; i < _order.length; i++) {
      final p = _order[i];
      bool isExact = false;
      int bestParentLen = 0;

      for (final tag in p.supportedLanguages) {
        final tagNorm = normalizeTag(tag);
        if (tagNorm == requestNorm) {
          isExact = true;
          break;
        }
        if (tagCovers(tag, language) && tagNorm.length > bestParentLen) {
          bestParentLen = tagNorm.length;
        }
      }

      if (isExact) {
        exact.add(p);
      } else if (bestParentLen > 0) {
        parentEntries.add((proc: p, matchLen: bestParentLen, order: i));
      }
    }

    parentEntries.sort((a, b) {
      if (b.matchLen != a.matchLen) return b.matchLen - a.matchLen;
      return a.order - b.order;
    });

    return [...exact, ...parentEntries.map((e) => e.proc)];
  }

  List<G2PProcessor> getAllProcessors() => List.unmodifiable(_order);

  G2PProcessor? findBestProcessor(String word, {String? language}) {
    if (language != null) {
      final matches = getProcessorsForLanguage(language);
      if (matches.isNotEmpty) return matches.first;
    }
    return _order.isNotEmpty ? _order.first : null;
  }

  String? predictPhonemes(String word, {String? language, String? pos}) {
    String? lang = language;
    lang ??= detectLanguage(word);
    final processor = findBestProcessor(word, language: lang);
    if (processor == null) return null;
    final result = processor.predict(word, language: lang, pos: pos);
    return (result != null && result.trim().isNotEmpty) ? result : null;
  }

  void clear() {
    _processors.clear();
    _order.clear();
  }

  List<String> getSupportedLanguages() {
    final set = <String>{};
    for (final p in _order) {
      set.addAll(p.supportedLanguages);
    }
    return set.toList();
  }
}

/// Normalize a BCP 47 tag
String normalizeTag(String tag) => tag.toLowerCase();

/// Check if processorTag covers requestTag under BCP 47 fallback
bool tagCovers(String processorTag, String requestTag) {
  final p = normalizeTag(processorTag);
  final r = normalizeTag(requestTag);
  if (p == r) return true;
  return r.startsWith('$p-');
}

/// Unicode ranges for language detection
final _chineseChars = RegExp(r'[一-龥]');
final _japaneseChars = RegExp(r'[぀-ヿ]');
final _koreanChars = RegExp(r'[가-힯]');
final _russianChars = RegExp(r'[Ѐ-ӿ]');
final _germanChars = RegExp(r'[äöüÄÖÜß]');
final _arabicChars = RegExp(r'[؀-ۿ]');
final _thaiChars = RegExp(r'[฀-๿]');

/// Detect language based on Unicode character ranges
String? detectLanguage(String text) {
  if (_chineseChars.hasMatch(text)) return 'zh';
  if (_japaneseChars.hasMatch(text)) return 'ja';
  if (_koreanChars.hasMatch(text)) return 'ko';
  if (_russianChars.hasMatch(text)) return 'ru';
  if (_germanChars.hasMatch(text)) return 'de';
  if (_arabicChars.hasMatch(text)) return 'ar';
  if (_thaiChars.hasMatch(text)) return 'th';
  return null;
}

final G2PRegistry g2pRegistry = G2PRegistry();
