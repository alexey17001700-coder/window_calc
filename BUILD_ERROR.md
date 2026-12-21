# Ошибка сборки window_calc

Прогон: 50784068387
Дата: 2026-12-21 11:00 UTC

```

Running Gradle task 'assembleRelease'...                        

FAILURE: Build failed with an exception.

* What went wrong:
Execution failed for task ':gradle:compileGroovy'.
> Could not resolve all files for configuration ':gradle:compileClasspath'.
   > Could not resolve com.squareup:javawriter:2.5.0.
     Required by:
         project :gradle > com.android.tools.build:gradle:7.3.0 > com.android.tools.build:builder:7.3.0
      > Could not resolve com.squareup:javawriter:2.5.0.
         > Could not get resource 'https://repo.maven.apache.org/maven2/com/squareup/javawriter/2.5.0/javawriter-2.5.0.pom'.
            > Could not GET 'https://repo.maven.apache.org/maven2/com/squareup/javawriter/2.5.0/javawriter-2.5.0.pom'. Received status code 429 from server: Too Many Requests
   > Could not resolve org.ow2.asm:asm:9.1.
     Required by:
         project :gradle > com.android.tools.build:gradle:7.3.0 > com.android.tools.build:gradle-api:7.3.0
      > Could not resolve org.ow2.asm:asm:9.1.
         > Could not get resource 'https://repo.maven.apache.org/maven2/org/ow2/asm/asm/9.1/asm-9.1.pom'.
            > Could not GET 'https://repo.maven.apache.org/maven2/org/ow2/asm/asm/9.1/asm-9.1.pom'. Received status code 429 from server: Too Many Requests

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.

BUILD FAILED in 5m
Running Gradle task 'assembleRelease'...                          300.8s
[!] Gradle threw an error while downloading artifacts from the network.
Retrying Gradle Build: #1, wait time: 100ms
Running Gradle task 'assembleRelease'...                        

FAILURE: Build failed with an exception.

* What went wrong:
Execution failed for task ':gradle:compileGroovy'.
> Could not resolve all files for configuration ':gradle:compileClasspath'.
   > Could not resolve com.squareup:javawriter:2.5.0.
     Required by:
         project :gradle > com.android.tools.build:gradle:7.3.0 > com.android.tools.build:builder:7.3.0
      > Could not resolve com.squareup:javawriter:2.5.0.
         > Could not get resource 'https://repo.maven.apache.org/maven2/com/squareup/javawriter/2.5.0/javawriter-2.5.0.pom'.
            > Could not GET 'https://repo.maven.apache.org/maven2/com/squareup/javawriter/2.5.0/javawriter-2.5.0.pom'. Received status code 429 from server: Too Many Requests
   > Could not resolve org.ow2.asm:asm:9.1.
     Required by:
         project :gradle > com.android.tools.build:gradle:7.3.0 > com.android.tools.build:gradle-api:7.3.0
      > Could not resolve org.ow2.asm:asm:9.1.
         > Could not get resource 'https://repo.maven.apache.org/maven2/org/ow2/asm/asm/9.1/asm-9.1.pom'.
            > Could not GET 'https://repo.maven.apache.org/maven2/org/ow2/asm/asm/9.1/asm-9.1.pom'. Received status code 429 from server: Too Many Requests

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.

BUILD FAILED in 4m 43s
Running Gradle task 'assembleRelease'...                          283.7s
[!] Gradle threw an error while downloading artifacts from the network.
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
+ cross_file 0.3.4+2 (0.4.1 available)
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
+ http 1.1.0 (1.7.0 available)
+ http_parser 4.0.2 (4.1.3 available)
+ image_picker 1.0.7 (1.2.4 available)
+ image_picker_android 0.8.12+21 (0.8.13+25 available)
+ image_picker_for_web 3.0.6 (3.1.1 available)
+ image_picker_ios 0.8.12+2 (0.8.13+16 available)
+ image_picker_linux 0.2.1+2 (0.2.2 available)
+ image_picker_macos 0.2.1+2 (0.2.2+1 available)
+ image_picker_platform_interface 2.10.1 (2.11.2 available)
+ image_picker_windows 0.2.1+1 (0.2.2 available)
+ material_color_utilities 0.11.1 (0.13.1 available)
+ meta 1.15.0 (1.19.0 available)
+ mime 1.0.6 (2.1.0 available)
+ open_filex 4.3.4 (5.0.0 available)
+ package_info_plus 8.3.1 (10.2.2 available)
+ package_info_plus_platform_interface 3.2.1 (4.1.0 available)
+ path 1.9.1
+ path_provider 2.1.1 (2.1.7 available)
+ path_provider_android 2.2.15 (2.3.2 available)
+ path_provider_foundation 2.4.1 (2.6.1 available)
+ path_provider_linux 2.2.1 (2.2.3 available)
+ path_provider_platform_interface 2.1.2 (2.1.3 available)
+ path_provider_windows 2.3.0 (2.3.1 available)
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
+ string_scanner 1.4.1
+ term_glyph 1.2.2
+ typed_data 1.4.0
+ url_launcher_linux 3.2.1 (3.2.3 available)
+ url_launcher_platform_interface 2.3.2
+ url_launcher_web 2.3.3 (2.4.3 available)
+ url_launcher_windows 3.1.4 (3.1.7 available)
+ uuid 4.7.0
+ vector_math 2.1.4 (2.4.4 available)
+ web 1.1.1 (1.1.2 available)
+ win32 5.10.1 (6.4.0 available)
+ xdg_directories 1.1.0
Changed 66 dependencies!
45 packages have newer versions incompatible with dependency constraints.
Try `flutter pub outdated` for more information.
```
