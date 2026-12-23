# Flutter engine & plugin reflection rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep JNI entrypoints and native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Flutter embeds optional Play Store deferred component hooks; Wishy does not use Play Core.
-dontwarn com.google.android.play.core.**

# Remove verbose debug/info logging calls in release bytecode
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
    public static int i(...);
}
