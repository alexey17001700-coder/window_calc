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

## 3.4.208+273 — балкон/лоджия: панель створок обычного окна убрана, зоны двери отключены при noDoor
`lib/onboarding.dart` — `_sashControls(sashes)` показывалась и для остекления балкона/лоджии (`_isBalcony` = только «БАЛКОННЫЙ БЛОК»), а её чипы пишут в `_sashManual` / `_sashModes` / `_secW`, тогда как чертёж остекления читает `_winParts` / `_winCellModes` / `_winSecW` — чипы «СТВОРКИ 1–4» ничего не меняли. Теперь `else if (_balconyForm.isEmpty)`: у остекления остаются только `_formInfo()` / `_glazingParts()` / `_sidePanel()`. `lib/window_visual.dart` — при `noDoor` отключены зоны двери в `_dimHit` (`ВЫСОТА`, `ШИРИНА ДВЕРИ`) и её размер в `paint()`: `doorOuter` нулевой ширины возвращал `ШИРИНА ДВЕРИ` вместо `null` и съедал тап по правой нижней части. `pubspec.yaml` — 3.4.207+272 → 3.4.208+273

## 3.4.207+272 — визуалка в смете/листе: боковые части, режимы, без двери, соединители
`lib/measure_sheet.dart` — в `MeasureSheetView` добавлены поля `sideLeftFrac` / `sideRightFrac` / `sideLeftMode` / `sideRightMode` / `noDoor` / `winJoints`, в балконную ветку `WindowVisual` они переданы (раньше лист рисовал балконный блок с дверью и без боковых). `lib/onboarding.dart` — проброс этих 6 значений из мастера в лист. `lib/window_visual.dart` — `_BalconyPainter.shouldRepaint` дополнен 7 сравнениями (`winJoints`, доли и режимы боковых, `noDoor`, `tappable`): чертёж теперь перерисовывается при смене режима боковой, формы и соединителей. `pubspec.yaml` — 3.4.206+271 → 3.4.207+272

## 3.4.205+270 — остекление балкона/лоджии: боковые части видны, двери нет
`lib/onboarding.dart` — `WindowVisual` получал `balcony: _isBalcony`, а `_isBalcony` = только «БАЛКОННЫЙ БЛОК». Для БАЛКОН/ЛОДЖИЯ (новая ветка дерева) рисовалось обычное окно → боковые части не появлялись. Теперь `balcony: _isBalcony || _balconyForm.isNotEmpty`, добавлен `noDoor: _balconyForm.isNotEmpty`. `lib/window_visual.dart` — новый признак `noDoor`: `_winFrac` и `_winHFrac` возвращают 1.0 (передняя часть = цельное окно во всю высоту), дверь, простенок, Г-образный проём, планка и размеры двери не рисуются. `pubspec.yaml` — 3.4.204+269 → 3.4.205+270

## 3.4.204+269 — режим боковой части: глухое / створка (хвост подэтапа 4.4)
`lib/window_visual.dart` — `_sidePart(canvas, r, mode)`: при `mode != 0` рисуются диагонали открывания и ручка, подпись «СЭНДВИЧ · СТВОРКА»; вызовы передают `sideLeftMode` / `sideRightMode`. `lib/onboarding.dart` — поля состояния `_sideLeftMode` / `_sideRightMode`, проброс в `WindowVisual`, в панели «БОКОВЫЕ ЧАСТИ» добавлен чип-переключатель ГЛУХОЕ / СТВОРКА. `pubspec.yaml` — 3.4.203+268 → 3.4.204+269

## 3.4.203+268 — фикс сборки: analyze 3 issues → 0 (дубли в window_visual.dart)
`lib/window_visual.dart` — убран лишний `_sidePart` из `_GostPainter` (`unused_element`), удалены дублирующие поля `sideLeftFrac` / `sideRightFrac` в `_BalconyPainter` (`duplicate_definition`). Прогон 52266975179 падал на `flutter analyze`. `pubspec.yaml` — 3.4.202+267 → 3.4.203+268

## 3.4.202+267 — смета боковых частей в замерном листе (хвост подэтапа 4.5)
`lib/measure_sheet.dart` — в `MeasureSheetView` добавлены поля `sideLeftW` / `sideRightW` / `sideH`, в вызов `buildEstimate` переданы `sideLeftW: widget.sideLeftW`, `sideRightW: widget.sideRightW`, `sideH: widget.sideH`. `lib/onboarding.dart` — в `MeasureSheetView` переданы `sideLeftW: _sideLeftOn ? _sideW(true) : 0`, `sideRightW: _sideRightOn ? _sideW(false) : 0`, `sideH: _sideH(true)`. Раньше лист не считал боковые части. `pubspec.yaml` — 3.4.201+266 → 3.4.202+267















