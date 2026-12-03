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

## 3.4.148+213 — жёсткое закрытие приложения при установке (exit(0))
`lib/update_checker.dart`: блок после `OpenFilex.open` — `SystemNavigator.pop()` → `exit(0)` (Android); убран неиспользуемый импорт `package:flutter/services.dart`
`pubspec.yaml`: 3.4.147+212 → 3.4.148+213

## 3.4.147+212 — приложение закрывается само при открытии установщика APK
`lib/update_checker.dart`: +импорт `package:flutter/services.dart`; после `OpenFilex.open(savePath)` — задержка 1 сек и `SystemNavigator.pop()` (Android) — старое приложение больше не висит в фоне
`pubspec.yaml`: 3.4.146+211 → 3.4.147+212

## 3.4.146+211 — репозиторий переведён в ПРИВАТНЫЙ + пересборка
`pubspec.yaml`: 3.4.145+210 → 3.4.146+211
`window_calc` — закрытый репозиторий (проверено). Открытых копий кода нет, токен `APK_UPLOAD_TOKEN` в коде отсутствует

## 3.4.145+210 — поднята версия для пересборки (проверка HTTP-загрузки APK на Vivo)
`pubspec.yaml`: 3.4.144+209 → 3.4.145+210

## 3.4.144+209 — поднята версия для пересборки (проверка HTTP-загрузки APK на Vivo)
`pubspec.yaml`: 3.4.143+208 → 3.4.144+209

## 3.4.143+208 — загрузка APK переведена с SSH на HTTP (curl → /api/upload_apk)
`main.ts` (digital-agency): +маршрут `POST /api/upload_apk` — проверка `Authorization: Bearer <APK_UPLOAD_TOKEN>`, `req.formData()`, запись `/root/apk/latest.apk` и `/root/apk/version.json`; токен в переменной окружения, в код не вписан
`.github/workflows/build.yml`: шаг «Upload to server (SCP)» (`appleboy/scp-action`) удалён → +шаг «Upload to server (HTTP)» (`curl -X POST` на `https://shtab-boss.duckdns.org:8443/api/upload_apk`, секрет `APK_UPLOAD_TOKEN`)
`pubspec.yaml`: 3.4.142+207 → 3.4.143+208

## 3.4.142+207 — поднята версия для пересборки (проверка автообновления с сервера)
`pubspec.yaml`: 3.4.141+206 → 3.4.142+207









