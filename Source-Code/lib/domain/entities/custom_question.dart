import 'word_enums.dart';

/// Custom quiz question created in the Admin Dashboard and persisted locally.
class CustomQuestion {
  const CustomQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.category,
    required this.difficulty,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final WordCategory category;
  final DifficultyLevel difficulty;

  String get correctAnswer =>
      (correctIndex >= 0 && correctIndex < options.length)
          ? options[correctIndex]
          : '';

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'prompt': prompt,
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation,
      'category': category.id,
      'difficulty': difficulty.id,
    };
  }

  factory CustomQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final opts = rawOptions is List
        ? rawOptions.map((e) => e.toString()).toList()
        : <String>['Option A', 'Option B', 'Option C', 'Option D'];
    return CustomQuestion(
      id: json['id'] as String? ?? '',
      prompt: json['prompt'] as String? ?? '',
      options: opts,
      correctIndex: (json['correctIndex'] as int? ?? 0)
          .clamp(0, opts.isEmpty ? 0 : opts.length - 1),
      explanation: json['explanation'] as String? ?? '',
      category: WordCategory.fromId(json['category'] as String? ?? 'everyday'),
      difficulty:
          DifficultyLevel.fromId(json['difficulty'] as String? ?? 'beginner'),
    );
  }
}
