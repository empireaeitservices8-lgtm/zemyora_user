# Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# Agora RTC Engine (required so R8 does not strip JNI callbacks)
-keep class io.agora.** { *; }
-dontwarn io.agora.**

# Firebase / Google Play Services
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Keep line numbers for crash stack traces
-keepattributes SourceFile,LineNumberTable
