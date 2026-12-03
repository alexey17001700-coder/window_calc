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

## 3.4.139+204 — балконный блок: тап по окну меняет обозначение створки
`lib/window_visual.dart`: конструктор `_BalconyVisual` → +параметр `onWinCellTap`; +поле `final ValueChanged<int>? onWinCellTap`
`lib/window_visual.dart`: `onTapUp` балкона → тап по оконной части считает попадание через `_winCellHit` и вызывает `onWinCellTap(ci)` (раньше только `onWinTap` — смена стеклопакета)
`lib/window_visual.dart`: +метод `_winCellHit(size, p)` — номер части окна по `_sashRects`
`lib/onboarding.dart`: балконный блок → +`onWinCellTap`, крутит `_winCellModes[i]` по `kSashModeNames.length` (глухая → поворотная → ПО → откидная)
`pubspec.yaml`: 3.4.138+203 → 3.4.139+204

## 3.4.138+203 — убрана рамка стены вокруг изделия на чертеже
`lib/window_visual.dart`: `paint()` обычного окна → `canvas.drawRect(g.wall, _line(_ink, 1.2))` удалён (рамка вокруг изделия пересекалась с выносными линиями размеров)
`lib/window_visual.dart`: `paint()` балконного блока → `canvas.drawRect(g.wall, _line(_ink, 1.2))` удалён
`pubspec.yaml`: 3.4.137+202 → 3.4.138+203

## 3.4.137+202 — сохранённый замер открывается целиком и дублируется
`lib/measure_history.dart`: `MeasureRecord` → +17 полей (glassCam, glassThk, sashIdx, sashManual, secW, hinges, doorHinges, doorMode, doorOnLeft, doorKind, winParts, winCellModes, winSecW, visSizes, orderNo, duplicateOf) — раньше хранилось только 15 полей, лист не восстанавливался
`lib/measure_history.dart`: `toJson()` / `fromJson()` → +17 полей с дефолтами (старые записи не ломаются)
`lib/measure_history.dart`: `HistoryView` → +`onOpen`; в раскрытой карточке +кнопка «📄 ОТКРЫТЬ ЗАМЕР» и блок «ДУБЛЬ», если запись — копия
`lib/onboarding.dart`: `OnboardingScreen` → +параметр `draft`; `_loadDraft()` заполняет мастер из записи и открывает шаг 5 (ЗАМЕРНЫЙ ЛИСТ)
`lib/onboarding.dart`: `_saveRecord()` → пишет 17 новых полей + `duplicateOf: widget.draft?.id`
`lib/onboarding.dart`: +`_openHistory()` / `_openDraft()` — открытие записи в новом мастере
`lib/main.dart`: `_openArchive()` → передаёт `onOpen: _openDraft`; +`_openDraft()`
`pubspec.yaml`: 3.4.136+201 → 3.4.137+202

## 3.4.136+201 — диалог обновления возвращён: один раз на версию
`lib/main.dart`: `_boot()` → восстановлен показ диалога, но только если версия не отложена (`UpdateChecker.isSkipped`)
`lib/update_checker.dart`: +`isSkipped()` / `markSkipped()`, ключ `update_skipped_version` в shared_preferences
`lib/update_checker.dart`: диалог, кнопка «Позже» → `markSkipped(newVersion)` (раньше просто закрывала)
`lib/update_checker.dart`: `checkOnStart()` → +проверка `isSkipped`, отложенную версию не показывает
`pubspec.yaml`: 3.4.135+200 → 3.4.136+201

## 3.4.135+200 — диалог обновления больше не выскакивает сам при запуске
`lib/main.dart`: `_boot()` → блок `if (_updateVersion != null) UpdateChecker.showUpdate(...)` удалён (диалог всплывал на каждом старте)
`lib/main.dart`: `_checkButton()` → подпись `'ПРОВЕРИТЬ ОБНОВЛЕНИЕ'` → `'ОБНОВЛЕНИЕ v<версия> · НАЖАТЬ'`, когда релиз новее
`pubspec.yaml`: 3.4.134+199 → 3.4.135+200

## 3.4.134+199 — «ДАЛЕЕ» больше не выкидывает в меню, пустой замер доходит до листа
`lib/onboarding.dart`: дерево, кнопка без выбора «ДАЛЕЕ» → `widget.onFinish` заменён на `_confirmTree` (идет вперёд, а не в меню)
`lib/measure_sizes.dart`: пустой список пунктов → был тупик «НИЧЕГО НЕ ВЫБРАНО» без кнопок, стало «К ДЕРЕВУ» + «ДАЛЕЕ» (`onDone(const {})`)
`lib/price_estimate.dart`: `EstimateView` кнопка «ЗАМЕРНЫЙ ЛИСТ» → `empty ? null : onNext` заменено на `onNext` (пустая смета больше не блокирует лист)
`lib/price_estimate.dart`: подпись пустой сметы → «РАЗМЕРЫ НЕ ЗАПОЛНЕНЫ · ЛИСТ БУДЕТ ПУСТЫМ»
`pubspec.yaml`: 3.4.133+198 → 3.4.134+199

## 3.4.133+198 — панель адресатов убрана с выхода из замера
`lib/measure_sheet.dart`: нижняя кнопка «ОТПРАВИТЬ» → «ГОТОВО · МЕНЮ» (`widget.onFinish` — выход в меню)
`lib/measure_sheet.dart`: +`_sendRow()` — «ОТПРАВИТЬ ЛИСТ» перенесена в тело листа
`pubspec.yaml`: 3.4.132+197 → 3.4.133+198
