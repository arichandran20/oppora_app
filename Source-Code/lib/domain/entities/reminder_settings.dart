/// Persisted daily learning reminder & motivational notification preferences.
class ReminderSettings {
  const ReminderSettings({
    this.enabled = true,
    this.hour = 19,
    this.minute = 0,
    this.motivationalEnabled = true,
    this.streakGuardEnabled = true,
    this.activeDays = const <int>[1, 2, 3, 4, 5, 6, 7],
  });

  final bool enabled;
  final int hour;
  final int minute;
  final bool motivationalEnabled;
  final bool streakGuardEnabled;

  /// Weekday numbers `1` (Mon) .. `7` (Sun).
  final List<int> activeDays;

  String get formattedTime {
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$hour12:$mm $period';
  }

  ReminderSettings copyWith({
    bool? enabled,
    int? hour,
    int? minute,
    bool? motivationalEnabled,
    bool? streakGuardEnabled,
    List<int>? activeDays,
  }) {
    return ReminderSettings(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      motivationalEnabled: motivationalEnabled ?? this.motivationalEnabled,
      streakGuardEnabled: streakGuardEnabled ?? this.streakGuardEnabled,
      activeDays: activeDays ?? this.activeDays,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'enabled': enabled,
      'hour': hour,
      'minute': minute,
      'motivationalEnabled': motivationalEnabled,
      'streakGuardEnabled': streakGuardEnabled,
      'activeDays': activeDays,
    };
  }

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    final rawDays = json['activeDays'];
    final days = rawDays is List
        ? rawDays.whereType<num>().map((e) => e.toInt()).toList()
        : const <int>[1, 2, 3, 4, 5, 6, 7];
    return ReminderSettings(
      enabled: json['enabled'] as bool? ?? true,
      hour: (json['hour'] as int? ?? 19).clamp(0, 23),
      minute: (json['minute'] as int? ?? 0).clamp(0, 59),
      motivationalEnabled: json['motivationalEnabled'] as bool? ?? true,
      streakGuardEnabled: json['streakGuardEnabled'] as bool? ?? true,
      activeDays: days.isEmpty ? const <int>[1, 2, 3, 4, 5, 6, 7] : days,
    );
  }
}

abstract final class MotivationalQuotes {
  static const List<String> defaults = <String>[
    'Every opposite pair you learn doubles the precision of your English!',
    'Five focused minutes today builds a stronger vocabulary tomorrow.',
    'Contrast makes meaning unforgettable — keep your streak shining!',
    'Small daily wins turn tricky words into effortless fluency.',
    'Progress beats perfection. Flip three flashcards to get started!',
    'Strong speakers know not just what a word means, but its opposite.',
    'Your future self will thank you for today’s quick practice round.',
  ];

  static String forToday([List<String>? customQuotes]) {
    final list =
        (customQuotes != null && customQuotes.isNotEmpty) ? customQuotes : defaults;
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;
    return list[seed % list.length];
  }
}
