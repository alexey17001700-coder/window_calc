# Changelog · window_calc

ФОРМАТ ЗАПИСИ (кратко, без размазни):
```
## <версия> — <одна строка: что сделано>
<файл>: было → стало
```
Пишем только то, что менялось: файл, строка/блок, было → стало. Без описаний,
без «что просил Босс», без пересказа кода.

ЛИМИТ: храним НЕ БОЛЬШЕ 5 последних записей. Появилась шестая — самая старая
удаляется. Файл не растёт.

---

## 3.4.161+226 — цвет/RAL/класс/расширения допов уходят в замерный лист и историю
`lib/window_extras.dart` — +`onMeta` (колбэк наверх), `_metaOf()` (ОТЛИВ→ЦВЕТ, ПОДОКОННИК→КЛАСС, АБРИС→ШИРИНА/РУЛОНОВ, ПСУЛ→РАСШИРЕНИЕ/МЕТРОВ), `_reportMeta()`, `_touch()` (5 мест смены → сразу наверх); `lib/onboarding.dart` — +поле `_extraMeta`, `onMeta: (m) => setState(...)`, `extraMeta: _extraMeta` в замерный лист и историю; `lib/measure_sheet.dart` — +параметр `extraMeta`, `_sizesLine()` склеивает размеры+мета, `_sizeItem()` +строка мета; `lib/measure_history.dart` — +поле `extraMeta`, `toJson`/`fromJson`, строка «РАЗМЕРЫ» в карточке +мета; `pubspec.yaml` — 3.4.160+225 → 3.4.161+226

## 3.4.160+225 — блок допов под чертежом на визуалке
НОВЫЙ `lib/window_extras.dart`: константы `kRalPopular` (20 RAL), `kBaseColors` (БЕЛЫЙ/КОРИЧНЕВЫЙ/СЕРЫЙ), `kPsulRollM` (15×30 / 10×20, рулон 6 м), `kAbrisWidths` (100/150/200), `kAbrisRollM` (21 м), функция `extraKindOf`, виджет `ExtrasBlock`; `lib/onboarding.dart` — +импорт `window_extras.dart`, в `_visualStepOld()` после `WindowVisual` +`ExtrasBlock` (ОТЛИВ: глубина×длина+цвет 3 кнопки/RAL; ПОДОКОННИК: глубина×длина+БЮДЖЕТ/ДОРОГОЙ; АБРИС: ширина 100/150/200×длина+рулоны ÷21; ПСУЛ: 15×30/10×20+шт, метры = шт×6); `pubspec.yaml` — 3.4.159+224 → 3.4.160+225

## 3.4.159+224 — удалена голосовая функция (распознавание речи)
УДАЛЕНЫ файлы: `lib/services/voice_input_service.dart`, `lib/utils/dimension_parser.dart`, `test/dimension_parser_test.dart`; `lib/measure_sizes.dart` — убраны импорты голоса, класс `_UndoEntry`, поля `_voice/_fragSub/_evSub/_listening/_heard/_voiceError/_pending/_justInserted/_pulseTimer/_undo`, `initState`, методы `_onVoice/_applyVoice/_insert/_specFor/_undoLast/_voiceVisible/_micButton/_voiceCard`, вызовы `_micButton()`/`_voiceCard()` в `build`; `pubspec.yaml` — `speech_to_text: ^7.0.0` удалён, 3.4.158+223 → 3.4.159+224

## 3.4.158+223 — фикс сборки: тип SpeechRecognitionError не резолвится (speech_to_text 7.4.0)
`lib/services/voice_input_service.dart`: `_onError(SpeechRecognitionError e)` → `_onError(dynamic e)` (пакет не экспортирует тип → Dart падал: `voice_input_service.dart:151: Type 'SpeechRecognitionError' not found`); `e.errorMsg` читается через try/catch; 3.4.157+222 → 3.4.158+223

## 3.4.157+222 — фикс сборки: NDK 27 для плагинов (flutter.ndkVersion = null)
`.github/workflows/build.yml`: шаг `Set Android SDK levels` +`sed` для `ndkVersion` в `android/app/build.gradle` → `"27.0.12077973"`; шаг `Patch plugin Gradle files` — в sed-цикл плагинов +`s/flutter\.ndkVersion/"27.0.12077973"/g`, в map `project.ext.flutter` +поле `ndkVersion` (было: `flutter.ndkVersion` = null → Gradle падал на `speech_to_text-7.4.0/android/build.gradle:17`: `setNdkVersion ... parameter <set-?> is null`); 3.4.156+221 → 3.4.157+222

## 3.4.156+221 — фикс сборки: speech_to_text 7.x несовместим с Flutter 3.24
`.github/workflows/build.yml`: +шаг `Patch plugin Gradle files` (после `Set Android SDK levels`) — в `~/.pub-cache/.../*/android/build.gradle` заменяет `flutter.compileSdkVersion`→36, `flutter.minSdkVersion`→23, `flutter.targetSdkVersion`→35 + добавляет плагинам объект `flutter` через `subprojects` в `android/build.gradle` (в Flutter 3.24 у плагинов нет `flutter` → Gradle падал на `speech_to_text-7.4.0/android/build.gradle:16`: `Could not get unknown property 'flutter'`); 3.4.155+220 → 3.4.156+221

