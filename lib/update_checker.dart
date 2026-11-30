import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Результат проверки обновления (без показа диалога).
class UpdateResult {
  const UpdateResult({
    required this.currentVersion,
    this.latestVersion,
    this.hasUpdate = false,
    this.error,
  });

  final String currentVersion;
  final String? latestVersion;
  final bool hasUpdate;
  final String? error;
}

class UpdateChecker {
  static const String owner = 'alexey17001700-coder';
  static const String repo = 'window_calc';

  /// Тихая проверка: возвращает результат, ничего не показывает.
  static Future<UpdateResult> check() async {
    String current = '?';
    try {
      final info = await PackageInfo.fromPlatform();
      current = info.version;
    } catch (_) {}

    try {
      final url = Uri.parse(
          'https://api.github.com/repos/$owner/$repo/releases/latest');
      final resp = await http.get(url, headers: {
        'Accept': 'application/vnd.github+json',
      }).timeout(const Duration(seconds: 12));

      if (resp.statusCode != 200) {
        return UpdateResult(
            currentVersion: current, error: 'GitHub ${resp.statusCode}');
      }

      final match =
          RegExp(r'"tag_name"\s*:\s*"v?([^"]+)"').firstMatch(resp.body);
      if (match == null) {
        return UpdateResult(currentVersion: current, error: 'нет тега релиза');
      }

      final tag = match.group(1) ?? '';
      final latest = tag.split('+').first;
      return UpdateResult(
        currentVersion: current,
        latestVersion: latest,
        hasUpdate: _isNewer(latest, current),
      );
    } catch (_) {
      return UpdateResult(currentVersion: current, error: 'сеть недоступна');
    }
  }

  /// Ключ в shared_preferences: версия, для которой нажали «Позже».
  static const String _skipKey = 'update_skipped_version';

  /// Отложена ли эта версия: нажали «Позже» — второй раз не показываем.
  static Future<bool> isSkipped(String version) async {
    try {
      final p = await SharedPreferences.getInstance();
      return p.getString(_skipKey) == version;
    } catch (_) {
      return false;
    }
  }

  /// Запомнить отложенную версию — всплывёт только следующая.
  static Future<void> markSkipped(String version) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_skipKey, version);
    } catch (_) {}
  }

  /// Показать диалог обновления (публично, для заставки).
  static void showUpdate(BuildContext context, String newVersion) {
    _showUpdateDialog(context, newVersion);
  }

  /// Возвращает текст отчёта (для отладочного окна)
  static Future<String> getReport() async {
    final sb = StringBuffer();

    String currentVersion = '?';
    String buildNumber = '?';
    try {
      final info = await PackageInfo.fromPlatform();
      currentVersion = info.version;
      buildNumber = info.buildNumber;
      sb.writeln('Текущая версия: $currentVersion+$buildNumber');
    } catch (e) {
      sb.writeln('Ошибка PackageInfo: $e');
    }

    String? latestVersion;
    try {
      final url = Uri.parse(
          'https://api.github.com/repos/$owner/$repo/releases/latest');
      sb.writeln('Запрос: $url');
      final resp = await http.get(url, headers: {
        'Accept': 'application/vnd.github+json',
      });
      sb.writeln('HTTP статус: ${resp.statusCode}');
      if (resp.statusCode == 200) {
        final data = resp.body;
        final match = RegExp(r'"tag_name"\s*:\s*"v?([^"]+)"').firstMatch(data);
        if (match != null) {
          final tag = match.group(1) ?? '';
          latestVersion = tag.split('+').first;
          sb.writeln('Последняя на GitHub: $latestVersion');
        } else {
          sb.writeln('Не найден tag_name в ответе');
        }
      }
    } catch (e) {
      sb.writeln('Ошибка сети: $e');
    }

    if (latestVersion != null) {
      final isNewer = _isNewer(latestVersion, currentVersion);
      sb.writeln('');
      sb.writeln(isNewer
          ? '✅ ДОСТУПНО ОБНОВЛЕНИЕ до $latestVersion'
          : '✅ Обновление не требуется');
    }

    return sb.toString();
  }

  /// Сравнивает ТОЛЬКО номер версии (major.minor.patch).
  /// Номер сборки («+193») и префикс «v» отбрасываются: иначе
  /// int.tryParse("128+193") = null → 0, и «та же версия» считалась бы
  /// обновлением (своя версия выглядела как 3.4.0).
  /// Версию разобрать не удалось — обновление НЕ показываем.
  static bool _isNewer(String latest, String current) {
    final l = _parse(latest);
    final c = _parse(current);
    if (l == null || c == null) return false;
    for (var i = 0; i < 3; i++) {
      if (l[i] > c[i]) return true;
      if (l[i] < c[i]) return false;
    }
    return false;
  }

  /// "v3.4.128+193" → [3, 4, 128]. Не разобрали — null.
  static List<int>? _parse(String v) {
    final base = v.split('+').first.trim().replaceFirst(RegExp(r'^v'), '');
    if (base.isEmpty) return null;
    final out = <int>[];
    for (final p in base.split('.')) {
      final n = int.tryParse(p.trim());
      if (n == null) return null;
      out.add(n);
    }
    while (out.length < 3) {
      out.add(0);
    }
    return out;
  }

  /// Скачивает и открывает APK последнего релиза
  static Future<String> downloadAndInstall() async {
  try {
    // 1. Получаем точный URL из GitHub API
    final apiUrl = Uri.parse(
        'https://api.github.com/repos/$owner/$repo/releases/latest');
    final resp = await http.get(apiUrl, headers: {
      'Accept': 'application/vnd.github+json',
    });
    if (resp.statusCode != 200) {
      return 'GitHub API: ${resp.statusCode}';
    }

    final body = resp.body;
    final match = RegExp(
            r'"browser_download_url"\s*:\s*"([^"]+app-release\.apk)"')
        .firstMatch(body);
    if (match == null) {
      return 'APK не найден в Release';
    }
    final apkUrl = match.group(1)!;

    // 2. Сохраняем в постоянную папку приложения
    final dir = await getApplicationDocumentsDirectory();
    final savePath = '${dir.path}/update.apk';

    // 3. Скачиваем через http stream
    final client = http.Client();
    final request = http.Request('GET', Uri.parse(apkUrl));
    final streamed = await client.send(request);
    if (streamed.statusCode != 200) {
      return 'Ошибка скачивания: ${streamed.statusCode}';
    }
    final file = File(savePath);
    final sink = file.openWrite();
    await streamed.stream.pipe(sink);
    await sink.close();
    client.close();

    // 4. Проверка размера
    final size = await file.length();
    if (size < 1000000) {
      return 'Файл недокачался: ${size} байт';
    }

    // 5. Открываем установщик
    final result = await OpenFilex.open(savePath);
    if (result.type != ResultType.done) {
      return 'Открыть установщик не удалось: ${result.message}';
    }
    return 'Установщик открыт (${(size / 1024 / 1024).toStringAsFixed(1)} МБ)';
  } catch (e) {
    return 'Ошибка: $e';
  }
  }

  /// Проверка при запуске (совместимость): тихо проверяет и показывает диалог.
  static Future<void> checkOnStart(BuildContext context) async {
    await Future.delayed(const Duration(seconds: 2));
    if (!context.mounted) return;

    final res = await check();
    if (!context.mounted) return;
    if (res.hasUpdate && res.latestVersion != null) {
      final skipped = await isSkipped(res.latestVersion!);
      if (!context.mounted) return;
      if (skipped) return;
      _showUpdateDialog(context, res.latestVersion!);
    }
  }

  static void _showUpdateDialog(BuildContext context, String newVersion) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Доступно обновление'),
        content: Text('Версия $newVersion доступна.\nСкачать и установить?'),
        actions: [
          TextButton(
            onPressed: () {
              // «Позже» = отложено ДО этой версии: пока не выйдет
              // следующая — диалог больше не всплывёт.
              markSkipped(newVersion);
              Navigator.pop(context);
            },
            child: const Text('Позже'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final msg = await downloadAndInstall();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg)),
                );
              }
            },
            child: const Text('Обновить'),
          ),
        ],
      ),
    );
  }
}
