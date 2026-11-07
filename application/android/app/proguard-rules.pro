# Flutter Obfuscation & Shrinking Proguard Rules

# Preserve Flutter Engine and plugins
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Preserve custom Application and MainActivity
-keep class com.bhaktivaani.bhaktivaani.** { *; }

# Preserve AndroidX and standard platform classes
-keep public class * extends android.app.Activity
-keep public class * extends android.app.Application
-keep public class * extends android.app.Service
-keep public class * extends android.content.BroadcastReceiver
-keep public class * extends android.content.ContentProvider

# Don't warn on missing optional dependencies
-dontwarn io.flutter.**
-dontwarn javax.annotation.**

