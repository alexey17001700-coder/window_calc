# 🗺 WINDOW_CALC_MAP — навигатор по коду

> **ШТАМП:** обновлено под версию **3.4.136+201**.
> Если версия в `pubspec.yaml` выше — карта устарела, перечитать код.
> **Бюджет карты: ≤ 300 строк.** Тяжёлое — в `WINDOW_CALC_SYMBOLS.md`.

---

## §1. КАК ПОЛЬЗОВАТЬСЯ (порядок чтения)

1. **§4 Обратный индекс** — говорю задачу → сразу файл + якорь. Первый вход.
2. **§3 Словарь RU→EN** — перевожу твои слова в имена кода.
3. **§6 Карта экранов** — «где эта кнопка/экран».
4. **§7 Модели данных** — что летит между файлами (защита от хвостов).
5. **§8 Карта импортов** — кто кого вызывает.
6. **§9 Карточки файлов** — детали (заполняются по этапам).
7. **§5 НЕ ТРОГАТЬ** — проверяю перед правкой.

**Якорь = уникальная строка кода** (не номер!). Номер — только подсказка «примерно там».
Перед правкой якорь проверяю `search_in_file` — строки сдвигаются после каждой правки.

---

## §2. ПОТОК ПРИЛОЖЕНИЯ

```
ЗАСТАВКА (SplashScreen, main.dart)
   │
   ├─ НАЧАТЬ РАБОТУ ──► МАСТЕР ЗАМЕРА (OnboardingScreen, onboarding.dart)
   │                        └─► ЗАМЕРНЫЙ ЛИСТ (MeasureSheetView, measure_sheet.dart)
   │                                ├─ РАЗМЕРЫ СЕТОК (MeasureSizesView, measure_sizes.dart)
   │                                ├─ ФОТО/ВИДЕО (MeasureMediaPanel, measure_media.dart)
   │                                ├─ СМЕТА/ЦЕНА (EstimateView, price_estimate.dart)
   │                                ├─ 3D-ПРОСМОТР (Viewer3D, viewer3d.dart)
   │                                └─ ОТПРАВКА (sheet_recipient.dart)
   │
   ├─ ИНСТРУКЦИЯ ──► авто-обучение (AutoDemo + GuideLayer)
   ├─ АРХИВ ──► HistoryView (measure_history.dart)
   ├─ ПРАЙС ──► PriceEditorScreen (price_editor.dart)
   └─ ОБНОВЛЕНИЕ ──► UpdateChecker (update_checker.dart)
```

Выход из мастера — **всегда на заставку** (`_leaveWizard`, main.dart:633).

---

## §3. СЛОВАРЬ RU → EN

| Ты говоришь | В коде | Файл |
|---|---|---|
| замер (лист) | `MeasureSheetView` | measure_sheet.dart |
| размер / размеры | `SizeSpec`, `MeasureSizesView` | measure_sizes.dart |
| сетка (изделие с размерами) | `SizeSpec`, `MeasureRecord.sizes` | measure_sizes.dart, measure_history.dart |
| створка | `_SashChip`, `_SashCountChip` | window_visual.dart, onboarding.dart |
| стеклопакет | `_GlassChip` | window_visual.dart |
| цена / смета | `Estimate`, `EstimateView` | price_estimate.dart |
| прайс | `PriceBook`, `PriceEditorScreen` | price_estimate.dart, price_editor.dart |
| настройки прайса | `PriceSettings` | price_settings.dart |
| клиент | `ClientEntry`, `ClientBook` | measure_history.dart |
| архив / история | `MeasureRecord`, `HistoryView` | measure_history.dart |
| фото / видео | `MeasurePhoto`, `MeasureMediaPanel` | measure_media.dart |
| экспорт листа | `SheetExport` | measure_media.dart |
| синхронизация | `MeasureSync` | measure_media.dart |
| номер заказа | `OrderNumber` | order_number.dart |
| дерево работ | `WorkNode`, `WorkTreeView` | work_tree.dart |
| визуал окна | `WindowVisual` | window_visual.dart |
| визуал листа | `SheetVisual` | sheet_visual.dart |
| 3D | `Viewer3D` | viewer3d.dart |
| тема / цвета | `AppColors`, `AppTheme`, `AppUi` | theme.dart |
| обновление | `UpdateChecker`, `UpdateResult` | update_checker.dart |
| вспышка экрана | `ScreenFlash` | screen_flash.dart |
| обучение / палец | `GuideLayer`, `AutoDemo` | guide_layer.dart, auto_demo.dart |
| адресат листа | `SheetRecipient` (замерщик/клиент/завод/монтажник) | sheet_recipient.dart |

---

## §4. ОБРАТНЫЙ ИНДЕКС: ЗАДАЧА → МЕСТО

| Задача | Файл | Якорь (строка кода) |
|---|---|---|
| Заставка / главный экран | main.dart | `class SplashScreen` |
| Кнопка «НАЧАТЬ РАБОТУ» | main.dart | `_openOnboarding(` |
| Кнопка «ИНСТРУКЦИЯ» | main.dart | `Widget _introButton()` |
| Кнопка «АРХИВ» | main.dart | `void _openArchive()` |
| Кнопка «ПРАЙС» | main.dart | `void _openPrice()` |
| Кнопка «ОБНОВЛЕНИЕ» | main.dart | `Widget _checkButton()` |
| Выход из мастера → заставка | main.dart | `void _leaveWizard()` |
| Тема (светлая/тёмная) | main.dart | `Future<void> toggleTheme()` |
| Мастер замера | onboarding.dart | `class OnboardingScreen` |
| Замерный лист | measure_sheet.dart | `class MeasureSheetView` |
| Размеры сеток | measure_sizes.dart | `class MeasureSizesView` |
| Смета / цены | price_estimate.dart | `class EstimateView` |
| Прайс-редактор | price_editor.dart | `class PriceEditorScreen` |
| Архив замеров | measure_history.dart | `class HistoryView` |
| Фото/видео замера | measure_media.dart | `class MeasureMediaPanel` |
| 3D-просмотр | viewer3d.dart | `class Viewer3D` |
| Визуал окна | window_visual.dart | `class WindowVisual` |
| Дерево работ | work_tree.dart | `class WorkTreeView` |
| Номер заказа | order_number.dart | `class OrderNumber` |
| Проверка обновлений | update_checker.dart | `class UpdateChecker` |
| Тема/цвета | theme.dart | `class AppColors` |
| Вспышка экрана | screen_flash.dart | `class ScreenFlash` |
| Обучение (палец) | guide_layer.dart | `class GuideLayer` |
| Авто-демо | auto_demo.dart | `class AutoDemo` |
| Визуал листа | sheet_visual.dart | `class SheetVisual` |
| Настройки прайса | price_settings.dart | `class PriceSettings` |
| Адресат листа (кому) | sheet_recipient.dart | `enum SheetRecipient` |

---

## §5. 🚫 НЕ ТРОГАТЬ БЕЗ ПРИКАЗА

| Объект | Почему |
|---|---|
| `main.dart` | 🔴 ядро, запуск, навигация — только по прямому приказу |
| `.github/workflows/build.yml` | сборка APK |
| `android/` | нативная обвязка |
| `pubspec.yaml` | зависимости (кроме `version`) |
| `backup/` | резервные копии |

**Правило:** `lib/` меняю только точечно, строго по задаче. Версию поднимаю в `pubspec.yaml`.
После правки — запись в `CHANGELOG.md` и в `WINDOW_CALC_RULES.md` §9.

---

## §6. КАРТА ЭКРАНОВ

| Экран | Класс | Файл | Открывается из |
|---|---|---|---|
| Заставка | `SplashScreen` | main.dart | home (старт) |
| Мастер замера | `OnboardingScreen` | onboarding.dart | main: `_openOnboarding` |
| Архив | `HistoryView` | measure_history.dart | main: `_openArchive` |
| Прайс | `PriceEditorScreen` | price_editor.dart | main: `_openPrice` |
| Замерный лист | `MeasureSheetView` | measure_sheet.dart | из мастера |
| Размеры | `MeasureSizesView` | measure_sizes.dart | из листа |
| Смета | `EstimateView` | price_estimate.dart | из листа |
| 3D | `Viewer3D` | viewer3d.dart | из листа |
| Дерево работ | `WorkTreeView` | work_tree.dart | из мастера |

Навигация — через `appNavigatorKey.currentState` (main.dart:19).

---

## §7. МОДЕЛИ ДАННЫХ (что летит между файлами)

| Модель | Файл | Поля | Формат |
|---|---|---|---|
| `MeasureRecord` | measure_history.dart:24 | id, createdAt, name, phone, addr, flat, floor, path[], multi[], sizes{}, glass, widthMm, heightMm, sashModes[], total | toJson/fromJson |
| `ClientEntry` | measure_history.dart:183 | name, phone, orders, last, sum | — |
| `ClientBook` | measure_history.dart:201 | `build(records)` → клиенты | — |
| `SizeSpec` | measure_sizes.dart:15 | label, hint, minMm, maxMm | const |
| `PriceBook` | price_estimate.dart:18 | константы цен (₽/м², ₽/м.п.) | const |
| `PriceBookData` | price_estimate.dart:83 | прайс адресата (18 полей) | toJson/fromJson |
| `EstimateLine` | price_estimate.dart:189 | title, qty, unit, price, `sum` | — |
| `Estimate` | price_estimate.dart:209 | widthMm, heightMm, lines[], `areaM2`, `total` | — |
| `WorkNode` | work_tree.dart:21 | icon, title, children[], mm | const-дерево |
| `MeasurePhoto` | measure_media.dart:24 | path, takenAt, label | toJson/fromJson |
| `PriceOwner` (enum) | price_settings.dart:18 | measurer, client, installer | — |
| `SheetRecipient` (enum) | sheet_recipient.dart | measurer, client, factory, installer + флаги блоков | — |
| `UpdateResult` | update_checker.dart:11 | currentVersion, latestVersion, hasUpdate, error | — |
| `OrderNumber` | order_number.dart:9 | `next()`, `current()`, `format()` | prefs |

**Ключевая связка:** `MeasureRecord.sizes` = `{пункт: {поле: мм}}` — из листа замера в историю и смету.

---

## §8. КАРТА ИМПОРТОВ (кто кого вызывает)

```
main.dart ──► theme, screen_flash, viewer3d, update_checker,
              onboarding, auto_demo, guide_layer, measure_history, price_editor
onboarding.dart ──► theme, screen_flash, measure_history, measure_sizes,
              measure_sheet, order_number, price_estimate, window_visual,
              work_tree, guide_layer
measure_sheet.dart ──► theme, screen_flash, measure_media, price_estimate,
              price_settings, sheet_recipient, sheet_visual, window_visual
measure_history.dart ──► price_estimate, theme, screen_flash
price_editor.dart ──► price_estimate, price_settings, theme
price_settings.dart ──► price_estimate
window_visual.dart ──► theme, work_tree
measure_sizes.dart ──► theme, screen_flash
measure_media.dart ──► theme, screen_flash
work_tree.dart ──► theme, screen_flash
price_estimate.dart ──► theme, screen_flash
screen_flash.dart ──► theme
guide_layer.dart ──► theme
viewer3d / sheet_visual / theme ──► только flutter
auto_demo / order_number ──► shared_preferences
update_checker ──► dio, http, open_filex, package_info_plus, path_provider, prefs
```

**Хвосты:** меняю `theme.dart` → задеваю ВСЕ. Меняю `work_tree.dart` → задеваю `window_visual` + `onboarding`.

---

## §9. КАРТОЧКИ ФАЙЛОВ

> Заполняются по этапам. Формат:
> `НАЗНАЧЕНИЕ · КЛАССЫ · КЛЮЧЕВЫЕ ФУНКЦИИ · ИСКАТЬ ЗДЕСЬ · ЯКОРЯ · ИМПОРТЫ`

### ✅ Заполнено
- **main.dart** — ⚙️ CORE · 🔴 · 933 стр.
  НАЗНАЧЕНИЕ: запуск, тема, заставка, навигация, меню.
  КЛАССЫ: `AlmasApp`, `_AlmasAppState`, `SplashScreen`, `_SplashScreenState`, `_Capability`.
  КЛЮЧЕВЫЕ: `main()`, `_loadTheme()`, `toggleTheme()`, `_openOnboarding()`, `_leaveWizard()`, `_openIntro()`, `_openArchive()`, `_openPrice()`, `_checkButton()`, `_toolsRow()`.
  ИСКАТЬ ЗДЕСЬ: кнопки заставки, роутинг, тема, диалог обновления.
  ЯКОРЯ: `class SplashScreen`, `void _openOnboarding(`, `void _leaveWizard()`, `Widget _toolsRow()`.
  ИМПОРТЫ: theme, screen_flash, viewer3d, update_checker, onboarding, auto_demo, guide_layer, measure_history, price_editor.

### ⏳ Заготовки (заполнить на этапе 3 и далее)
- onboarding.dart — 🧭 NAV · 2474 стр.
- work_tree.dart — 🧭 NAV · 1037 стр.
- measure_sheet.dart — 📐 MEASURE · 1520 стр.
- measure_sizes.dart — 📐 MEASURE · 762 стр.
- measure_media.dart — 📸 MEDIA · 795 стр.
- measure_history.dart — 💾 STORE · 804 стр.
- price_estimate.dart — 💰 PRICE · 797 стр.
- price_editor.dart — 💰 PRICE · 470 стр.
- price_settings.dart — 💰 PRICE · 67 стр.
- viewer3d.dart — 🧊 3D · 740 стр.
- window_visual.dart — 🎨 UI · 1988 стр.
- sheet_visual.dart — 🎨 UI · 480 стр.
- sheet_recipient.dart — 📤 SHARE · 80 стр.
- theme.dart — 🔧 UTIL · 358 стр.
- order_number.dart — 🔧 UTIL · 33 стр.
- update_checker.dart — ⚙️ CORE · 280 стр.
- screen_flash.dart — 🎨 UI · 196 стр.
- guide_layer.dart — 🎨 UI · 202 стр.
- auto_demo.dart — 🔧 UTIL · 24 стр.

---

## §10. КЛЮЧИ ХРАНЕНИЯ (SharedPreferences)

| Ключ | Где | Что |
|---|---|---|
| `theme_mode` | main.dart:44,58 | тема (dark/light/system) |
| `update_skipped_version` | update_checker.dart:68 | отложенная версия обновления |
| `window_calc_intro_seen` | auto_demo.dart:10 | флаг «обучение пройдено» |
| `window_calc_history` | measure_history.dart:135 | история замеров (≤300) |
| `window_calc_order_seq` | order_number.dart:10 | счётчик номеров заказов |
| `window_calc_price_measurer` | price_settings.dart:36 | прайс замерщика |
| `window_calc_price_client` | price_settings.dart:36 | прайс клиента |
| `window_calc_price_installer` | price_settings.dart:36 | прайс монтажника |
| `window_calc_photos_<key>` | measure_media.dart:66 | фото замера (≤12) |
| `window_calc_sync_url` | measure_media.dart:695 | адрес синхронизации |
| `window_calc_sync_token` | measure_media.dart:696 | токен синхронизации |
| `window_calc_sync_queue` | measure_media.dart:697 | очередь синхронизации |

---

## §11. ИСТОРИЯ КАРТЫ

| Дата/этап | Что сделано |
|---|---|
| Этап 1 | Скелет, поток, словарь, обратный индекс, карта экранов, карточка main.dart |
| Этап 2 | Модели данных, карта импортов, ключи хранилища, уточнены «сетка» и «адресат» |
