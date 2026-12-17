/// Підрахунок слів і символів для другого завдання.
class TextAnalysis {
  TextAnalysis({
    required this.characters,
    required this.charactersNoSpaces,
    required this.words,
    required this.sentences,
    required this.topWords,
    required this.longestWord,
  });

  final int characters;
  final int charactersNoSpaces;
  final int words;
  final int sentences;
  final Map<String, int> topWords;
  final String longestWord;
}

class TextAnalyzer {
  static final _wordPattern = RegExp(r"[\p{L}\p{N}]+(?:['’-][\p{L}\p{N}]+)*", unicode: true);

  static List<String> tokenize(String text) => _wordPattern
      .allMatches(text.toLowerCase())
      .map((m) => m.group(0)!)
      .toList();

  static TextAnalysis analyze(String text, {int top = 3}) {
    final words = tokenize(text);
    final freq = <String, int>{};
    for (final w in words) {
      freq[w] = (freq[w] ?? 0) + 1;
    }
    final sorted = freq.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    final sentences =
        text.split(RegExp(r'[.!?]+')).where((s) => s.trim().isNotEmpty).length;
    var longest = '';
    for (final w in words) {
      if (w.length > longest.length) longest = w;
    }
    return TextAnalysis(
      characters: text.length,
      charactersNoSpaces: text.replaceAll(RegExp(r'\s'), '').length,
      words: words.length,
      sentences: sentences,
      topWords: {for (final e in sorted.take(top)) e.key: e.value},
      longestWord: longest,
    );
  }
}
