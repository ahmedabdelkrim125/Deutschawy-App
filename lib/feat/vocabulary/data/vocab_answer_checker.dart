import 'dart:math' as math;

enum DiffKind { equal, wrong, missing, extra }

class DiffChar {
  const DiffChar(this.char, this.kind);

  final String char;
  final DiffKind kind;
}

enum MistakeIssueType {
  wrongArticle,
  missingArticle,
  capitalization,
  umlautOrEszett,
  wordMismatch,
  missingWord,
  extraWord,
  spelling,
}

class MistakeDetail {
  const MistakeDetail({
    required this.type,
    this.actual = '',
    this.expected = '',
    this.wordIndex = 0,
  });

  final MistakeIssueType type;
  final String actual;
  final String expected;
  final int wordIndex;
}

class VocabCheckResult {
  const VocabCheckResult({
    required this.isCorrect,
    required this.expected,
    required this.actual,
    required this.expectedDiff,
    required this.actualDiff,
    required this.mistakes,
    required this.similarity,
  });

  final bool isCorrect;
  final String expected;
  final String actual;
  final List<DiffChar> expectedDiff;
  final List<DiffChar> actualDiff;
  final List<MistakeDetail> mistakes;
  final double similarity;
}

class VocabAnswerChecker {
  VocabAnswerChecker._();

  static const Set<String> _articles = {
    'der',
    'die',
    'das',
    'ein',
    'eine',
    'einen',
    'einem',
    'einer',
    'eines',
    'den',
    'dem',
    'des',
  };

  static String normalizeSpaces(String input) =>
      input.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String _stripOuterPunctuation(String token) =>
      token.replaceAll(RegExp(r'^[.,!?;:"„“‚‘()]+|[.,!?;:"„“‚‘()]+$'), '');

  /// Compares [userInput] against [expected] German text and explains exactly
  /// where any mistake occurred (article, capitalization, umlauts/ß, word, or
  /// exact character diff).
  static VocabCheckResult check({
    required String expected,
    required String userInput,
  }) {
    final cleanExpected = normalizeSpaces(expected);
    final cleanActual = normalizeSpaces(userInput);

    if (cleanExpected == cleanActual) {
      return VocabCheckResult(
        isCorrect: true,
        expected: cleanExpected,
        actual: cleanActual,
        expectedDiff: [
          for (final ch in cleanExpected.split('')) DiffChar(ch, DiffKind.equal),
        ],
        actualDiff: [
          for (final ch in cleanActual.split('')) DiffChar(ch, DiffKind.equal),
        ],
        mistakes: const [],
        similarity: 1.0,
      );
    }

    // Check if ignoring trailing punctuation only makes them match
    final expectedNoPunct = _stripOuterPunctuation(cleanExpected);
    final actualNoPunct = _stripOuterPunctuation(cleanActual);
    if (expectedNoPunct.isNotEmpty && expectedNoPunct == actualNoPunct) {
      return VocabCheckResult(
        isCorrect: true,
        expected: cleanExpected,
        actual: cleanActual,
        expectedDiff: [
          for (final ch in cleanExpected.split('')) DiffChar(ch, DiffKind.equal),
        ],
        actualDiff: [
          for (final ch in cleanActual.split('')) DiffChar(ch, DiffKind.equal),
        ],
        mistakes: const [],
        similarity: 1.0,
      );
    }

    final mistakes = <MistakeDetail>[];

    // 1. Capitalization-only difference
    if (cleanExpected.toLowerCase() == cleanActual.toLowerCase()) {
      mistakes.add(
        MistakeDetail(
          type: MistakeIssueType.capitalization,
          actual: cleanActual,
          expected: cleanExpected,
        ),
      );
    } else if (_foldUmlauts(cleanExpected.toLowerCase()) ==
        _foldUmlauts(cleanActual.toLowerCase())) {
      // 2. Umlaut / ß difference
      mistakes.add(
        MistakeDetail(
          type: MistakeIssueType.umlautOrEszett,
          actual: cleanActual,
          expected: cleanExpected,
        ),
      );
    }

    // 3. Article & word-level inspection
    final expectedWords = cleanExpected.split(' ');
    final actualWords = cleanActual.isEmpty ? <String>[] : cleanActual.split(' ');

    if (expectedWords.length >= 2 &&
        _articles.contains(expectedWords.first.toLowerCase())) {
      final expectedArticle = expectedWords.first;
      if (actualWords.isEmpty) {
        mistakes.add(
          MistakeDetail(
            type: MistakeIssueType.missingArticle,
            expected: expectedArticle,
          ),
        );
      } else {
        final firstActualLower = actualWords.first.toLowerCase();
        if (_articles.contains(firstActualLower)) {
          if (firstActualLower != expectedArticle.toLowerCase()) {
            mistakes.add(
              MistakeDetail(
                type: MistakeIssueType.wrongArticle,
                actual: actualWords.first,
                expected: expectedArticle,
              ),
            );
          }
        } else {
          // User omitted the article (e.g. wrote "Buch" instead of "das Buch")
          mistakes.add(
            MistakeDetail(
              type: MistakeIssueType.missingArticle,
              actual: actualWords.first,
              expected: expectedArticle,
            ),
          );
        }
      }
    }

    // Word-by-word comparison for multi-word phrases if not already explained
    if (expectedWords.length > 1 && actualWords.isNotEmpty) {
      final hasArticleIssue = mistakes.any(
        (m) =>
            m.type == MistakeIssueType.missingArticle ||
            m.type == MistakeIssueType.wrongArticle,
      );
      final startIdx =
          hasArticleIssue &&
              mistakes.any((m) => m.type == MistakeIssueType.missingArticle)
          ? 1
          : 0;
      if (startIdx == 0) {
        final pairCount = math.min(expectedWords.length, actualWords.length);
        for (var i = 0; i < pairCount; i++) {
          final ew = expectedWords[i];
          final aw = actualWords[i];
          if (i == 0 &&
              mistakes.any((m) => m.type == MistakeIssueType.wrongArticle)) {
            continue;
          }
          if (_stripOuterPunctuation(ew) != _stripOuterPunctuation(aw)) {
            if (ew.toLowerCase() == aw.toLowerCase() &&
                mistakes.every((m) => m.type != MistakeIssueType.capitalization)) {
              mistakes.add(
                MistakeDetail(
                  type: MistakeIssueType.capitalization,
                  actual: aw,
                  expected: ew,
                  wordIndex: i + 1,
                ),
              );
            } else if (_foldUmlauts(ew.toLowerCase()) ==
                    _foldUmlauts(aw.toLowerCase()) &&
                mistakes.every(
                  (m) => m.type != MistakeIssueType.umlautOrEszett,
                )) {
              mistakes.add(
                MistakeDetail(
                  type: MistakeIssueType.umlautOrEszett,
                  actual: aw,
                  expected: ew,
                  wordIndex: i + 1,
                ),
              );
            } else {
              mistakes.add(
                MistakeDetail(
                  type: MistakeIssueType.wordMismatch,
                  actual: aw,
                  expected: ew,
                  wordIndex: i + 1,
                ),
              );
            }
          }
        }
        if (actualWords.length < expectedWords.length) {
          for (var i = actualWords.length; i < expectedWords.length; i++) {
            mistakes.add(
              MistakeDetail(
                type: MistakeIssueType.missingWord,
                expected: expectedWords[i],
                wordIndex: i + 1,
              ),
            );
          }
        } else if (actualWords.length > expectedWords.length) {
          for (var i = expectedWords.length; i < actualWords.length; i++) {
            mistakes.add(
              MistakeDetail(
                type: MistakeIssueType.extraWord,
                actual: actualWords[i],
                wordIndex: i + 1,
              ),
            );
          }
        }
      }
    }

    if (mistakes.isEmpty) {
      mistakes.add(
        MistakeDetail(
          type: MistakeIssueType.spelling,
          actual: cleanActual,
          expected: cleanExpected,
        ),
      );
    }

    final diff = _computeCharDiff(cleanExpected, cleanActual);
    final equalCount = diff.$1.where((c) => c.kind == DiffKind.equal).length;
    final maxLen = math.max(cleanExpected.length, cleanActual.length);
    final similarity = maxLen == 0 ? 1.0 : equalCount / maxLen;

    return VocabCheckResult(
      isCorrect: false,
      expected: cleanExpected,
      actual: cleanActual,
      expectedDiff: diff.$1,
      actualDiff: diff.$2,
      mistakes: mistakes,
      similarity: similarity,
    );
  }

  static String _foldUmlauts(String input) => input
      .replaceAll('ä', 'a')
      .replaceAll('ö', 'o')
      .replaceAll('ü', 'u')
      .replaceAll('ß', 'ss');

  /// Computes character-level LCS diff returning `(expectedDiff, actualDiff)`.
  static (List<DiffChar>, List<DiffChar>) _computeCharDiff(
    String expected,
    String actual,
  ) {
    final e = expected.split('');
    final a = actual.split('');
    final m = e.length;
    final n = a.length;

    final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));
    for (var i = m - 1; i >= 0; i--) {
      for (var j = n - 1; j >= 0; j--) {
        if (e[i] == a[j]) {
          dp[i][j] = dp[i + 1][j + 1] + 1;
        } else {
          dp[i][j] = math.max(dp[i + 1][j], dp[i][j + 1]);
        }
      }
    }

    final expectedOut = <DiffChar>[];
    final actualOut = <DiffChar>[];

    var i = 0;
    var j = 0;
    while (i < m && j < n) {
      if (e[i] == a[j]) {
        expectedOut.add(DiffChar(e[i], DiffKind.equal));
        actualOut.add(DiffChar(a[j], DiffKind.equal));
        i++;
        j++;
      } else if (dp[i + 1][j] >= dp[i][j + 1]) {
        expectedOut.add(DiffChar(e[i], DiffKind.missing));
        i++;
      } else {
        actualOut.add(DiffChar(a[j], DiffKind.extra));
        j++;
      }
    }

    while (i < m) {
      expectedOut.add(DiffChar(e[i], DiffKind.missing));
      i++;
    }
    while (j < n) {
      actualOut.add(DiffChar(a[j], DiffKind.extra));
      j++;
    }

    return (expectedOut, actualOut);
  }
}
