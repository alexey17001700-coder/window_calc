# Ошибка сборки window_calc

Прогон: 46348066731
Дата: 2026-11-30 03:46 UTC

```

Running Gradle task 'assembleRelease'...                        
Your project is configured with Android NDK 23.1.7779620, but the following plugin(s) depend on a different Android NDK version:
- flutter_plugin_android_lifecycle requires Android NDK 27.0.12077973
- image_picker_android requires Android NDK 27.0.12077973
- open_filex requires Android NDK 27.0.12077973
- package_info_plus requires Android NDK 27.0.12077973
- path_provider_android requires Android NDK 27.0.12077973
- share_plus requires Android NDK 27.0.12077973
- shared_preferences_android requires Android NDK 27.0.12077973
Fix this issue by using the highest Android NDK version (they are backward compatible).
Add the following to /home/runner/work/window_calc/window_calc/android/app/build.gradle:

    android {
        ndkVersion = "27.0.12077973"
        ...
    }

Checking the license for package Android SDK Platform 33 in /usr/local/lib/android/sdk/licenses
License for package Android SDK Platform 33 accepted.
Preparing "Install Android SDK Platform 33 (revision 3)".
"Install Android SDK Platform 33 (revision 3)" ready.
Installing Android SDK Platform 33 in /usr/local/lib/android/sdk/platforms/android-33
"Install Android SDK Platform 33 (revision 3)" complete.
"Install Android SDK Platform 33 (revision 3)" finished.
lib/main.dart:14:8: Error: Error when reading 'lib/intro_guide.dart': No such file or directory
import 'intro_guide.dart';
       ^
lib/main.dart:193:29: Error: The getter 'IntroGuide' isn't defined for the class '_SplashScreenState'.
 - '_SplashScreenState' is from 'package:window_calc/main.dart' ('lib/main.dart').
Try correcting the name to the name of an existing getter, or defining a getter or field named 'IntroGuide'.
    final introSeen = await IntroGuide.seen();
                            ^^^^^^^^^^
lib/main.dart:214:24: Error: Couldn't find constructor 'IntroGuideScreen'.
          child: const IntroGuideScreen(),
                       ^^^^^^^^^^^^^^^^
Target kernel_snapshot_program failed: Exception


FAILURE: Build failed with an exception.

* What went wrong:
Execution failed for task ':app:compileFlutterBuildRelease'.
> Process 'command '/opt/hostedtoolcache/flutter/stable-3.24.0-x64/flutter/bin/flutter'' finished with non-zero exit value 1

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.

BUILD FAILED in 2m 42s
Running Gradle task 'assembleRelease'...                          162.8s
Gradle task assembleRelease failed with exit code 1

Running Gradle task 'assembleRelease'...                        
Your project is configured with Android NDK 23.1.7779620, but the following plugin(s) depend on a different Android NDK version:
- flutter_plugin_android_lifecycle requires Android NDK 27.0.12077973
- image_picker_android requires Android NDK 27.0.12077973
- open_filex requires Android NDK 27.0.12077973
- package_info_plus requires Android NDK 27.0.12077973
- path_provider_android requires Android NDK 27.0.12077973
- share_plus requires Android NDK 27.0.12077973
- shared_preferences_android requires Android NDK 27.0.12077973
Fix this issue by using the highest Android NDK version (they are backward compatible).
Add the following to /home/runner/work/window_calc/window_calc/android/app/build.gradle:

    android {
        ndkVersion = "27.0.12077973"
        ...
    }

lib/main.dart:14:8: Error: Error when reading 'lib/intro_guide.dart': No such file or directory
import 'intro_guide.dart';
       ^
lib/main.dart:193:29: Error: The getter 'IntroGuide' isn't defined for the class '_SplashScreenState'.
 - '_SplashScreenState' is from 'package:window_calc/main.dart' ('lib/main.dart').
Try correcting the name to the name of an existing getter, or defining a getter or field named 'IntroGuide'.
    final introSeen = await IntroGuide.seen();
                            ^^^^^^^^^^
lib/main.dart:214:24: Error: Couldn't find constructor 'IntroGuideScreen'.
          child: const IntroGuideScreen(),
                       ^^^^^^^^^^^^^^^^
Target kernel_snapshot_program failed: Exception


FAILURE: Build failed with an exception.

* What went wrong:
Execution failed for task ':app:compileFlutterBuildRelease'.
> Process 'command '/opt/hostedtoolcache/flutter/stable-3.24.0-x64/flutter/bin/flutter'' finished with non-zero exit value 1

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.

BUILD FAILED in 2m 21s
Running Gradle task 'assembleRelease'...                          142.1s
Gradle task assembleRelease failed with exit code 1

Running Gradle task 'assembleRelease'...                        
Your project is configured with Android NDK 23.1.7779620, but the following plugin(s) depend on a different Android NDK version:
- flutter_plugin_android_lifecycle requires Android NDK 27.0.12077973
- image_picker_android requires Android NDK 27.0.12077973
- open_filex requires Android NDK 27.0.12077973
- package_info_plus requires Android NDK 27.0.12077973
- path_provider_android requires Android NDK 27.0.12077973
- share_plus requires Android NDK 27.0.12077973
- shared_preferences_android requires Android NDK 27.0.12077973
Fix this issue by using the highest Android NDK version (they are backward compatible).
Add the following to /home/runner/work/window_calc/window_calc/android/app/build.gradle:

    android {
        ndkVersion = "27.0.12077973"
        ...
    }

lib/main.dart:14:8: Error: Error when reading 'lib/intro_guide.dart': No such file or directory
import 'intro_guide.dart';
       ^
lib/main.dart:193:29: Error: The getter 'IntroGuide' isn't defined for the class '_SplashScreenState'.
 - '_SplashScreenState' is from 'package:window_calc/main.dart' ('lib/main.dart').
Try correcting the name to the name of an existing getter, or defining a getter or field named 'IntroGuide'.
    final introSeen = await IntroGuide.seen();
                            ^^^^^^^^^^
lib/main.dart:214:24: Error: Couldn't find constructor 'IntroGuideScreen'.
          child: const IntroGuideScreen(),
                       ^^^^^^^^^^^^^^^^
Target kernel_snapshot_program failed: Exception


FAILURE: Build failed with an exception.

* What went wrong:
Execution failed for task ':app:compileFlutterBuildRelease'.
> Process 'command '/opt/hostedtoolcache/flutter/stable-3.24.0-x64/flutter/bin/flutter'' finished with non-zero exit value 1

* Try:
> Run with --stacktrace option to get the stack trace.
> Run with --info or --debug option to get more log output.
> Run with --scan to get full insights.
> Get more help at https://help.gradle.org.

BUILD FAILED in 2m 19s
Running Gradle task 'assembleRelease'...                          140.3s
Gradle task assembleRelease failed with exit code 1
```
