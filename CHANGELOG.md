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

## 3.4.184+249 — кнопка шага дерева: всегда «ДАЛЕЕ», без требования выбора
`lib/onboarding.dart` — стр.604 кнопка `ПОДТВЕРДИТЬ (N)` / `ДАЛЕЕ БЕЗ ВЫБОРА` → одна `ДАЛЕЕ` (кликабельна всегда, выбор комплектации не обязателен); убрана переменная `hasPick` (стр.584). `WINDOW_CALC_MAP.md` — счётчик `window_visual.dart` 1964 → 1986 стр. `pubspec.yaml` — 3.4.183+248 → 3.4.184+249

## 3.4.183+248 — чертёж по ГОСТу: пропорция из реальных размеров + авто-fit
`lib/window_visual.dart` — стр.252 холст `Size(c.maxWidth, c.maxWidth / 1.16)` → габарит изделия из `widthMm/heightMm` + авто-fit по обеим осям (лист = изделие + фикс. отступы 90/84). `lib/work_tree.dart` — убран пункт `ПРОСТО ОКНО`; `lib/measure_sizes.dart` — удалён ключ `ПРОСТО ОКНО` из `sizeSpecs`. `pubspec.yaml` — 3.4.182+247 → 3.4.183+248

## 3.4.182+247 — CI: рассинхрон версий на сервере (version.json 3.4.181 / latest.apk 3.4.180)
`.github/workflows/build.yml` — в шаг `Upload to server` добавлен `set -euo pipefail` (без него `curl | tee` возвращал код tee и падение загрузки не роняло сборку); добавлен `concurrency` (group `build-apk-${{ github.ref }}`, `cancel-in-progress: true`) против гонки прогонов; в `Prepare upload` — проверка свежесобранного APK (есть файл, размер ≥ 5 МБ) + вывод MD5; новый шаг `Verify server` — сверяет version.json и MD5 скачанного с сервера latest.apk с собранным; в `Upload` добавлены `--connect-timeout 30 --max-time 900`. `pubspec.yaml` — 3.4.181+246 → 3.4.182+247

## 3.4.181+246 — починена сборка: несуществующая иконка Icons.looks_9_rounded
`lib/work_tree.dart` — стр.71 `Icons.looks_9_rounded` → `Icons.filter_9_rounded`; `lib/measure_sizes.dart` — стр.626 `err!` → `err`; `lib/measure_sheet.dart` — удалён неиспользуемый геттер `_balconySized`; `pubspec.yaml` — 3.4.180+245 → 3.4.181+246. Сборка ✅ success, прогон 49155857976

## 3.4.180+245 — фурнитура: новый уровень КЛАСС (ДЕВЯТКА / ТРИНАШКА)
`lib/work_tree.dart` — новый const `hardwareClasses` (ДЕВЯТКА, ТРИНАШКА), дети — `houseTypes`; в `hardwareTypes` дети `houseTypes` → `hardwareClasses`. `pubspec.yaml` — 3.4.179+244 → 3.4.180+245

## 3.4.179+244 — фурнитура: новый уровень дерева между серией профиля и типом дома
`lib/work_tree.dart` — новый const `hardwareTypes` (FUTURUSS, SIEGENIA, ROTO, WINKHAUS, MACO), дети — `houseTypes`; во всех 10 списках серий `houseTypes` → `hardwareTypes`. `pubspec.yaml` — 3.4.178+243 → 3.4.179+244

## 3.4.178+243 — поднята версия приложения для перезапуска сборки
`pubspec.yaml` — 3.4.177+242 → 3.4.178+243 (код не менялся)

<!-- ЛИМИТ 5 записей: при добавлении 3.4.183+248 удалена запись 3.4.177+242 -->








