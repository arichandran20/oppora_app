import 'word_enums.dart';

class QuizAnswerRecord {
  const QuizAnswerRecord({
    required this.pairId,
    required this.prompt,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    required this.explanation,
  });

  final String pairId;
  final String prompt;
  final String selectedAnswer;
  final String correctAnswer;
  final bool isCorrect;
  final String explanation;
}

class QuizResult {
  const QuizResult({
    required this.id,
    required this.completedAt,
    required this.mode,
    required this.correctCount,
    required this.totalCount,
    required this.categoryFilter,
    required this.answers,
    this.isTimed = false,
    this.scorePoints = 0,
    this.secondsPerQuestion = 0,
  });

  final String id;
  final DateTime completedAt;
  final QuizMode mode;
  final int correctCount;
  final int totalCount;
  final String? categoryFilter;
  final List<QuizAnswerRecord> answers;
  final bool isTimed;
  final int scorePoints;
  final int secondsPerQuestion;

  double get accuracy => totalCount == 0 ? 0 : correctCount / totalCount;

  int get percentage => (accuracy * 100).round();

  String get gradeLabel {
    if (percentage >= 90) return 'Excellent!';
    if (percentage >= 75) return 'Great work!';
    if (percentage >= 50) return 'Keep practicing!';
    return 'Good start!';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'completedAt': completedAt.toIso8601String(),
      'mode': mode.id,
      'correctCount': correctCount,
      'totalCount': totalCount,
      'categoryFilter': categoryFilter,
      'isTimed': isTimed,
      'scorePoints': scorePoints,
      'secondsPerQuestion': secondsPerQuestion,
    };
  }

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      id: json['id'] as String? ?? '',
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.now(),
      mode: QuizMode.fromId(json['mode'] as String? ?? 'mixed'),
      correctCount: json['correctCount'] as int? ?? 0,
      totalCount: json['totalCount'] as int? ?? 0,
      categoryFilter: json['categoryFilter'] as String?,
      isTimed: json['isTimed'] as bool? ?? false,
      scorePoints: json['scorePoints'] as int? ?? 0,
      secondsPerQuestion: json['secondsPerQuestion'] as int? ?? 0,
      answers: const <QuizAnswerRecord>[],
    );
  }
}
