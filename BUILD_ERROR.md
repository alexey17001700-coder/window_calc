# Ошибка сборки window_calc

Прогон: 47199094691
Дата: 2026-12-03 20:44 UTC

```

  ╔════════════════════════════════════════════════════════════════════════════╗
  ║                 Welcome to Flutter! - https://flutter.dev                  ║
  ║                                                                            ║
  ║ The Flutter tool uses Google Analytics to anonymously report feature usage ║
  ║ statistics and basic crash reports. This data is used to help improve      ║
  ║ Flutter tools over time.                                                   ║
  ║                                                                            ║
  ║ Flutter tool analytics are not sent on the very first run. To disable      ║
  ║ reporting, type 'flutter config --no-analytics'. To display the current    ║
  ║ setting, type 'flutter config'. If you opt out of analytics, an opt-out    ║
  ║ event will be sent, and then no further information will be sent by the    ║
  ║ Flutter tool.                                                              ║
  ║                                                                            ║
  ║ By downloading the Flutter SDK, you agree to the Google Terms of Service.  ║
  ║ The Google Privacy Policy describes how data is handled in this service.   ║
  ║                                                                            ║
  ║ Moreover, Flutter includes the Dart SDK, which may send usage metrics and  ║
  ║ crash reports to Google.                                                   ║
  ║                                                                            ║
  ║ Read about data we send with crash reports:                                ║
  ║ https://flutter.dev/to/crash-reporting                                     ║
  ║                                                                            ║
  ║ See Google's privacy policy:                                               ║
  ║ https://policies.google.com/privacy                                        ║
  ║                                                                            ║
  ║ To disable animations in this tool, use                                    ║
  ║ 'flutter config --no-cli-animations'.                                      ║
  ╚════════════════════════════════════════════════════════════════════════════╝

Resolving dependencies...
The current Dart SDK version is 3.5.0.

Because package_info_plus ^5.0.1 depends on web >=0.3.0 <0.5.0 and speech_to_text >=7.0.0-beta.2 <7.5.0-beta.1 depends on web ^1.0.0, package_info_plus ^5.0.1 is incompatible with speech_to_text >=7.0.0-beta.2 <7.5.0-beta.1.
And because speech_to_text >=7.5.0-beta.1 requires SDK version >=3.12.0 <4.0.0, package_info_plus ^5.0.1 is incompatible with speech_to_text >=7.0.0-beta.2.
So, because window_calc depends on both package_info_plus 5.0.1 and speech_to_text ^7.0.0, version solving failed.


You can try one of the following suggestions to make the pubspec resolve:
* Try upgrading your constraint on package_info_plus: flutter pub add package_info_plus:^9.0.1
* Consider downgrading your constraint on speech_to_text: flutter pub add speech_to_text:^6.6.2
```
