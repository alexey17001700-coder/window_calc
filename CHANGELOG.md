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

## 3.4.124+189 — обучение: палец жмёт кнопки точно + крупные подсказки
`lib/guide_layer.dart`: (файла не было) → новый: `GuideLayer` (палец едет к координате кнопки, сжимается + волна; крупная подсказка сверху/снизу)
`lib/onboarding.dart`: `_runAuto()` → палец по `_nextKey` + подсказка на каждом шаге; `_GoldButton` → +`super.key`; `build()` → +`GuideLayer` при `auto`
`lib/main.dart`: `_openIntro()` → палец жмёт «НАЧАТЬ РАБОТУ» на заставке, затем `_openOnboardingAuto()`
`pubspec.yaml`: 3.4.123+188 → 3.4.124+189

## 3.4.123+188 — обучение: реальный мастер проходит сам (авто-режим)
`lib/work_tree.dart`: `WorkTreeView` → +`autoPath`/`autoMulti`, `_runAuto()` (дерево само раскрывает путь и ставит галочки)
`lib/onboarding.dart`: `OnboardingScreen` → +`auto`, `_runAuto()` (заглушки клиента → дерево → чертёж → смета → лист → меню); `_treeStep()` → `autoPath: [0,1,1,0,0,0]`, `autoMulti: [1,2,3]`
`lib/main.dart`: `AutoDemoScreen` → `OnboardingScreen(auto: true)` в `_openIntro()`
`pubspec.yaml`: 3.4.122+187 → 3.4.123+188

## 3.4.122+187 — авто-демо: скрипт сам проходит приложение до замерного листа
`lib/auto_demo.dart`: (файла не было) → новый: `AutoDemo` (флаг `window_calc_intro_seen`) + `AutoDemoScreen` (8 кадров, палец жмёт кнопки, дерево едет, финал — балконный блок 2000×2100 + список допов)
`lib/main.dart`: `import 'intro_guide.dart'` → `import 'auto_demo.dart'`; `IntroGuide.seen()` → `AutoDemo.seen()`; `IntroGuideScreen` → `AutoDemoScreen`
`pubspec.yaml`: 3.4.121+186 → 3.4.122+187

## 3.4.121+186 — инструкция: палец жмёт реальные кнопки, чертёж настоящий
`lib/intro_guide.dart`: свой `_WindowPainter` → `WindowVisual` из приложения; палец по `GlobalKey` реальных кнопок (`_spot`, `_tapKeys`); стандарт — БАЛКОННЫЙ БЛОК; финал — замерный лист со списком допов
`pubspec.yaml`: 3.4.120+185 → 3.4.121+186

## 3.4.120+185 — сборка: добавлен `dart:ui`, ошибка `ui.Gradient` закрыта
`lib/intro_guide.dart`: (нет импорта) → `import 'dart:ui' as ui;` (строка 3)
`pubspec.yaml`: 3.4.119+184 → 3.4.120+185
