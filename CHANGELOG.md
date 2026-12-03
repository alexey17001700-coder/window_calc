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

## 3.4.143+208 — загрузка APK переведена с SSH на HTTP (curl → /api/upload_apk)
`main.ts` (digital-agency): +маршрут `POST /api/upload_apk` — проверка `Authorization: Bearer <APK_UPLOAD_TOKEN>`, `req.formData()`, запись `/root/apk/latest.apk` и `/root/apk/version.json`; токен в переменной окружения, в код не вписан
`.github/workflows/build.yml`: шаг «Upload to server (SCP)» (`appleboy/scp-action`) удалён → +шаг «Upload to server (HTTP)» (`curl -X POST` на `https://shtab-boss.duckdns.org:8443/api/upload_apk`, секрет `APK_UPLOAD_TOKEN`)
`pubspec.yaml`: 3.4.142+207 → 3.4.143+208

## 3.4.142+207 — поднята версия для пересборки (проверка автообновления с сервера)
`pubspec.yaml`: 3.4.141+206 → 3.4.142+207

## 3.4.141+206 — автообновление переведено на наш сервер (Vivo · Caddy)
`lib/update_checker.dart`: перезаписан — GitHub API `api.github.com/repos/.../releases/latest` → `https://shtab-boss.duckdns.org:8443/apk/version.json`
`lib/update_checker.dart`: `UpdateResult` → +поле `apkUrl`; `check()` разбирает JSON `{"version","url"}` (было: regex по `tag_name`)
`lib/update_checker.dart`: `downloadAndInstall()` → качает по `url` из version.json, запасной `.../apk/latest.apk` (было: `browser_download_url` из Release)
`lib/update_checker.dart`: `getReport()` → отчёт по нашему серверу; +константы `baseUrl` / `versionUrl` / `defaultApkUrl`
`.github/workflows/build.yml`: шаги «Remove old release/tag» и «Create Release» (`softprops/action-gh-release`) удалены → +«Prepare upload (APK + version.json)» и «Upload to server (SCP)» (`appleboy/scp-action` → `/root/apk`)
`pubspec.yaml`: 3.4.140+205 → 3.4.141+206

## 3.4.140+205 — размеры больше не выходят за лист визуализации
`lib/window_visual.dart`: `_geo()` → wall ширина `s.width - 62` → `s.width - 90`, высота `s.height - 70` → `s.height - 84` (правый размер стоял на `wall.right + 17` = `s.width - 1`, засечки ±4 и подпись уходили за край)
`lib/window_visual.dart`: `_balconyGeo()` → те же поля (правый размер двери/окна и нижние размеры уходили за лист)
`pubspec.yaml`: 3.4.139+204 → 3.4.140+205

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





