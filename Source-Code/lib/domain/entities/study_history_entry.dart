enum StudySource {
  detail('detail', 'Word Detail'),
  flashcards('flashcards', 'Flashcards'),
  quiz('quiz', 'Quiz'),
  matchGame('match_game', 'Drag & Match'),
  fillBlanks('fill_blanks', 'Fill Blanks'),
  scramble('scramble', 'Word Scramble');

  const StudySource(this.id, this.label);

  final String id;
  final String label;

  static StudySource fromId(String id) {
    return StudySource.values.firstWhere(
      (source) => source.id == id,
      orElse: () => StudySource.detail,
    );
  }
}

/// Persisted record of a previously studied opposite word pair.
class StudyHistoryEntry {
  const StudyHistoryEntry({
    required this.pairId,
    required this.lastStudiedAt,
    required this.lastSource,
    this.timesStudied = 1,
  });

  final String pairId;
  final DateTime lastStudiedAt;
  final StudySource lastSource;
  final int timesStudied;

  StudyHistoryEntry copyWith({
    DateTime? lastStudiedAt,
    StudySource? lastSource,
    int? timesStudied,
  }) {
    return StudyHistoryEntry(
      pairId: pairId,
      lastStudiedAt: lastStudiedAt ?? this.lastStudiedAt,
      lastSource: lastSource ?? this.lastSource,
      timesStudied: timesStudied ?? this.timesStudied,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'pairId': pairId,
      'lastStudiedAt': lastStudiedAt.toIso8601String(),
      'lastSource': lastSource.id,
      'timesStudied': timesStudied,
    };
  }

  factory StudyHistoryEntry.fromJson(Map<String, dynamic> json) {
    return StudyHistoryEntry(
      pairId: json['pairId'] as String? ?? '',
      lastStudiedAt:
          DateTime.tryParse(json['lastStudiedAt'] as String? ?? '') ??
              DateTime.now(),
      lastSource: StudySource.fromId(json['lastSource'] as String? ?? 'detail'),
      timesStudied: json['timesStudied'] as int? ?? 1,
    );
  }
}
