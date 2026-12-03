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

## 3.4.150+215 — закрытие приложения плагином flutter_exit_app
`pubspec.yaml`: +`flutter_exit_app: ^1.2.0` в `dependencies`; 3.4.149+214 → 3.4.150+215
`lib/update_checker.dart`: +импорт `package:flutter_exit_app/flutter_exit_app.dart`; после `OpenFilex.open` — `exit(0)` → `await FlutterExitApp.exitApp(iosForceExit: true)`

## 3.4.149+214 — фикс «разборки» 3D-инструментов на запчасти в полёте
`lib/viewer3d.dart`: `_box`/`_prism`/`_cone` — `pl.apply(v) + c` → `pl == null ? v + c : pl.apply(v + c)` (поворот применялся только к локальной вершине, смещение детали `c` не вращалось → детали разлетались)
`pubspec.yaml`: 3.4.148+213 → 3.4.149+214

## 3.4.148+213 — жёсткое закрытие приложения при установке (exit(0))
`lib/update_checker.dart`: блок после `OpenFilex.open` — `SystemNavigator.pop()` → `exit(0)` (Android); убран неиспользуемый импорт `package:flutter/services.dart`
`pubspec.yaml`: 3.4.147+212 → 3.4.148+213
