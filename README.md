# RURAL LIFE, прототип 0.1 (Godot 3.6.3, GLES2)

## Запуск на ПК (Windows 10 32-bit)
1. Завантажте з godotengine.org/download/archive/3.6.3-stable версію Windows **x86_32**, Standard (не .NET).
2. Розпакуйте ZIP з грою, наприклад у C:\Games\RuralLife.
3. Запустіть Godot → Import → виберіть project.godot → Import & Edit → F5.
Оновіть драйвер NVIDIA. Якщо гальмує: у scripts/Main.gd поставте shadow_enabled = false.

Керування: WASD/стрілки, E сісти/вийти, F узяти/покласти тюк. Мишею працюють і сенсорні кнопки.

## APK для телефону
1. Editor → Manage Export Templates → завантажити 3.6.3.
2. Встановіть JDK 17 (x86 32-bit, напр. BellSoft Liberica) і Android SDK (platform-tools, build-tools).
3. Editor Settings → Export → Android: вкажіть шляхи до adb, apksigner, debug.keystore.
   Ключ: keytool -genkeypair -v -keystore debug.keystore -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -storepass android -keypass android
4. Project → Export → Add → Android, увімкніть armeabi-v7a та arm64-v8a → Export Project (APK).
5. Перенесіть APK на телефон і встановіть.
Сумісність свіжих build-tools з 32-bit Windows не перевірена. Якщо apksigner чи adb не запускаються, APK можна збирати в хмарі (GitHub Actions).

## Google Play (пізніше)
Потрібні AAB, arm64 та актуальний target API (Gradle-збірка). На вашому ПК це ризиковано, тому плануйте хмарну збірку.
