import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum SpeechAccent {
  us('en-US', 'US', 'American English'),
  uk('en-GB', 'UK', 'British English');

  const SpeechAccent(this.localeTag, this.shortLabel, this.label);

  final String localeTag;
  final String shortLabel;
  final String label;

  static SpeechAccent fromTag(String tag) {
    return SpeechAccent.values.firstWhere(
      (accent) => accent.localeTag == tag,
      orElse: () => SpeechAccent.us,
    );
  }
}

/// Clean interface for pronouncing opposite words and example sentences.
abstract interface class SpeechService {
  Future<bool> speak(
    String text, {
    SpeechAccent accent = SpeechAccent.us,
    bool slow = false,
  });

  Future<void> stop();

  void dispose();
}

/// Production Text-to-Speech implementation powered by `flutter_tts`.
///
/// Works offline on Android, iOS, macOS, Windows, and Web using each
/// platform's built-in speech synthesis engine, and degrades gracefully if no
/// TTS engine or platform channel is available (e.g. headless widget tests).
class FlutterTtsSpeechService implements SpeechService {
  FlutterTtsSpeechService() : _tts = FlutterTts() {
    _configureHandlers();
  }

  final FlutterTts _tts;
  bool _isConfigured = false;
  SpeechAccent? _lastAccent;

  void _configureHandlers() {
    try {
      _tts.setErrorHandler((_) {
        // Ignore platform TTS errors silently; callers receive bool status.
      });
    } catch (_) {
      // Safe no-op in unsupported/headless environments.
    }
  }

  Future<void> _ensureConfigured(SpeechAccent accent) async {
    if (_isConfigured && _lastAccent == accent) return;
    await _tts.setLanguage(accent.localeTag);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _lastAccent = accent;
    _isConfigured = true;
  }

  @override
  Future<bool> speak(
    String text, {
    SpeechAccent accent = SpeechAccent.us,
    bool slow = false,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;

    try {
      await _tts.stop();
      await _ensureConfigured(accent);
      // Rate 0.48 sounds natural on mobile & web; 0.30 gives clear slow practice.
      final rate = slow ? 0.30 : (kIsWeb ? 0.88 : 0.48);
      await _tts.setSpeechRate(rate);
      await _tts.speak(trimmed);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Safe no-op when channel is unavailable.
    }
  }

  @override
  void dispose() {
    try {
      _tts.stop();
    } catch (_) {
      // Safe no-op.
    }
  }
}
