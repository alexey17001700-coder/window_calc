# Ошибка сборки window_calc

Прогон: 47258647153
Дата: 2026-12-04 03:33 UTC

```

Running Gradle task 'assembleRelease'...                        
Your project is configured with Android NDK 23.1.7779620, but the following plugin(s) depend on a different Android NDK version:
- flutter_exit_app requires Android NDK 27.0.12077973
- flutter_plugin_android_lifecycle requires Android NDK 27.0.12077973
- image_picker_android requires Android NDK 27.0.12077973
- open_filex requires Android NDK 27.0.12077973
- package_info_plus requires Android NDK 27.0.12077973
- path_provider_android requires Android NDK 27.0.12077973
- share_plus requires Android NDK 27.0.12077973
- shared_preferences_android requires Android NDK 27.0.12077973
- speech_to_text requires Android NDK 27.0.12077973
Fix this issue by using the highest Android NDK version (they are backward compatible).
Add the following to /home/runner/work/window_calc/window_calc/android/app/build.gradle:

    android {
        ndkVersion = "27.0.12077973"
        ...
    }


FAILURE: Build completed with 2 failures.

1: Task failed with an exception.
-----------
* Where:
Build file '/home/runner/.pub-cache/hosted/pub.dev/speech_to_text-7.4.0/android/build.gradle' line: 17

* What went wrong:
A problem occurred evaluating project ':speech_to_text'.
> Parameter specified as non-null is null: method com.android.build.gradle.LibraryExtension.setNdkVersion, parameter <set-?>

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.
==============================================================================

2: Task failed with an exception.
-----------
* Where:
Build file '/home/runner/.pub-cache/hosted/pub.dev/speech_to_text-7.4.0/android/build.gradle' line: 17

* What went wrong:
A problem occurred evaluating project ':speech_to_text'.
> Parameter specified as non-null is null: method com.android.build.gradle.LibraryExtension.setNdkVersion, parameter <set-?>

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.
==============================================================================

BUILD FAILED in 2m 54s
Running Gradle task 'assembleRelease'...                          175.2s
Gradle task assembleRelease failed with exit code 1

Running Gradle task 'assembleRelease'...                        
Your project is configured with Android NDK 23.1.7779620, but the following plugin(s) depend on a different Android NDK version:
- flutter_exit_app requires Android NDK 27.0.12077973
- flutter_plugin_android_lifecycle requires Android NDK 27.0.12077973
- image_picker_android requires Android NDK 27.0.12077973
- open_filex requires Android NDK 27.0.12077973
- package_info_plus requires Android NDK 27.0.12077973
- path_provider_android requires Android NDK 27.0.12077973
- share_plus requires Android NDK 27.0.12077973
- shared_preferences_android requires Android NDK 27.0.12077973
- speech_to_text requires Android NDK 27.0.12077973
Fix this issue by using the highest Android NDK version (they are backward compatible).
Add the following to /home/runner/work/window_calc/window_calc/android/app/build.gradle:

    android {
        ndkVersion = "27.0.12077973"
        ...
    }


FAILURE: Build completed with 2 failures.

1: Task failed with an exception.
-----------
* Where:
Build file '/home/runner/.pub-cache/hosted/pub.dev/speech_to_text-7.4.0/android/build.gradle' line: 17

* What went wrong:
A problem occurred evaluating project ':speech_to_text'.
> Parameter specified as non-null is null: method com.android.build.gradle.LibraryExtension.setNdkVersion, parameter <set-?>

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.
==============================================================================

2: Task failed with an exception.
-----------
* Where:
Build file '/home/runner/.pub-cache/hosted/pub.dev/speech_to_text-7.4.0/android/build.gradle' line: 17

* What went wrong:
A problem occurred evaluating project ':speech_to_text'.
> Parameter specified as non-null is null: method com.android.build.gradle.LibraryExtension.setNdkVersion, parameter <set-?>

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.
==============================================================================

BUILD FAILED in 2m 35s
Running Gradle task 'assembleRelease'...                          155.8s
Gradle task assembleRelease failed with exit code 1

Running Gradle task 'assembleRelease'...                        
Your project is configured with Android NDK 23.1.7779620, but the following plugin(s) depend on a different Android NDK version:
- flutter_exit_app requires Android NDK 27.0.12077973
- flutter_plugin_android_lifecycle requires Android NDK 27.0.12077973
- image_picker_android requires Android NDK 27.0.12077973
- open_filex requires Android NDK 27.0.12077973
- package_info_plus requires Android NDK 27.0.12077973
- path_provider_android requires Android NDK 27.0.12077973
- share_plus requires Android NDK 27.0.12077973
- shared_preferences_android requires Android NDK 27.0.12077973
- speech_to_text requires Android NDK 27.0.12077973
Fix this issue by using the highest Android NDK version (they are backward compatible).
Add the following to /home/runner/work/window_calc/window_calc/android/app/build.gradle:

    android {
        ndkVersion = "27.0.12077973"
        ...
    }


FAILURE: Build completed with 2 failures.

1: Task failed with an exception.
-----------
* Where:
Build file '/home/runner/.pub-cache/hosted/pub.dev/speech_to_text-7.4.0/android/build.gradle' line: 17

* What went wrong:
A problem occurred evaluating project ':speech_to_text'.
> Parameter specified as non-null is null: method com.android.build.gradle.LibraryExtension.setNdkVersion, parameter <set-?>

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.
==============================================================================

2: Task failed with an exception.
-----------
* Where:
Build file '/home/runner/.pub-cache/hosted/pub.dev/speech_to_text-7.4.0/android/build.gradle' line: 17

* What went wrong:
A problem occurred evaluating project ':speech_to_text'.
> Parameter specified as non-null is null: method com.android.build.gradle.LibraryExtension.setNdkVersion, parameter <set-?>

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.
==============================================================================

BUILD FAILED in 2m 31s
Running Gradle task 'assembleRelease'...                          152.5s
Gradle task assembleRelease failed with exit code 1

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
Downloading packages...
+ async 2.13.1
+ characters 1.3.0 (1.4.1 available)
+ clock 1.1.3
+ collection 1.18.0 (1.19.1 available)
+ cross_file 0.3.4+2 (0.4.0 available)
+ crypto 3.0.8
+ dio 5.4.0 (5.11.1 available)
+ ffi 2.1.3 (2.2.0 available)
+ file 7.0.1
+ file_selector_linux 0.9.3+2 (0.9.4+1 available)
+ file_selector_macos 0.9.4+2 (0.9.5+2 available)
+ file_selector_platform_interface 2.6.2 (2.7.0 available)
+ file_selector_windows 0.9.3+4 (0.9.3+6 available)
+ fixnum 1.1.1
+ flutter 0.0.0 from sdk flutter
+ flutter_exit_app 2.1.2
+ flutter_plugin_android_lifecycle 2.0.26 (2.0.35 available)
+ flutter_web_plugins 0.0.0 from sdk flutter
+ http 1.1.0 (1.6.0 available)
+ http_parser 4.0.2 (4.1.2 available)
+ image_picker 1.0.7 (1.2.4 available)
+ image_picker_android 0.8.12+21 (0.8.13+25 available)
+ image_picker_for_web 3.0.6 (3.1.1 available)
+ image_picker_ios 0.8.12+2 (0.8.13+16 available)
+ image_picker_linux 0.2.1+2 (0.2.2 available)
+ image_picker_macos 0.2.1+2 (0.2.2+1 available)
+ image_picker_platform_interface 2.10.1 (2.11.2 available)
+ image_picker_windows 0.2.1+1 (0.2.2 available)
+ json_annotation 4.9.0 (4.12.0 available)
+ material_color_utilities 0.11.1 (0.13.1 available)
+ meta 1.15.0 (1.19.0 available)
+ mime 1.0.6 (2.1.0 available)
+ open_filex 4.3.4 (5.0.0 available)
+ package_info_plus 8.3.1 (10.2.2 available)
+ package_info_plus_platform_interface 3.2.1 (4.1.0 available)
+ path 1.9.1
+ path_provider 2.1.1 (2.1.6 available)
+ path_provider_android 2.2.15 (2.3.1 available)
+ path_provider_foundation 2.4.1 (2.6.0 available)
+ path_provider_linux 2.2.1 (2.2.2 available)
+ path_provider_platform_interface 2.1.2 (2.1.3 available)
+ path_provider_windows 2.3.0
+ platform 3.1.6 (3.2.0 available)
+ plugin_platform_interface 2.1.8
+ share_plus 7.2.2 (13.3.1 available)
+ share_plus_platform_interface 3.4.0 (7.2.0 available)
+ shared_preferences 2.2.2 (2.5.6 available)
+ shared_preferences_android 2.4.7 (2.5.5 available)
+ shared_preferences_foundation 2.5.4 (2.6.2 available)
+ shared_preferences_linux 2.4.1
+ shared_preferences_platform_interface 2.4.1 (2.4.2 available)
+ shared_preferences_web 2.4.3
+ shared_preferences_windows 2.4.1
+ sky_engine 0.0.99 from sdk flutter
+ source_span 1.10.2
+ speech_to_text 7.4.0 (7.5.0 available)
+ speech_to_text_platform_interface 2.5.0
+ speech_to_text_windows 1.0.1
+ string_scanner 1.4.1
+ term_glyph 1.2.2
+ typed_data 1.4.0
+ url_launcher_linux 3.2.1 (3.2.3 available)
+ url_launcher_platform_interface 2.3.2
+ url_launcher_web 2.3.3 (2.4.3 available)
+ url_launcher_windows 3.1.4 (3.1.7 available)
+ uuid 4.6.0
+ vector_math 2.1.4 (2.4.4 available)
+ web 1.1.1 (1.1.2 available)
+ win32 5.10.1 (6.4.0 available)
+ xdg_directories 1.1.0
Changed 70 dependencies!
46 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
```
