# Ошибка сборки window_calc

_Устаревший лог удалён 2026-12-04 (Архитектор Штаба)._

## Что было

Прогон **47320904498** (2026-12-04 11:10 UTC) упал на этапе
`kernel_snapshot_program`:

```
lib/measure_sizes.dart:381:13: Error: The method '_voiceVisible' isn't defined
lib/measure_sizes.dart:381:30: Error: The method '_voiceCard' isn't defined
        if (_voiceVisible()) _voiceCard(),
```

**Причина:** в версии 3.4.159+224 удалили голосовую функцию (методы
`_voiceVisible`, `_voiceCard`, `_micButton`), но вызов в `build()` остался.

## Текущее состояние кода

- `search_in_repo "_voiceVisible"` / `"_voiceCard"` → в `lib/` совпадений **нет**.
- `pubspec.yaml` → `speech_to_text` в зависимостях **отсутствует**.
- Версия: `3.4.159+224`.

**Вывод:** ошибка устранена, код собираемый. Лог оставлен как справка.

---

_Новый лог появится здесь автоматически, если следующий прогон упадёт._
