# Flutter core engine & plugin preservation for Play Store R8 shrinking
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.dheeru.feedlens.** { *; }

# Drift / SQLite JNI
-keep class org.sqlite.** { *; }
-keep class * extends java.lang.Exception

# WorkManager & Flutter Local Notifications
-keep class dev.fluttercommunity.workmanager.** { *; }
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keepclassmembers class * {
    @androidx.annotation.Keep <methods>;
}

# Google Gson / Tink / annotations & unused Flutter deferred Play Core references
-dontwarn com.google.android.play.core.**
-dontwarn java.lang.invoke.StringConcatFactory
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
