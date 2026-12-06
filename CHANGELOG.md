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

## 3.4.164+229 — откосы и ПСУЛ: верх + 2 бока (без низа), высота по двери
`lib/price_estimate.dart` — `case 'С ОТКОСАМИ'`: было «периметр» `2*(w+h)` → стало `(w+0.2) + 2*(h+0.2)` (верх = общая ширина, 2 бока = высота двери / макс. высота, низ НЕ считается, запас по 100 мм с каждой стороны); `case 'ПСУЛ'`: фолбэк рулонов тоже по новой длине (верх + 2 бока); убрана неиспользуемая `perim`; `pubspec.yaml` — 3.4.163+228 → 3.4.164+229

## 3.4.163+228 — фикс: дефолтные размеры допов попадают в Замерный лист
`lib/window_extras.dart` — в `initState()` после `_sync()` добавлен `WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _report(); })`: раньше `_report()` шёл только из `_touch()`/`onChanged`, поэтому нетронутые дефолты (отлив 100×(ширина+200), подоконник 350×…, абрис ширина+2×высота, ПСУЛ 1 шт) не уходили наверх → в листе «РАЗМЕРЫ НЕ ЗАПОЛНЕНЫ»; `pubspec.yaml` — 3.4.162+227 → 3.4.163+228

## 3.4.162+227 — ПСУЛ и АБРИС: цена за рулон (убрано поле «₽ за м.п.»)
`lib/price_editor.dart` — группа «КОМПЛЕКТАЦИЯ · ₽ ЗА М.П.»: убрано поле `psuPerM` (ПСУЛ, ₽ за м.п.); +новая группа «КОМПЛЕКТАЦИЯ · ₽ ЗА РУЛОН» с `psuPerRoll` (ПСУЛ · рулон 6 м) и `abrisPerRoll` (АБРИС · рулон 21 м); `pubspec.yaml` — 3.4.161+226 → 3.4.162+227

## 3.4.161+226 — цвет/RAL/класс/расширения допов уходят в замерный лист и историю
`lib/window_extras.dart` — +`onMeta` (колбэк наверх), `_metaOf()` (ОТЛИВ→ЦВЕТ, ПОДОКОННИК→КЛАСС, АБРИС→ШИРИНА/РУЛОНОВ, ПСУЛ→РАСШИРЕНИЕ/МЕТРОВ), `_reportMeta()`, `_touch()` (5 мест смены → сразу наверх); `lib/onboarding.dart` — +поле `_extraMeta`, `onMeta: (m) => setState(...)`, `extraMeta: _extraMeta` в замерный лист и историю; `lib/measure_sheet.dart` — +параметр `extraMeta`, `_sizesLine()` склеивает размеры+мета, `_sizeItem()` +строка мета; `lib/measure_history.dart` — +поле `extraMeta`, `toJson`/`fromJson`, строка «РАЗМЕРЫ» в карточке +мета; `pubspec.yaml` — 3.4.160+225 → 3.4.161+226

## 3.4.160+225 — блок допов под чертежом на визуалке
НОВЫЙ `lib/window_extras.dart`: константы `kRalPopular` (20 RAL), `kBaseColors` (БЕЛЫЙ/КОРИЧНЕВЫЙ/СЕРЫЙ), `kPsulRollM` (15×30 / 10×20, рулон 6 м), `kAbrisWidths` (100/150/200), `kAbrisRollM` (21 м), функция `extraKindOf`, виджет `ExtrasBlock`; `lib/onboarding.dart` — +импорт `window_extras.dart`, в `_visualStepOld()` после `WindowVisual` +`ExtrasBlock` (ОТЛИВ: глубина×длина+цвет 3 кнопки/RAL; ПОДОКОННИК: глубина×длина+БЮДЖЕТ/ДОРОГОЙ; АБРИС: ширина 100/150/200×длина+рулоны ÷21; ПСУЛ: 15×30/10×20+шт, метры = шт×6); `pubspec.yaml` — 3.4.159+224 → 3.4.160+225

## 3.4.159+224 — удалена голосовая функция (распознавание речи)
УДАЛЕНЫ файлы: `lib/services/voice_input_service.dart`, `lib/utils/dimension_parser.dart`, `test/dimension_parser_test.dart`; `lib/measure_sizes.dart` — убраны импорты голоса, класс `_UndoEntry`, поля `_voice/_fragSub/_evSub/_listening/_heard/_voiceError/_pending/_justInserted/_pulseTimer/_undo`, `initState`, методы `_onVoice/_applyVoice/_insert/_specFor/_undoLast/_voiceVisible/_micButton/_voiceCard`, вызовы `_micButton()`/`_voiceCard()` в `build`; `pubspec.yaml` — `speech_to_text: ^7.0.0` удалён, 3.4.158+223 → 3.4.159+224




