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

## 3.4.204+269 — режим боковой части: глухое / створка (хвост подэтапа 4.4)
`lib/window_visual.dart` — `_sidePart(canvas, r, mode)`: при `mode != 0` рисуются диагонали открывания и ручка, подпись «СЭНДВИЧ · СТВОРКА»; вызовы передают `sideLeftMode` / `sideRightMode`. `lib/onboarding.dart` — поля состояния `_sideLeftMode` / `_sideRightMode`, проброс в `WindowVisual`, в панели «БОКОВЫЕ ЧАСТИ» добавлен чип-переключатель ГЛУХОЕ / СТВОРКА. `pubspec.yaml` — 3.4.203+268 → 3.4.204+269

## 3.4.203+268 — фикс сборки: analyze 3 issues → 0 (дубли в window_visual.dart)
`lib/window_visual.dart` — убран лишний `_sidePart` из `_GostPainter` (`unused_element`), удалены дублирующие поля `sideLeftFrac` / `sideRightFrac` в `_BalconyPainter` (`duplicate_definition`). Прогон 52266975179 падал на `flutter analyze`. `pubspec.yaml` — 3.4.202+267 → 3.4.203+268

## 3.4.202+267 — смета боковых частей в замерном листе (хвост подэтапа 4.5)
`lib/measure_sheet.dart` — в `MeasureSheetView` добавлены поля `sideLeftW` / `sideRightW` / `sideH`, в вызов `buildEstimate` переданы `sideLeftW: widget.sideLeftW`, `sideRightW: widget.sideRightW`, `sideH: widget.sideH`. `lib/onboarding.dart` — в `MeasureSheetView` переданы `sideLeftW: _sideLeftOn ? _sideW(true) : 0`, `sideRightW: _sideRightOn ? _sideW(false) : 0`, `sideH: _sideH(true)`. Раньше лист не считал боковые части. `pubspec.yaml` — 3.4.201+266 → 3.4.202+267

## 3.4.200+265 — боковые части на чертеже (подэтап 4.4)
`lib/window_visual.dart` — `WindowVisual` получил `sideLeftFrac` / `sideRightFrac`, `_BalconyGeo` — прямоугольники `sideLeft` / `sideRight`, `_balconyGeo()` сужает переднюю часть и ставит боковые в ряд по бокам, `_BalconyPainter` рисует их методом `_sidePart()` (рама + стекло «СЭНДВИЧ»). `lib/onboarding.dart` — доли `_sideLeftFrac` / `_sideRightFrac` (боковая / (передняя + левая + правая)) проброшены в `WindowVisual` (стр.1134), `_sideW` возвращает дефолт 1200 если размер не задан. `pubspec.yaml` — 3.4.199+264 → 3.4.200+265

## 3.4.199+264 — панель размеров боковых частей (подэтап 4.3)
`lib/onboarding.dart` — добавлен `_sidePanel()`: панель «БОКОВЫЕ ЧАСТИ» со счётчиком «N ШТ», для каждой включённой боковой два чипа — `ЛЕВАЯ · ШИРИНА 1200 ММ` (тап → `_askDim('ШИРИНА ЛЕВОЙ')`) и `ВЫСОТА 1500 ММ` (тап → `_askDim('ВЫСОТА ЛЕВОЙ')`), так же для правой; высота по умолчанию берётся от передней через `_sideH`. Панель вставлена в экран визуалки (стр.1091) после `_formInfo()`. `pubspec.yaml` — 3.4.198+263 → 3.4.199+264

## 3.4.198+263 — модель формы/парапета/боковых частей (подэтап 4.2)
`lib/onboarding.dart` — добавлены геттеры `_balconyForm` (ПРЯМАЯ / П-ОБРАЗНАЯ / Г-ОБРАЗНАЯ / ЭРКЕРНАЯ из дерева), `_onParapet` (НА ПАРАПЕТ / БЕЗ ПАРАПЕТА), `_hasRoof` (галочка «С КРЫШЕЙ»), `_sidePick` (сторона Г-образной), `_sideLeftOn` / `_sideRightOn` (П и ЭРКЕР — обе, Г — одна), `_sideW(left)` (ШИРИНА ЛЕВОЙ/ПРАВОЙ), `_sideH(left)` (ВЫСОТА ЛЕВОЙ/ПРАВОЙ, дефолт от передней) и плашка `_formInfo()` — `НА ПАРАПЕТ · П-ОБРАЗНАЯ · С КРЫШЕЙ · ЛЕВАЯ 1200×1400` + переключатель ЛЕВАЯ/ПРАВАЯ для Г-образной. Плашка вставлена в экран визуалки (стр.997). `pubspec.yaml` — 3.4.197+262 → 3.4.198+263










