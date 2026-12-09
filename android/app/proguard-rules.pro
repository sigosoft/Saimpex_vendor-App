# R8 rules for the release build (Play "DEX code optimization", Dec 2026).
# Flutter's plugin adds its own rules; these cover the libraries that read
# classes by name or through Gson at run time.

-keepattributes Signature, InnerClasses, EnclosingMethod, *Annotation*
-keepattributes SourceFile, LineNumberTable

# flutter_local_notifications: scheduled notifications are stored with Gson.
-keep class com.dexterous.** { *; }
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# pusher_channels_flutter / pusher-websocket-java: events are parsed with Gson.
-keep class com.pusher.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken

# Firebase Crashlytics keeps readable stack traces (mapping file is uploaded by its Gradle plugin).
-keep public class * extends java.lang.Exception

# Optional Play Core / Flutter deferred-components classes that are not used here.
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# Optional classes referenced by image_picker's cropper (uCrop: okhttp) and slf4j; not used here.
-dontwarn okhttp3.**
-dontwarn org.slf4j.**
