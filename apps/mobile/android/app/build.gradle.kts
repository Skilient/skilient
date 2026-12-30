import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The Flutter tool passes each dart-define on as base64; read here so the manifest and the Dart code name one host.
val dartDefines: Map<String, String> =
    (findProperty("dart-defines") as String?).orEmpty().split(",").filter { it.isNotEmpty() }
        .map { String(Base64.getDecoder().decode(it)) }
        .associate { it.substringBefore("=") to it.substringAfter("=") }
val webHost: String = dartDefines["SK_WEB_URL"]?.let { uri(it).host } ?: "localhost"

// Signing keys come from the environment, as a keystore file and its password (mobile.yml writes the file from a GitHub
// secret). The key's alias is the flavor's name. Without one, preview builds are signed with this computer's debug key,
// and a prod release refuses to build.
class Keystore(val file: File, val password: String)

fun keystore(flavor: String): Keystore? {
    val prefix = "SK_${flavor.uppercase()}_KEYSTORE"
    val path = System.getenv(prefix).orEmpty()
    val password = System.getenv("${prefix}_PASSWORD").orEmpty()
    return if (path.isEmpty() || password.isEmpty()) null else Keystore(file(path), password)
}
val previewKeystore = keystore("preview")
val prodKeystore = keystore("prod")

android {
    namespace = "com.skilient.app"
    // Above Flutter's own 36: flutter_local_notifications and the androidx.core it brings ask for 37.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications uses java.time on old Androids.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.skilient.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        listOf("preview" to previewKeystore, "prod" to prodKeystore).forEach { (flavor, keystore) ->
            if (keystore != null) {
                create(flavor) {
                    storeFile = keystore.file
                    storePassword = keystore.password
                    keyAlias = flavor
                    // A PKCS12 keystore, keytool's default, has one password for both.
                    keyPassword = keystore.password
                }
            }
        }
    }

    // Which backend a build may talk to is decided by its flavor (docs/mobile/plan.md §1): preview builds only ever
    // name a pull request's preview hosts, and mobile.yml refuses one that names production.
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Skilient Dev")
            manifestPlaceholders["appLinkHost"] = webHost
            signingConfig = signingConfigs.getByName("debug")
        }
        create("preview") {
            dimension = "env"
            applicationIdSuffix = ".preview"
            resValue("string", "app_name", "Skilient Preview")
            manifestPlaceholders["appLinkHost"] = webHost
            signingConfig = signingConfigs.findByName("preview") ?: signingConfigs.getByName("debug")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "Skilient")
            manifestPlaceholders["appLinkHost"] = "skilient.com"
            signingConfig = signingConfigs.findByName("prod")
        }
    }
    buildFeatures {
        resValues = true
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    // PlatformChannel.kt: Custom Tabs (the version url_launcher brings), Google sign-in through Credential Manager, and
    // Play Integrity. Each brings the R8 rules it needs.
    implementation("androidx.browser:browser:1.9.0")
    implementation("androidx.credentials:credentials:1.6.0")
    implementation("androidx.credentials:credentials-play-services-auth:1.6.0")
    implementation("com.google.android.libraries.identity.googleid:googleid:1.2.1")
    implementation("com.google.android.play:integrity:1.6.0")
}

val requireProdKeystore by tasks.registering {
    val missing = prodKeystore == null
    doLast {
        if (missing) throw GradleException("A prod release needs SK_PROD_KEYSTORE and SK_PROD_KEYSTORE_PASSWORD (docs/mobile/README.md).")
    }
}
tasks.matching { it.name == "preProdReleaseBuild" }.configureEach { dependsOn(requireProdKeystore) }
