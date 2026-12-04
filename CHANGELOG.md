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

## 3.4.156+221 — фикс сборки: speech_to_text 7.x несовместим с Flutter 3.24
`.github/workflows/build.yml`: +шаг `Patch plugin Gradle files` (после `Set Android SDK levels`) — в `~/.pub-cache/.../*/android/build.gradle` заменяет `flutter.compileSdkVersion`→36, `flutter.minSdkVersion`→23, `flutter.targetSdkVersion`→35 + добавляет плагинам объект `flutter` через `subprojects` в `android/build.gradle` (в Flutter 3.24 у плагинов нет `flutter` → Gradle падал на `speech_to_text-7.4.0/android/build.gradle:16`: `Could not get unknown property 'flutter'`); 3.4.155+220 → 3.4.156+221

## 3.4.155+220 — фикс сборки: package_info_plus 9.x несовместим с Flutter 3.24
`pubspec.yaml`: `package_info_plus: ^9.0.1` → `^8.1.0` (9.x требует Flutter 3.27+, а в build.yml Flutter 3.24.0 → Gradle падал на `package_info_plus-9.0.1/android/build.gradle:30`: `Could not get unknown property 'flutter'`); 3.4.154+219 → 3.4.155+220

## 3.4.154+219 — фикс сборки: конфликт web (package_info_plus ↔ speech_to_text)
`pubspec.yaml`: `package_info_plus: 5.0.1` → `^9.0.1` (5.0.1 требует `web <0.5.0`, а `speech_to_text 7.x` — `web ^1.0.0` → version solving failed); 3.4.153+218 → 3.4.154+219

## 3.4.153+218 — голосовой замер: распознавание речи + парсер размеров
`pubspec.yaml`: +`speech_to_text: ^7.0.0` в `dependencies`; 3.4.152+217 → 3.4.153+218
`lib/services/voice_input_service.dart`: НОВЫЙ — `VoiceInputService` (singleton), `init()` (RECORD_AUDIO), `startListening()`/`stopListening()`, стримы `speechFragments` (partialResults, ru_RU) и `voiceEvents` (`VoiceState` idle/listening/error)
`lib/utils/dimension_parser.dart`: НОВЫЙ — `DimensionParser.parse()` (чистый Dart): ключевые слова полей, числа цифрами и словами («один триста»→1300), «метр»→×100, «с половиной»→+0.5, триггер «замер» обязателен; выход `ParsedDimension` / `ParseAmbiguity`
`test/dimension_parser_test.dart`: НОВЫЙ — 36 юнит-тестов
`lib/measure_sizes.dart`: +кнопка-микрофон в шапке, +карточка распознавания («СЛУШАЮ…»), +анимированная вставка (`AnimatedContainer`), +выбор варианта при `ParseAmbiguity`, +«ОТМЕНИТЬ ПОСЛЕДНЕЕ»
`.github/workflows/build.yml`: стр. 56 в `Add permissions` +`RECORD_AUDIO`

## 3.4.152+217 — фикс сборки (версия flutter_exit_app) + лог pub get
`pubspec.yaml`: `flutter_exit_app: ^1.2.0` → `^2.1.2` (старая версия не резолвится → падал `flutter pub get`); 3.4.151+216 → 3.4.152+217
`.github/workflows/build.yml`: стр. 23 `flutter pub get` → `flutter pub get 2>&1 | tee /tmp/pubget.log`; стр. 118 `cat /tmp/build_*.log` → `cat /tmp/build_*.log /tmp/pubget.log`

## 3.4.151+216 — лазерный уровень в 3D-заставке + динамические размеры
`lib/viewer3d.dart`: +`_buildLaser()` — кубик-лазер летит по горизонтальной орбите (плоскость XZ, r=1.22), 4 луча к углам окна (`MaskFilter.blur` + `BlendMode.plus`); +`_drawLabel()` (TextPainter) — пульсирующие «1300 мм» / «1400 мм»; `_Prim` +поле `blur`; `_ScenePainter` +поле `time`
`pubspec.yaml`: 3.4.150+215 → 3.4.151+216




