import 'package:material_ui/material_ui.dart';

/// Builds a [TextSpan] highlighting whole/stem occurrences of [target] inside [text].
TextSpan buildHighlightedSentence({
  required String text,
  required String target,
  required TextStyle baseStyle,
  required TextStyle highlightStyle,
}) {
  final trimmed = target.trim();
  if (trimmed.isEmpty) {
    return TextSpan(text: text, style: baseStyle);
  }

  // Build stem-aware pattern so forms like "brightly", "created", or "running" still match gracefully.
  final pattern = RegExp(
    '\\b${RegExp.escape(trimmed)}[a-zA-Z]*\\b',
    caseSensitive: false,
  );
  final matches = pattern.allMatches(text);
  if (matches.isEmpty) {
    final fallback = RegExp(RegExp.escape(trimmed), caseSensitive: false);
    final fallbackMatches = fallback.allMatches(text);
    if (fallbackMatches.isEmpty) {
      return TextSpan(text: text, style: baseStyle);
    }
    return _spansForMatches(text, fallbackMatches, baseStyle, highlightStyle);
  }
  return _spansForMatches(text, matches, baseStyle, highlightStyle);
}

TextSpan _spansForMatches(
  String text,
  Iterable<RegExpMatch> matches,
  TextStyle baseStyle,
  TextStyle highlightStyle,
) {
  final children = <TextSpan>[];
  var cursor = 0;

  for (final match in matches) {
    if (match.start > cursor) {
      children.add(
        TextSpan(text: text.substring(cursor, match.start), style: baseStyle),
      );
    }
    children.add(
      TextSpan(
        text: text.substring(match.start, match.end),
        style: highlightStyle,
      ),
    );
    cursor = match.end;
  }

  if (cursor < text.length) {
    children.add(TextSpan(text: text.substring(cursor), style: baseStyle));
  }

  return TextSpan(children: children, style: baseStyle);
}

/// Replaces [target] inside [sentence] with a blank placeholder for fill-in-the-blank quizzes.
String maskWordInSentence({
  required String sentence,
  required String target,
  String placeholder = '________',
}) {
  final trimmed = target.trim();
  if (trimmed.isEmpty) return sentence;

  final exactPattern = RegExp(
    '\\b${RegExp.escape(trimmed)}\\b',
    caseSensitive: false,
  );
  if (exactPattern.hasMatch(sentence)) {
    return sentence.replaceFirst(exactPattern, placeholder);
  }

  // Stem fallback (e.g. 'close' matching 'closed' or 'begin' matching 'began' isn't stem-exact, so check prefix).
  final stemLength = trimmed.length > 4 ? trimmed.length - 1 : trimmed.length;
  final stem = trimmed.substring(0, stemLength);
  final stemPattern = RegExp(
    '\\b${RegExp.escape(stem)}[a-zA-Z]*\\b',
    caseSensitive: false,
  );
  if (stemPattern.hasMatch(sentence)) {
    return sentence.replaceFirst(stemPattern, placeholder);
  }

  return '$sentence  →  ($placeholder)';
}

/// Formats a [DateTime] into a compact yyyy-MM-dd key for daily streak tracking.
String formatDateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Formats a [DateTime] as a concise, learner-friendly relative label.
String formatShortDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final diff = today.difference(target).inDays;

  if (diff == 0) {
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return 'Today, $hh:$mm';
  }
  if (diff == 1) return 'Yesterday';
  if (diff < 7) return '$diff days ago';

  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
