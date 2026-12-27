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

## 3.4.197+262 — дерево: БАЛКОН/ЛОДЖИЯ → парапет → форма (П/Г/прямая/эркер) + галочка «С КРЫШЕЙ»
`lib/work_tree.dart` — добавлены `balconyForms` (ПРЯМАЯ / П-ОБРАЗНАЯ / Г-ОБРАЗНАЯ / ЭРКЕРНАЯ → `profileTypes`) и `balconyBase` (НА ПАРАПЕТ → НА НОВЫЙ / НА СТАРЫЙ / УКРЕПИТЬ ПАРАПЕТ; БЕЗ ПАРАПЕТА → сразу форма); `workTree` — БАЛКОН и ЛОДЖИЯ переведены с `balconyKinds`/`loggiaKinds` на `balconyBase`, старые списки удалены. Крыша — галочка `'С КРЫШЕЙ'` в `finishingTypes` (стр.54). `pubspec.yaml` — 3.4.196+261 → 3.4.197+262

## 3.4.196+261 — замерный лист: соединители считаются (хвост задачи 3)
`lib/measure_sheet.dart` — в `MeasureSheetView` добавлены поля `joints` (List<int>: 0 нет / 1 Н-планка / 2 кость) и `jointLenMm`; в вызов `buildEstimate` (стр.1370) переданы `joints: widget.joints`, `jointLenMm: widget.jointLenMm`. `lib/onboarding.dart` — в `MeasureSheetView` переданы `joints: _winJointsNorm`, `jointLenMm: _mmOf('ВЫСОТА ОКНА')`. Раньше лист не считал соединители (кость 500 ₽/м, Н-образный 50 ₽/м). `pubspec.yaml` — 3.4.195+260 → 3.4.196+261

## 3.4.195+260 — PDF-лист: окно ББ до 6 частей (хвост sheet_visual)
`lib/sheet_visual.dart` — добавлена `_maxParts = 6`; стр.259 `winParts.clamp(1, 2)` → `clamp(1, _maxParts)` (на печатном A4-чертеже окно ББ показывало максимум 2 части, хотя на экране до 6). `pubspec.yaml` — 3.4.194+259 → 3.4.195+260

## 3.4.194+259 — окно ББ: до 6 частей + кнопки «− ЧАСТЬ / + ЧАСТЬ»
`lib/window_visual.dart` — добавлена `kMaxWinParts = 6`; `clamp(1, 2)` → `clamp(1, kMaxWinParts)` в `_winCellHit` и `_windowCells`. `lib/measure_sheet.dart` — `_winParts` геттер: `clamp(1, 2)` → `clamp(1, kMaxWinParts)`. `lib/onboarding.dart` — `onWinCellTap`, `_winSecWidthsNorm`, `_bumpWinSection` переведены на `kMaxWinParts`; добавлен `_bumpWinParts(dir)` (1…6, новая часть — глухарь, ширины поровну); в панели «ОКОННАЯ ЧАСТЬ» добавлены кнопки «− ЧАСТЬ / + ЧАСТЬ» и счётчик «ЧАСТЕЙ: N». `pubspec.yaml` — 3.4.193+258 → 3.4.194+259

## 3.4.193+258 — замерный лист: нащельник считается по введённой длине (хвост)
`lib/measure_sheet.dart` — стр.1348 вызов `buildEstimate` не передавал `nashLenMm` → нащельник в листе считался по фолбэку `(w + 2h)`, а не по введённой длине (в смете мастера `onboarding.dart` передавал). Добавлено `nashLenMm: widget.sizes['НАЩЕЛЬНИК']?['ДЛИНА'] ?? 0`. `pubspec.yaml` — 3.4.192+257 → 3.4.193+258

## 3.4.192+257 — сервер: починена загрузка APK (Caddy раздаёт /apk/*, токен читается)
`start.sh` — стр.79 запуск Deno без `--env-file=.env` → добавлен `--env-file=.env` (как в эталонном `start_all.sh`). Сервер (вне репо): Caddyfile получил блок `handle_path /apk/*` (root /root/apk, file_server); в `/root/.env` убран дубль `APK_UPLOAD_TOKEN`. `pubspec.yaml` — 3.4.191+256 → 3.4.192+257

<!-- ЛИМИТ 5 записей: при добавлении 3.4.196+261 удалена запись 3.4.191+256 -->








