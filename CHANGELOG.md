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

## 3.4.130+195 — убрана «Панель замерщика»
`lib/main.dart`: `onFinish: _openHome` → `_leaveWizard` (pop обратно на заставку), `onBack: _backToSplash` → `_leaveWizard`
`lib/main.dart`: класс `HomeScreen` + `_HomeScreenState` + `_Reveal`/`_RevealState` → удалены
`lib/main.dart`: заставка → +`_toolsRow()` (кнопки АРХИВ/ПРАЙС), +`_openArchive()`, +`_openPrice()`
`pubspec.yaml`: 3.4.129+194 → 3.4.130+195

## 3.4.129+194 — «доступно обновление» при той же версии
`lib/update_checker.dart`: `_isNewer()` → сравнение только major.minor.patch, «+сборка» и «v» отброшены; +`_parse()`; версия не разобрана → обновление не показываем
`pubspec.yaml`: 3.4.128+193 → 3.4.129+194

## 3.4.128+193 — удалён мёртвый файл инструкции-заставки
`lib/intro_guide.dart`: файл → удалён (никто не импортировал: проверены все файлы lib)
`pubspec.yaml`: 3.4.127+192 → 3.4.128+193

## 3.4.127+192 — удалён мёртвый старый мастер
`lib/wizard_screen.dart`: файл → удалён (никто не импортировал: проверены все 22 файла lib)
`pubspec.yaml`: 3.4.126+191 → 3.4.127+192

## 3.4.126+191 — конец обучения больше не «выкидывает в другое приложение»
`lib/main.dart`: `ThemeMode.light` → `ThemeMode.dark`; `'theme_mode' ?? 'light'` → `'dark'`
`lib/main.dart`: «Создать замер» → `WizardStep1Screen` заменён на `_newMeasure()` → `OnboardingScreen`
`lib/main.dart`: `import 'wizard_screen.dart'` → удалён
`lib/main.dart`: меню → `Scaffold(backgroundColor: AppColors.navy900)`, карточки `cardTheme.color` → `Color(0xFF0F1B2D)`, тексты → белый/`0xFF9FB0C6`
`pubspec.yaml`: 3.4.125+190 → 3.4.126+191