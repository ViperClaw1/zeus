import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "kz.zeus.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "kz.zeus.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Flavors match lib/main_<flavor>.dart; all three install side by side.
    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "ZEUS Dev")
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".staging"
            resValue("string", "app_name", "ZEUS Staging")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "ZEUS")
        }
    }

    // android/key.properties is written by mobile-release.yml from secrets
    // (ANDROID_KEY_PROPERTIES, ANDROID_KEYSTORE_B64). Locally absent → debug keys.
    val keyProps = Properties().apply {
        rootProject.file("key.properties").takeIf { it.exists() }?.inputStream()?.use(::load)
    }
    signingConfigs {
        if (!keyProps.isEmpty) {
            create("upload") {
                storeFile = file(keyProps.getProperty("storeFile"))
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    // Google Play rejects a debug-signed bundle, and the run would fail only at upload:
    // in CI a release AAB without the upload key fails here. Locally it builds with debug keys.
    val bundlesRelease = gradle.startParameter.taskNames.any { it.startsWith("bundle") && it.endsWith("Release") }
    if (bundlesRelease && keyProps.isEmpty && System.getenv("CI") == "true") {
        throw GradleException("Release AAB needs android/key.properties (secrets ANDROID_KEY_PROPERTIES, ANDROID_KEYSTORE_B64)")
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("upload") ?: signingConfigs.getByName("debug")
            // native-debug-symbols.zip for Play Console: readable native crash stacks in Android vitals.
            ndk { debugSymbolLevel = "SYMBOL_TABLE" }
        }
    }
}

// Push (FCM). The file is not in git: without it the app builds and runs, only with no pushes.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

flutter {
    source = "../.."
}
