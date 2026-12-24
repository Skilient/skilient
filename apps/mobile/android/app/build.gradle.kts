plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.skilient.skilient_mobile"
    compileSdk = 37
    buildToolsVersion = "36.0.0"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.skilient.skilient_mobile"
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    packaging {
        jniLibs {
            // Compress native .so libraries inside the APK for dramatically smaller downloads on 4G.
            useLegacyPackaging = true
        }
    }

    buildTypes {
        release {
            // Debug-signed for direct sideloading until release keystore is configured.
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

androidComponents {
    finalizeDsl { extension ->
        // This app has no C/C++ native sources; clear Flutter's synthetic empty
        // CMakeLists fallback so AGP builds cleanly without downloading NDK.
        extension.externalNativeBuild.cmake.path = null
    }
}
