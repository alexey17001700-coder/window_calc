/// ═══════════════════════════════════════════════════════════════════
///  ГОЛОСОВОЙ ВВОД  ·  v3.4.153
///  Офлайн-распознавание речи замерщика (speech_to_text).
///  TTS НЕ делаем — только распознавание.
///  Singleton: VoiceInputService.instance (стиль проекта — без Provider).
/// ═══════════════════════════════════════════════════════════════════
import 'dart:async';

import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Состояние сервиса.
enum VoiceState { idle, listening, error }

/// Событие состояния (для стрима voiceEvents).
class VoiceEvent {
  const VoiceEvent(this.state, [this.message]);

  final VoiceState state;

  /// Текст ошибки: нет разрешения, нет языкового пакета и т.п.
  final String? message;

  @override
  String toString() => 'VoiceEvent($state${message == null ? '' : ': $message'})';
}

/// Сервис голосового ввода: разрешение, старт/стоп, частичные результаты.
class VoiceInputService {
  VoiceInputService._();

  /// Единственный экземпляр (DI-стиль проекта — синглтон).
  static final VoiceInputService instance = VoiceInputService._();

  final SpeechToText _speech = SpeechToText();

  final StreamController<String> _fragments =
      StreamController<String>.broadcast();
  final StreamController<VoiceEvent> _events =
      StreamController<VoiceEvent>.broadcast();

  bool _ready = false;

  /// Частичные результаты распознавания (текст целиком, не дельта).
  Stream<String> get speechFragments => _fragments.stream;

  /// Состояние и ошибки.
  Stream<VoiceEvent> get voiceEvents => _events.stream;

  bool get isListening => _speech.isListening;

  /// Запрос разрешения RECORD_AUDIO + инициализация движка.
  Future<bool> init() async {
    if (_ready) return true;
    try {
      final ok = await _speech.initialize(
        onStatus: _onStatus,
        onError: _onError,
      );
      if (!ok) {
        _events.add(const VoiceEvent(
          VoiceState.error,
          'НЕТ ДОСТУПА К МИКРОФОНУ — РАЗРЕШИ В НАСТРОЙКАХ',
        ));
        return false;
      }
      _ready = true;
      return true;
    } catch (e) {
      _events.add(VoiceEvent(VoiceState.error, 'ОШИБКА ИНИЦИАЛИЗАЦИИ: $e'));
      return false;
    }
  }

  /// Начать слушать (локаль ru_RU, частичные результаты).
  Future<void> startListening() async {
    if (!_ready && !await init()) return;

    if (!_speech.isAvailable) {
      _events.add(const VoiceEvent(
        VoiceState.error,
        'РАСПОЗНАВАНИЕ НЕДОСТУПНО — НЕТ ЯЗЫКОВОГО ПАКЕТА RU',
      ));
      return;
    }

    _events.add(const VoiceEvent(VoiceState.listening));
    await _speech.listen(
      onResult: _onResult,
      listenOptions: SpeechListenOptions(partialResults: true),
      localeId: 'ru_RU',
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 4),
    );
  }

  /// Остановить прослушивание.
  Future<void> stopListening() async {
    await _speech.stop();
    _events.add(const VoiceEvent(VoiceState.idle));
  }

  void _onResult(SpeechRecognitionResult r) {
    final words = r.recognizedWords;
    if (words.isNotEmpty) _fragments.add(words);
  }

  void _onStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      _events.add(const VoiceEvent(VoiceState.idle));
    }
  }

  void _onError(SpeechRecognitionError e) {
    _events.add(VoiceEvent(VoiceState.error, 'ОШИБКА: ${e.errorMsg}'));
  }

  void dispose() {
    _fragments.close();
    _events.close();
  }
}
