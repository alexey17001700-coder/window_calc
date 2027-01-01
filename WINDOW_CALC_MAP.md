# 🗺 WINDOW_CALC_MAP — навигатор по коду

> **ШТАМП:** обновлено под версию **3.4.206+271**.
> Если версия в `pubspec.yaml` выше — карта устарела, перечитать код.
> **Сверено по коду (3.4.206+271):** все 21 карточка — счётчики строк сверены через `get_file_info`.
> **Бюджет карты: ≤ 400 строк.** Тяжёлое — в карточках §9.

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
| Нащельник (тип/ширина/стороны, 50 ₽/м) | window_extras.dart | `ExtraKind.nash` / `kNashWidths` |
| Деление передней + соединители | onboarding.dart | `_winJointsNorm` / `_pickWinJoints` |
| Цена соединителей (кость 500 / планка 50) | price_estimate.dart | `jointBonePerM` / `jointPlankPerM` |
| Форма балкона/лоджии (П/Г/прямая/эркер) | work_tree.dart | `balconyForms` |
| Парапет (на/без) | work_tree.dart | `balconyBase` |
| Боковые части остекления | window_visual.dart | `_sidePart(` / `sideLeftFrac` |
| Режим боковой (глухое/створка) | onboarding.dart | `_sideLeftMode` |
| Части передней (3 по дефолту, до 6) | onboarding.dart | `_glazingParts()` / `kMaxWinParts` |
| Ремонт: изделие → работа → бренд → часть | work_tree.dart | `repairTargets` / `repairHardwareParts` |

---

## §5. 🚫 НЕ ТРОГАТЬ БЕЗ ПРИКАЗА

| Объект | Почему |
|---|---|
| `main.dart` | 🔴 ядро, запуск, навигация — только по прямому приказу |
| `.github/workflows/build.yml` | сборка APK |
| `android/` | нативная обвязка |
| `pubspec.yaml` | зависимости (кроме `version`) |
| `BUILD_ERROR.md` | лог упавшей сборки (пишет CI, при успехе удаляется) |
| `index.html` | старый веб-калькулятор (не часть Flutter-приложения) |
| `_TASKS.json` | очередь задач Штаба |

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
| `MeasureRecord` | measure_history.dart:24 | id, createdAt, name, phone, addr, flat, floor, path[], multi[], sizes{}, glass, widthMm, heightMm, sashModes[], total, extraMeta, glassCam, glassThk, sashIdx, sashManual, secW, hinges, doorHinges, doorMode, doorOnLeft, doorKind, winParts, winCellModes, winSecW, visSizes, orderNo, duplicateOf | toJson/fromJson |
| `ClientEntry` | measure_history.dart:291 | name, phone, orders, last, sum | — |
| `ClientBook` | measure_history.dart:201 | `build(records)` → клиенты | — |
| `SizeSpec` | measure_sizes.dart:15 | label, hint, minMm, maxMm | const |
| `PriceBook` | price_estimate.dart:18 | константы цен (₽/м², ₽/м.п.) | const |
| `PriceBookData` | price_estimate.dart:88 | прайс адресата (18 полей) | toJson/fromJson |
| `EstimateLine` | price_estimate.dart:206 | title, qty, unit, price, `sum` | — |
| `Estimate` | price_estimate.dart:226 | widthMm, heightMm, lines[], `areaM2`, `total` | — |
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
              window_extras, work_tree, guide_layer
measure_sheet.dart ──► theme, screen_flash, measure_media, price_estimate,
              price_settings, sheet_recipient, sheet_visual, window_visual
measure_history.dart ──► price_estimate, theme, screen_flash
price_editor.dart ──► price_estimate, price_settings, theme
price_settings.dart ──► price_estimate
window_visual.dart ──► theme, work_tree
window_extras.dart ──► theme
measure_sizes.dart ──► theme, screen_flash
measure_media.dart ──► theme, screen_flash
work_tree.dart ──► theme, screen_flash
price_estimate.dart ──► theme, screen_flash
screen_flash.dart ──► theme
guide_layer.dart ──► theme
viewer3d / sheet_visual / theme ──► только flutter
auto_demo / order_number ──► shared_preferences
update_checker ──► http, open_filex, package_info_plus, path_provider, prefs
```

**Хвосты:** меняю `theme.dart` → задеваю ВСЕ. Меняю `work_tree.dart` → задеваю `window_visual` + `onboarding`.

---

## §9. КАРТОЧКИ ФАЙЛОВ

> Заполняются по этапам. Формат:
> `НАЗНАЧЕНИЕ · КЛАССЫ · КЛЮЧЕВЫЕ ФУНКЦИИ · ИСКАТЬ ЗДЕСЬ · ЯКОРЯ · ИМПОРТЫ`

### ✅ Заполнено
- **main.dart** — ⚙️ CORE · 🔴 · 953 стр.
  НАЗНАЧЕНИЕ: запуск, тема, заставка, навигация, меню.
  КЛАССЫ: `AlmasApp`, `_AlmasAppState`, `SplashScreen`, `_SplashScreenState`, `_Capability`.
  КЛЮЧЕВЫЕ: `main()`, `_loadTheme()`, `toggleTheme()`, `_openOnboarding()`, `_leaveWizard()`, `_openIntro()`, `_openArchive()`, `_openPrice()`, `_checkButton()`, `_toolsRow()`.
  ИСКАТЬ ЗДЕСЬ: кнопки заставки, роутинг, тема, диалог обновления.
  ЯКОРЯ: `class SplashScreen`, `void _openOnboarding(`, `void _leaveWizard()`, `Widget _toolsRow()`.
  ИМПОРТЫ: theme, screen_flash, viewer3d, update_checker, onboarding, auto_demo, guide_layer, measure_history, price_editor.

- **onboarding.dart** — 🧭 NAV · 🟡 · 3123 стр.
  НАЗНАЧЕНИЕ: МАСТЕР ЗАМЕРА, 6 шагов: 0 клиент → 1 дерево → 2 размеры → 3 визуальный замер → 4 смета → 5 замерный лист.
  КЛАССЫ: `OnboardingScreen`, `_OnboardingScreenState`, `_PremiumField`, `_GoldButton`, `_GhostButton`, `_RoundButton`, `_ShinePainter`, `_PremiumBg`, `_BgPainter`, `_OptChip`, `_MirrorBtn`, `_SashCountChip`, `_SectionWidthRow`, `_StepBtn`, `_DimDialog`, `_HingeSheet`.
  КЛЮЧЕВЫЕ: `_step`, `_titles`, `_header()`, `_cardClient()`, `_treeStep()`, `_sizesStep()`, `_visualStep()`/`_visualStepOld()`, `_estimateStep()`, `_sheetStep()`, `_confirmTree()`, `_goBack()`, `_openHistory()`, `_glassUp()`/`_glassDown()`, `_bumpSection()`, `_sashControls()`, `_hingeBox()`, `_balconyControls()`, `_pickedBar()`, `_houseType` (тип дома → глубина подоконника), `_balconyForm`, `_formInfo()`, `_sidePanel()`, `_sideW()`/`_sideH()`, `_sideDrawMm()` (ширина боковой для чертежа ≤0.8 части передней), `_sideLeftMode`, `_glazingParts()`, `_bumpWinParts()`, `_winJointsNorm`, `_pickWinJoints()`.
  ИСКАТЬ ЗДЕСЬ: шаги мастера, ввод клиента (имя/тел/адрес), размеры, свайпы стеклопакета, створки, петли, балконный блок, переходы «ДАЛЕЕ»/«НАЗАД», тип дома (`_houseType`) → глубина подоконника.
  ЯКОРЯ: `class OnboardingScreen`, `int _step = 0;`, `Widget _cardClient()`, `Widget _treeStep()`, `Widget _sizesStep()`, `Widget _visualStepOld()`, `Widget _estimateStep()`, `Widget _sheetStep()`, `void _confirmTree()`, `void _goBack()`, `String get _houseType`.
  ИМПОРТЫ: theme, screen_flash, measure_history, measure_sizes, measure_sheet, order_number, price_estimate, window_visual, window_extras, work_tree, guide_layer.

- **work_tree.dart** — 🧭 NAV · 🟢 · 1108 стр.
  НАЗНАЧЕНИЕ: дерево видов работ (4 ветки: ЗАМЕР, МОНТАЖ, РЕМОНТ, РЕКЛАМАЦИИ) + марки/серии профиля + линейка фурнитуры.
  КЛАССЫ: `WorkNode`, `WorkTreeView`, `_WorkTreeViewState`, `_PressCard`, `_EdgePainter`.
  КЛЮЧЕВЫЕ: `_select()`, `_kids()`, `_level()`, `_columns()`, `_profileMm()`, `_autoScroll()`, `_runAuto()`, `_card()`, `_appear()`.
  ДАННЫЕ (const): `workTree`, `glassTypes`, `finishingTypes`, `houseTypes`, `hardwareClasses`, `hardwareTypes`, `brandNames`, `rehauSeries`, `vekaSeries`, `kbeSeries`, `salamanderSeries`, `novotexSeries`, `balconyBase` (парапет → форма), `balconyForms` (ПРЯМАЯ/П-ОБРАЗНАЯ/Г-ОБРАЗНАЯ/ЭРКЕРНАЯ), `repairTargets` (ОКНО/ДВЕРЬ), `repairHardwareParts` (обвязка/ножницы/петли/запоры), `repairHandles`, `repairGlass`.
  ИСКАТЬ ЗДЕСЬ: пункты дерева, марки профиля, серии, линейка фурнитуры (FUTURUSS/SIEGENIA/ROTO/WINKHAUS/MACO), класс фурнитуры (ДЕВЯТКА/ТРИНАШКА), фильтр ПРОФИЛЬ 60/70, мультивыбор комплектации.
  ЯКОРЯ: `class WorkNode`, `const List<WorkNode> finishingTypes`, `const List<WorkNode> hardwareClasses`, `const List<WorkNode> hardwareTypes`, `const List<String> brandNames`, `class WorkTreeView`, `void _select(`, `int _profileMm()`.
  ИМПОРТЫ: theme, screen_flash.

- **measure_sheet.dart** — 📐 MEASURE · 🟡 · 1708 стр.
  НАЗНАЧЕНИЕ: ЗАМЕРНЫЙ ЛИСТ — спецификация изделия, чертёж, фото, отправка (PDF / мессенджеры / сервер).
  КЛАССЫ: `MeasureSheetView`, `_MeasureSheetViewState`, `_SheetGold`, `_SheetGhost`.
  КЛЮЧЕВЫЕ: `_widthMm`/`_heightMm` (габариты), `_balcony`, `_winW`/`_doorW`, `_glassLine`, `_recipientSheet()`, `_recipientTile()`, `_head()`, `_orderChip()`, `_drawingBlock()`, `_block()`, `_sizesBlock()`, `_sizeItem()`, `_sheetButton()`, `_pdfRow()`, `_sendRow()`, `_snack()`.
  ИСКАТЬ ЗДЕСЬ: текст листа, строки спецификации, кнопки отправки, выбор адресата, фото, PDF.
  ЛОГИКА: размеры допов приходят из `_sizes` (дефолты подставляет `window_extras.dart`); мета-данные (цвет/RAL/класс/бухта) — из `extraMeta`. `_sizesLine()` склеивает размеры + мета; «РАЗМЕРЫ НЕ ЗАПОЛНЕНЫ» — только если размеров реально нет. В `buildEstimate` передаются `nashLenMm`, `joints`/`jointLenMm`, `sideLeftW`/`sideRightW`/`sideH` (иначе лист считал бы по фолбэку).
  ЯКОРЯ: `class MeasureSheetView`, `String get _glassLine`, `int get _widthMm`, `bool get _balcony`, `Widget _recipientSheet()`, `Widget _sendRow()`, `Widget _pdfRow()`.
  ИМПОРТЫ: theme, screen_flash, measure_media, price_estimate, price_settings, sheet_recipient, sheet_visual, window_visual.

- **price_estimate.dart** — 💰 PRICE · 🟢 · 931 стр.
  НАЗНАЧЕНИЕ: ПРАЙС + расчёт сметы (площадь м², погонные м.п., обработка).
  КЛАССЫ: `PriceBook`, `PriceBookData`, `EstimateLine`, `Estimate`, `EstimateView`, `_EsGold`, `_EsGhost`.
  КЛЮЧЕВЫЕ: `kCurrency`, `glassPerM2()`, `seriesMm()`, `Estimate.areaM2`/`total`, `_head()`, `_card()`, `_line()`.
  ИСКАТЬ ЗДЕСЬ: цены, надбавки (стеклопакет, профиль, марка), расчёт сметы, экран сметы.
  ЛОГИКА: ОТКОСЫ = (ширина+200) + 2×(высота+200) — верх + 2 бока, без низа. ПСУЛ/АБРИС — цена ТОЛЬКО за рулон: длина ÷ метраж бухты (`.ceil()`), бухта приходит параметрами `psuRollM` (6/7) и `abrisRollM` (21/24). АБРИС = ширина + 2×высота. ББ: отлив и подоконник считаются по 2 позиции (ОКНО / ДВЕРЬ) — площадь = Σ(длина × своя глубина), размеры приходят параметрами `ebbSizes` / `sillSizes`. НАЩЕЛЬНИК — `nashPerM = 50` ₽/м.п., длина `nashLenMm`. СОЕДИНИТЕЛИ — `jointPlankPerM = 50`, `jointBonePerM = 500` ₽/м, параметры `joints` (0/1/2) + `jointLenMm`. БОКОВЫЕ ЧАСТИ — `sideLeftW`/`sideRightW`/`sideH`, площадь × `windowPerM2For()`.
  ЯКОРЯ: `const String kCurrency`, `class PriceBook`, `class PriceBookData`, `class Estimate`, `class EstimateView`, `double glassPerM2(`, `int seriesMm(`.
  ИМПОРТЫ: theme, screen_flash.

- **window_extras.dart** — 🧩 EXTRAS · 🟢 · 1137 стр.
  НАЗНАЧЕНИЕ: БЛОК ДОПОВ под чертежом на визуалке — поля ввода по выбранным пунктам (отлив, подоконник, абрис, ПСУЛ, НАЩЕЛЬНИК). Для БАЛКОННОГО БЛОКА отлив и подоконник разведены на 2 позиции каждый (ОКНО / ДВЕРЬ), длина = ширина + 200, глубина своя у каждой позиции; простое окно — по 1 позиции (отлив 200, подоконник по типу дома). НАЩЕЛЬНИК: тип (мягкий пластик / металл), ширина 30–80 на каждую сторону (ВЕРХ/ЛЕВО/ПРАВО), длина общая = ширина + 2×высота.
  КЛАССЫ: `ExtrasBlock`, `_ExtrasBlockState`. Параметр `houseType` (из `onboarding.dart`) задаёт глубину подоконника.
  КЛЮЧЕВЫЕ: `extraKindOf()`, `_sync()` (дефолты), `_report()`/`_reportMeta()`/`_reportRollLen()`, `_touch()`, `_metaOf()`, `_abrisRolls()`/`_psulRolls()` (÷ бухта, `.ceil()`), `_sillDepthMm()` (КИРПИЧКА 550 / ПАНЕЛЬКА 350 / прочее 500).
  КОНСТАНТЫ: `kRalPopular` (20 RAL), `kBaseColors` (белый/коричневый/серый), `kAbrisRollMs` (21/24 м), `kPsulRollMs` (6/7 м), `kAbrisWidths` (100/150/200), `kNashWidths` (30–80), `kNashTypes` (мягкий пластик / металл), `kNashSides` (ВЕРХ/ЛЕВО/ПРАВО).
  ИСКАТЬ ЗДЕСЬ: поля допов под чертежом, цвет/RAL отлива, класс подоконника, бухты ПСУЛ/абрис, авто-рулоны, глубина подоконника от типа дома.
  ЯКОРЯ: `class ExtrasBlock`, `ExtraKind? extraKindOf(`, `void _report()`, `int _abrisRolls()`, `int _sillDepthMm()`, `Widget _partHeader(`, `Widget _lenDepthRow(`.
  ИМПОРТЫ: theme.

- **window_visual.dart** — 🎨 UI · 🟢 · 2185 стр.
  НАЗНАЧЕНИЕ: ЧЕРТЁЖ окна / балконного блока (CustomPainter) — створки, стеклопакеты, размеры, ГОСТ-обозначения.
  КЛАССЫ: `WindowVisual`, `_WindowVisualState`, `_SashChip`, `_GlassChip`, `_Geo`, `_GostPainter`, `_BalconyGeo`, `_BalconyPainter`.
  КЛЮЧЕВЫЕ: `_tap()`, `_glassPanel()`, `_sandwichPanel()`, `_openingMark()`, `_hardware()`, `_otkos()`, `_sill()`, `_drip()`, `_dimH()`/`_dimV()`, `_door()`, `_handle()`, `_plankStrip()`, `_windowCells()`, `_sidePart()` (боковая: глухое/створка), `noDoor` (остекление без двери), `sideLeftFrac`/`sideRightFrac`, `sideLeftMode`/`sideRightMode`.
  ИСКАТЬ ЗДЕСЬ: рисование окна, створки, стеклопакеты, размерные линии, откосы/подоконник/отлив, балконный блок, дверь.
  ЯКОРЯ: `class WindowVisual`, `class _GostPainter`, `class _BalconyPainter`, `void _openingMark(`, `void _dimH(`, `void _door(`.
  ИМПОРТЫ: theme, work_tree.

### ✅ Заполнено — служебные (8 файлов)
- **auto_demo.dart** — 🔧 UTIL · 🟢 · 24 стр.
  НАЗНАЧЕНИЕ: флаг «обучение пройдено» (`window_calc_intro_seen`).
  КЛЮЧЕВЫЕ: `AutoDemo.seen()`, `markSeen()`.
  ЯКОРЯ: `class AutoDemo`, `static Future<bool> seen()`. ИМПОРТЫ: shared_preferences.

- **order_number.dart** — 🔧 UTIL · 🟢 · 33 стр.
  НАЗНАЧЕНИЕ: номер заказа «ЗК-0001», счётчик в `window_calc_order_seq`.
  КЛЮЧЕВЫЕ: `OrderNumber.next()`, `current()`, `format()`, `prefix='ЗК'`.
  ЯКОРЯ: `class OrderNumber`, `static Future<String> next()`, `static String format(`. ИМПОРТЫ: shared_preferences.

- **price_settings.dart** — 💰 PRICE · 🟢 · 67 стр.
  НАЗНАЧЕНИЕ: прайс ПО АДРЕСАТУ (себе/клиент/монтажник); завод цен не видит.
  КЛАССЫ: `PriceOwner` (enum), `PriceOwnerInfo`, `PriceSettings`.
  КЛЮЧЕВЫЕ: `load()`, `save()`, `reset()`, `storeKey`. ЯКОРЯ: `enum PriceOwner`, `class PriceSettings`, `static Future<PriceBookData> load(`. ИМПОРТЫ: price_estimate, shared_preferences.

- **sheet_recipient.dart** — 📤 SHARE · 🟢 · 80 стр.
  НАЗНАЧЕНИЕ: кому адресован лист (замерщик/клиент/завод/монтажник) + флаги блоков PDF.
  КЛАССЫ: `SheetRecipient` (enum), `SheetRecipientInfo`.
  КЛЮЧЕВЫЕ: `label`, `sheetTitle`, `hint`, `showVisual/showSpec/showRows/showPhotos/showClient/showPrice/showOrder`. ЯКОРЯ: `enum SheetRecipient`, `bool get showPrice`. ИМПОРТЫ: нет.

- **screen_flash.dart** — 🎨 UI · 🟢 · 196 стр.
  НАЗНАЧЕНИЕ: золотая волна-вспышка от кнопки (глобальный ключ `appFlashKey`).
  КЛАССЫ: `ScreenFlash`, `ScreenFlashState`.
  КЛЮЧЕВЫЕ: `flashScreen()`, `flashOriginOf()`, `flashOriginOfKey()`, `fire()`, `_wave()`. ЯКОРЯ: `final GlobalKey<ScreenFlashState> appFlashKey`, `void flashScreen(`, `class ScreenFlash`. ИМПОРТЫ: theme, dart:math.

- **guide_layer.dart** — 🎨 UI · 🟢 · 202 стр.
  НАЗНАЧЕНИЕ: слой обучения — палец-курсор едет к кнопке + крупная подсказка; прозрачен для касаний.
  КЛАССЫ: `GuideLayer`, `_GuideLayerState`, `GuideHintAlign` (enum).
  КЛЮЧЕВЫЕ: `_finger()`, `_fingerBody()`, `_hint()`. ЯКОРЯ: `enum GuideHintAlign`, `class GuideLayer`, `Widget _hint()`. ИМПОРТЫ: theme.

- **update_checker.dart** — ⚙️ CORE · 🟡 · 311 стр.
  НАЗНАЧЕНИЕ: проверка/скачивание APK с GitHub Releases; «Позже» = `update_skipped_version`.
  КЛАССЫ: `UpdateResult`, `UpdateChecker`.
  КЛЮЧЕВЫЕ: `check()`, `isSkipped()`, `markSkipped()`, `showUpdate()`, `getReport()`, `_isNewer()`, `_parse()`, `downloadAndInstall()`, `checkOnStart()`. ЯКОРЯ: `class UpdateChecker`, `static Future<UpdateResult> check()`, `static Future<bool> isSkipped(`, `static Future<String> downloadAndInstall()`. ИМПОРТЫ: http, open_filex, package_info_plus, path_provider, shared_preferences.

- **theme.dart** — 🔧 UTIL · 🟢 · 358 стр.
  НАЗНАЧЕНИЕ: палитра + темы light/dark + общие UI-элементы. Импортируют 13 файлов — правка задевает почти всё.
  КЛАССЫ: `AppColors`, `AppTheme`, `AppUi`.
  КЛЮЧЕВЫЕ: `AppTheme.light()`, `dark()`, `AppUi.sectionTitle()`, `darkPanel()`, `label()`. ЦВЕТА: navy900..500, gold/goldLight/goldDark, bronze, paper, ink, success/danger/info. ЯКОРЯ: `class AppColors`, `class AppTheme`, `static ThemeData light()`, `class AppUi`. ИМПОРТЫ: — (лист).

### ✅ Заполнено — замеры, медиа, история (3 файла)
- **measure_sizes.dart** — 📐 MEASURE · 🟢 · 770 стр.
  НАЗНАЧЕНИЕ: экран ввода РАЗМЕРОВ — по одному окну на КАЖДЫЙ пункт комплектации; единица ММ/СМ выбирается ЯВНО (не угадывается).
  КЛАССЫ: `SizeSpec`, `MeasureSizesView`, `_MeasureSizesViewState`, `_SizeField`, `_SizeFieldState`, `_SizeGold`, `_SizeGoldState`, `_SizeGhost`, `_SizeGhostState`.
  КЛЮЧЕВЫЕ: `mmFrom()`, `parseToMm()`, `detectedUnit()`, `sizeError()`, `_toggleUnit()`, `_collect()`, `_next()`, `_back()`.
  ДАННЫЕ: `const Map<String,List<SizeSpec>> sizeSpecs` (С ОТЛИВОМ, С ПОДОКОННИКОМ, С ОТКОСАМИ, АБРИС, ПСУЛ, ОТМАЗКА, ОТМАЗКА С ДВУХ СТОРОН); `kUnitMm='ММ'`, `kUnitCm='СМ'`.
  ИСКАТЬ ЗДЕСЬ: поля размеров по пунктам, разбор ММ/СМ, проверка допуска (min/max), экран размеров.
  ЯКОРЯ: `class SizeSpec`, `const Map<String, List<SizeSpec>> sizeSpecs`, `int? mmFrom(`, `String? sizeError(`, `class MeasureSizesView`, `void _next()`, `void _collect(`.
  ИМПОРТЫ: theme, screen_flash.

- **measure_media.dart** — 📸 MEDIA · 🟢 · 795 стр.
  НАЗНАЧЕНИЕ: фото проёма + сборка A4-листа в HTML (печать→PDF) + отправка на сервер ОЧЕРЕДЬЮ (не теряет замер без сети).
  КЛАССЫ: `MeasurePhoto`, `PhotoStore`, `MeasureMediaPanel`, `_MeasureMediaPanelState`, `SheetExport`, `MeasureSync`.
  КЛЮЧЕВЫЕ: `PhotoStore.load/add/remove/clear/asBase64` (maxPhotos=12, ключ `window_calc_photos_`); `SheetExport.html/save/share/copyPath`; `MeasureSync.url/token/pending/enqueue/push/flush` (ключи `window_calc_sync_url/token/queue`).
  ИСКАТЬ ЗДЕСЬ: фото проёма, копирование снимков, HTML-лист, PDF, отправка на сервер, очередь синхронизации.
  ЯКОРЯ: `class MeasurePhoto`, `class PhotoStore`, `class MeasureMediaPanel`, `class SheetExport`, `class MeasureSync`, `static String html(`, `static Future<int> flush()`.
  ИМПОРТЫ: image_picker, path_provider, share_plus, shared_preferences, theme, screen_flash.

- **measure_history.dart** — 💾 STORE · 🟢 · 951 стр.
  НАЗНАЧЕНИЕ: история замеров + база клиентов (локально, ключ `window_calc_history`).
  КЛАССЫ: `MeasureRecord`, `MeasureHistory`, `ClientEntry`, `ClientBook`, `HistoryView`, `_HistoryViewState`.
  КЛЮЧЕВЫЕ: `MeasureHistory.load/add/remove/clear` (maxRecords=300); `ClientBook.build()`; `MeasureRecord.toJson/fromJson`, `clientLabel/sizeLabel/addressLabel/titleLabel/dateLabel`; `stamp()`.
  ДАННЫЕ: `MeasureRecord` — id, createdAt, name, phone, addr, flat, floor, path, multi, sizes (`{пункт:{поле:мм}}`), glass, widthMm, heightMm, sashModes, total, extraMeta, glassCam, glassThk, sashIdx, sashManual, secW, hinges, doorHinges, doorMode, doorOnLeft, doorKind, winParts, winCellModes, winSecW, visSizes, orderNo, duplicateOf.
  ИСКАТЬ ЗДЕСЬ: сохранение замера, список истории, база клиентов, поиск по адресу/имени.
  ЯКОРЯ: `class MeasureRecord`, `class MeasureHistory`, `class ClientBook`, `class HistoryView`, `static Future<List<MeasureRecord>> add(`, `static List<ClientEntry> build(`.
  ИМПОРТЫ: price_estimate, theme, screen_flash, shared_preferences.

### ✅ Заполнено — цены, 3D, визуал листа (3 файла)
- **price_editor.dart** — 💰 PRICE · 🟢 · 477 стр.
  НАЗНАЧЕНИЕ: экран НАСТРОЙКИ ПРАЙСА — 3 вкладки по адресатам (себе/клиент/монтажник); завод цен не видит.
  КЛАССЫ: `PriceEditorScreen`, `_Field`, `_Group`, `_PriceForm`, `_PriceFormState`.
  КЛЮЧЕВЫЕ: `_groupsFor()` (все поля прайса), `_fill()`, `_snack()`.
  ИСКАТЬ ЗДЕСЬ: ввод цен, разделы прайса (изделие ₽/м², стеклопакет, профиль, комплектация ₽/м.п., монтаж/доставка), сохранение прайса.
  ЯКОРЯ: `class PriceEditorScreen`, `List<_Group> _groupsFor()`, `class _PriceForm`, `void _fill(`.
  ИМПОРТЫ: price_estimate, price_settings, theme.

- **viewer3d.dart** — 🧊 3D · 🟢 · 829 стр.
  НАЗНАЧЕНИЕ: программный 3D-рендерер окна (без WebView/WebGL) — чистая математика + CustomPainter, офлайн.
  КЛАССЫ: `_V3` (вектор), `_Prim`, `_Place`, `_Draw`, `_ScenePainter` (CustomPainter), `Viewer3D`, `_Viewer3DState`.
  КЛЮЧЕВЫЕ: `_box()`, `_prism()`, `_cone()`, `_buildWindow()`, `_scalePrims()`, `_buildTools()`, `_rotX/_rotY/_rotZ`.
  ИСКАТЬ ЗДЕСЬ: 3D-сцена, окно из ПВХ, стеклопакеты, ручка/петли, инструменты на орбитах, сортировка по глубине.
  ЯКОРЯ: `class _V3`, `class _ScenePainter`, `class Viewer3D`, `void _buildWindow(`, `void _buildTools(`.
  ИМПОРТЫ: dart:math, flutter/material.

- **sheet_visual.dart** — 🎨 UI · 🟢 · 483 стр.
  НАЗНАЧЕНИЕ: ЧЕРТЁЖ изделия в SVG для A4-листа (PDF) — ГОСТ-стиль, вектор (линии тонкие на любом масштабе).
  КЛАССЫ: `SheetVisual` (все методы `static`).
  КЛЮЧЕВЫЕ: `svg()`, `balconySvg()`, `_norm()`, `_glassRect()`, `_sandwichRect()`, `_corner()`, `_chip()`, `_chipRight()`, `_dimH()/_dimV()`, `_extV()/_extH()`, `_arrow()/_arrowV()`.
  ИСКАТЬ ЗДЕСЬ: SVG-чертёж, стена/проём/рама, створки Г/П/ПО/О, размерные линии, балконный блок.
  ЯКОРЯ: `class SheetVisual`, `static String svg(`, `static String balconySvg(`, `static void _dimH(`.
  ИМПОРТЫ: dart:math.

### ⏳ Заготовки (заполнить по мере надобности)
— (все 21 файл lib/ задокументирован)

---

## §10. КЛЮЧИ ХРАНЕНИЯ (SharedPreferences)

| Ключ | Где | Что |
|---|---|---|
| `theme_mode` | main.dart:44,58 | тема (dark/light/system) |
| `update_skipped_version` | update_checker.dart:84 | отложенная версия обновления |
| `window_calc_intro_seen` | auto_demo.dart:10 | флаг «обучение пройдено» |
| `window_calc_history` | measure_history.dart:243 | история замеров (≤300) |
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
| Этап 1–2 | Скелет, поток, словарь, обратный индекс, карта экранов, карточка main.dart; модели данных, карта импортов, ключи хранилища, уточнены «сетка» и «адресат» |
| Этап 3 | Карточки 5 главных файлов: onboarding, work_tree, measure_sheet, price_estimate, window_visual |
| Этап 4 | Карточки 8 служебных: auto_demo, order_number, price_settings, sheet_recipient, screen_flash, guide_layer, update_checker, theme |
| Этап 5 | Карточки 6 замер/медиа/цена/3D: measure_sizes, measure_media, measure_history, price_editor, viewer3d, sheet_visual — **все 21 файл lib/ задокументирован** |
| Этап 6 | Сверка с кодом 3.4.182+247: штамп версии, measure_sheet 1554→1550, снята ссылка на несуществующий `WINDOW_CALC_SYMBOLS.md`, «20 файлов»→«21 файл», в §5 добавлены `index.html` и `_TASKS.json` |
| Этап 7 | Сверка с кодом 3.4.206+271: штамп версии, счётчики (onboarding 3102, price_estimate 931, window_extras 1137, window_visual 2172, measure_sheet 1672), §8 (onboarding +window_extras, window_extras без measure_sizes, update_checker без dio), §5 (убрана несуществующая папка, добавлен `BUILD_ERROR.md`), §4/§9 — нащельник, соединители, форма/парапет, боковые части, `noDoor`, ремонт |
