/// ═══════════════════════════════════════════════════════════════════
///  ГОЛОСОВОЙ ВВОД  ·  v3.4.154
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

  /// true, если текущая попытка идёт через on-device движок.
  /// Нужен для отката на распознавание через интернет.
  bool _onDeviceAttempt = false;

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

  /// Начать слушать.
  /// Сначала пробуем on-device (офлайн), при отказе — через интернет.
  Future<void> startListening() async {
    if (!_ready && !await init()) return;

    if (!_speech.isAvailable) {
      _events.add(const VoiceEvent(
        VoiceState.error,
        'РАСПОЗНАВАНИЕ НЕДОСТУПНО — НЕТ ЯЗЫКОВОГО ПАКЕТА RU',
      ));
      return;
    }

    _onDeviceAttempt = true;
    await _listen(onDevice: true);
  }

  /// Один запуск listen с выбором движка (on-device / через сеть).
  /// cancelOnError: true — при ошибке движок сам останавливается,
  /// pauseFor 3 сек — пауза замерщика не обрывает сессию.
  Future<void> _listen({required bool onDevice}) async {
    _events.add(const VoiceEvent(VoiceState.listening));
    await _speech.listen(
      onResult: _onResult,
      listenOptions: SpeechListenOptions(
        partialResults: true,
        onDevice: onDevice,
        cancelOnError: true,
      ),
      localeId: 'ru_RU',
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
    );
  }

  /// Откат на распознавание через интернет — работу не блокируем.
  Future<void> _fallbackToNetwork() async {
    if (!_onDeviceAttempt) return;
    _onDeviceAttempt = false;
    _events.add(const VoiceEvent(
      VoiceState.listening,
      'ON-DEVICE НЕДОСТУПЕН — РАСПОЗНАВАНИЕ ЧЕРЕЗ ИНТЕРНЕТ',
    ));
    await _listen(onDevice: false);
  }

  /// Остановить прослушивание.
  Future<void> stopListening() async {
    _onDeviceAttempt = false;
    await _speech.stop();
    _events.add(const VoiceEvent(VoiceState.idle));
  }

  void _onResult(SpeechRecognitionResult r) {
    final words = r.recognizedWords;
    if (words.isNotEmpty) _fragments.add(words);
  }

  void _onStatus(String status) {
    // on-device движок не поднялся → перезапуск через интернет
    if (status == 'notAvailable') {
      if (_onDeviceAttempt) {
        unawaited(_fallbackToNetwork());
        return;
      }
    }
    if (status == 'done' || status == 'notListening') {
      _onDeviceAttempt = false;
      _events.add(const VoiceEvent(VoiceState.idle));
    }
  }

  void _onError(dynamic e) {
    // Пока идёт попытка on-device — любую ошибку трактуем как «движка нет»
    // и молча переходим на сеть, чтобы не блокировать замерщика.
    if (_onDeviceAttempt) {
      unawaited(_fallbackToNetwork());
      return;
    }
    // speech_to_text 7.4.0 не экспортирует тип SpeechRecognitionError через
    // публичные импорты → параметр dynamic; errorMsg читаем безопасно.
    String msg;
    try {
      msg = '${e.errorMsg}';
    } catch (_) {
      msg = '$e';
    }
    _events.add(VoiceEvent(VoiceState.error, 'ОШИБКА: $msg'));
  }

  void dispose() {
    _fragments.close();
    _events.close();
  }
}