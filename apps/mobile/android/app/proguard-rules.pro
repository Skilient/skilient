# Flutter engine & embedding
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**
-keep class io.flutter.embedding.** { *; }

# Skilient MainActivity & native WebP MethodChannel
-keep class com.skilient.skilient_mobile.MainActivity { *; }

# mobile_scanner, CameraX, and Google ML Kit Barcode Scanning
-keep class dev.steenbakker.mobile_scanner.** { *; }
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_barcode.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_barcode_bundled.** { *; }
-keep class androidx.camera.** { *; }
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.gms.**

# flutter_secure_storage & Google Tink / Jetpack crypto
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class com.google.crypto.tink.** { *; }
-dontwarn com.google.crypto.tink.**

# sqflite (used by cached_network_image / flutter_cache_manager)
-keep class com.tekartik.sqflite.** { *; }

# webview_flutter (Cloudflare Turnstile verification widget)
-keep class io.flutter.plugins.webviewflutter.** { *; }
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# file_picker (bundles Apache Tika metadata helpers)
-keep class com.mr.flutter.plugin.filepicker.** { *; }
-dontwarn org.apache.tika.**
-dontwarn org.apache.commons.**
-dontwarn org.slf4j.**
-dontwarn javax.xml.**
-dontwarn java.awt.**
-dontwarn java.beans.**
-dontwarn java.lang.management.**
-dontwarn java.rmi.**
-dontwarn javax.naming.**
-dontwarn javax.script.**
